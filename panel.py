"""Local web panel and API for the Gen1 media helper. Used by the browser page and by mcp_server.py."""
from __future__ import annotations

import http.server
from importlib import metadata
import json
import mimetypes
import os
from pathlib import Path
import runpy
import secrets
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from types import SimpleNamespace
from urllib.parse import parse_qs, unquote, urlsplit

HERE = Path(__file__).resolve().parent
PORT = int(os.environ.get("GEN1_PANEL_PORT", 38964))
KEY_FILE = HERE / "panel.json"
VERSION = "1.1.0"
DEFAULT_FOLDER = "XLQPGen1Gui/YouTubeMusic"
MEDIA = {".mov", ".mp4", ".m4v", ".mkv", ".webm", ".mp3", ".ogg", ".wav", ".flac", ".m4a"}


class Problem(Exception):
    """Shown to the person as written."""


def load_key():
    """The key survives restarts, so an open page and connected AI apps keep working."""
    try:
        token = json.loads(KEY_FILE.read_text(encoding="utf-8"))["token"]
        if len(token) != 64:
            raise ValueError
    except (OSError, ValueError, KeyError, TypeError):
        token = secrets.token_hex(32)
    KEY_FILE.write_text(json.dumps({"port": PORT, "token": token}), encoding="utf-8")
    return token


class Control:
    """What the page and the AI tools can do. `state.library` is None while the switch is off."""

    def __init__(self, core, state):
        self.core = core
        self.state = state
        self.updating = False
        self.note = ""

    # -- switch -------------------------------------------------------------------------------
    def requests(self):
        base = Path(os.environ["LOCALAPPDATA"])
        found = []
        for file in base.glob("*/workspace/" + self.core["REQUEST"].as_posix()):
            try:
                data = json.loads(file.read_text(encoding="utf-8"))
                root = file.parents[1].resolve()
                if isinstance(data, dict) and (root / data["folder"]).resolve().is_relative_to(root):
                    found.append((file.stat().st_mtime, file, data))
            except (OSError, ValueError, KeyError, TypeError):
                continue
        return sorted(found, key=lambda row: row[0], reverse=True)

    def place(self):
        """(workspace, folder) for the newest hub, whether the switch is on or off."""
        if self.state.active:
            return self.state.active
        for _, file, data in self.requests():
            root = file.parents[1].resolve()
            return root, (root / data["folder"]).resolve()
        return None

    def switch(self, on):
        rows = self.requests()
        if rows:
            _, file, data = rows[0]
        else:
            homes = [path for path in Path(os.environ["LOCALAPPDATA"]).glob("*/workspace") if path.is_dir()]
            homes.sort(key=lambda path: ((path / "XLQPGen1Gui").is_dir(), path.stat().st_mtime), reverse=True)
            if not homes:
                raise Problem("No executor workspace was found. Run Gen1 once, then try again.")
            file, data = homes[0] / self.core["REQUEST"], {"folder": DEFAULT_FOLDER}
        file.parent.mkdir(parents=True, exist_ok=True)
        for _, other, old in rows[1:]:
            if old.get("enabled"):
                other.write_text(json.dumps({**old, "enabled": False}), encoding="utf-8")
        file.write_text(json.dumps({"version": 1, "enabled": bool(on), "folder": data["folder"]}), encoding="utf-8")
        stop = time.monotonic() + 6
        while time.monotonic() < stop and bool(self.state.library) != bool(on):
            time.sleep(.1)
        return self.status()

    def library(self):
        if not self.state.library:
            raise Problem("The helper is switched off. Turn it on first.")
        return self.state.library

    # -- status -------------------------------------------------------------------------------
    def status(self):
        library, place = self.state.library, self.place()
        checks = []

        def check(name, good, detail):
            checks.append({"name": name, "ok": bool(good), "detail": detail})

        try:
            version = metadata.version("yt-dlp")
            check("Downloader", True, "yt-dlp " + version)
        except metadata.PackageNotFoundError:
            version = None
            check("Downloader", False, "yt-dlp is missing. Run setup again.")
        try:
            import imageio_ffmpeg
            ready = bool(shutil.which("ffmpeg") or imageio_ffmpeg.get_ffmpeg_exe())
        except Exception:
            ready = False
        check("Converter", ready, "ffmpeg is ready" if ready else "ffmpeg is missing. Run setup again.")
        runtime = next((name for name in ("deno", "node") if shutil.which(name)), None)
        check("YouTube support", runtime, f"Uses {runtime}" if runtime else "No JavaScript runtime. Run setup again.")
        check("Gen1", place, f"Connected to {place[0].parent.name}" if place else "Turn on Local helper in Gen1 once to link it.")
        left = max(0, library.blocked_until - time.monotonic()) if library else 0
        if library:
            check("YouTube", not left, f"Limiting this network. Next try in {max(1, round(left / 60))} min." if left else "No limit seen since the last start")
        return {"version": VERSION, "on": bool(library), "workspace": str(place[0]) if place else None,
                "folder": str(place[1]) if place else None, "yt_dlp": version, "updating": self.updating, "note": self.note,
                "youtube_limited_minutes": max(1, round(left / 60)) if left else 0, "checks": checks, "jobs": self.jobs()}

    def jobs(self):
        library = self.state.library
        if not library:
            return []
        with library.guard:
            rows = [(key, dict(job)) for key, job in library.jobs.items()]
        out = []
        for (name, mode), job in rows[-30:]:
            title = library.labels.get(name) or library.titles.get(name, ("",))[0] or name
            if job.get("phase") == "ready":
                title = (library.manifest(Path(job.get("manifest") or name).stem) or {}).get("name") or title
            out.append({"id": f"{name}:{mode}", "format": mode, "title": title, "phase": job.get("phase"),
                        "received": job.get("received", 0), "total": job.get("total", 0), "minutes": job.get("minutes"),
                        "message": job.get("message")})
        return out[::-1]

    # -- work ---------------------------------------------------------------------------------
    def download(self, url, mode):
        library = self.library()
        url, mode = str(url or "").strip(), str(mode or "mp3").lower()
        if mode not in self.core["FORMATS"]:
            raise Problem("Choose mp3 or mp4.")
        try:
            name = runpy.run_path(str(self.core["IMPORTER"]))["video_key"](url)
            address = "https://www.youtube.com/watch?v=" + name
        except ValueError:
            try:
                address = self.core["web_address"](url)
            except self.core["Refused"] as error:
                raise Problem(str(error)) from None
            name = self.core["web_name"](address)
        library.labels.setdefault(name, url)
        library.queue(name, mode, address)
        return {"id": f"{name}:{mode}"}

    def convert(self, source, label, mode, done=None):
        """Import a file from this PC. `done` runs afterwards, for temporary uploads."""
        library = self.library()
        source = Path(source)
        if source.suffix.lower() not in MEDIA or not source.is_file():
            raise Problem("Choose an MP4, MOV, WebM, MKV or audio file.")
        name = "file-" + secrets.token_hex(6)
        key = (name, mode)
        library.labels[name] = label
        with library.guard:
            library.jobs[key] = {"phase": "processing"}

        def work():
            scratch = Path(tempfile.mkdtemp(prefix="gen1-cover-"))
            try:
                length = self.core["media_length"](source)
                rate = next((fps for longest, fps in self.core["FRAME_RATES"] if length <= longest), 6)
                if length > self.core["MAX_VIDEO_SECONDS"] and mode == "mp4":
                    raise ValueError("This video is over an hour. Choose MP3 for the audio.")
                art = self.still(source, length, scratch) if mode == "mp4" else None
                file, _ = runpy.run_path(str(self.core["IMPORTER"]))["export"](SimpleNamespace(
                    file=str(source), format=mode, title=Path(label).stem, artist="", url="", folder=library.folder,
                    fps=rate, cover=str(art or ""), lyrics="", root=str(self.core["ROOT"])))
                library.update(key, phase="ready", manifest=file)
            except ValueError as error:
                library.update(key, phase="error", message=str(error))
            except Exception:
                library.update(key, phase="error", message="This file could not be converted.")
            finally:
                shutil.rmtree(scratch, ignore_errors=True)
                if done:
                    done()

        threading.Thread(target=work, daemon=True).start()
        return {"id": f"{name}:{mode}"}

    @staticmethod
    def still(source, length, folder):
        """A frame from inside the video. The first one is often blank."""
        import imageio_ffmpeg
        target = folder / "cover.jpg"
        command = [shutil.which("ffmpeg") or imageio_ffmpeg.get_ffmpeg_exe(), "-nostdin", "-loglevel", "error",
                   "-protocol_whitelist", "file,pipe", "-ss", f"{length * .2:.2f}", "-i", str(source), "-map", "0:V:0",
                   "-frames:v", "1", "-vf", "scale=768:-2", "-q:v", "3", str(target)]
        subprocess.run(command, capture_output=True, timeout=60, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        return target if target.is_file() and target.stat().st_size else None

    def update(self):
        if self.updating:
            return {"message": "An update is already running."}
        self.updating, self.note = True, "Updating the downloader…"

        def work():
            command = [str(Path(sys.executable).with_name("python.exe")), "-m", "pip", "install", "--quiet",
                       "--disable-pip-version-check", "--upgrade", "yt-dlp[default,deno]"]
            try:
                good = subprocess.run(command, capture_output=True, timeout=600,
                                      creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0)).returncode == 0
            except (OSError, subprocess.TimeoutExpired):
                good = False
            self.updating = False
            if good:
                self.note = "Updated. Restarting…"
                self.state.restart = True
            else:
                self.note = "The update failed. Check your internet and try again."

        threading.Thread(target=work, daemon=True).start()
        return {"message": "Updating yt-dlp. The helper restarts by itself when it is done."}

    # -- recordings ---------------------------------------------------------------------------
    def record(self, key):
        place = self.place()
        if not place or not key or any(mark in key for mark in "/\\:") or key.startswith("."):
            return None
        root, folder = place
        try:
            data = json.loads((folder / (key + ".json")).read_text(encoding="utf-8-sig"))
        except (OSError, ValueError):
            return None

        def inside(value):
            if not isinstance(value, str) or not value:
                return None
            path = (root / value).resolve()
            return path if path.is_relative_to(folder) and path.is_file() else None

        if not isinstance(data, dict):
            return None
        return data, {"audio": inside(data.get("url")), "cover": inside(data.get("ImagePath")), "video": inside(data.get("VideoPath"))}

    def recordings(self):
        place = self.place()
        rows = []
        for file in place[1].glob("*.json") if place and place[1].is_dir() else []:
            found = self.record(file.stem)
            if not found or not (found[1]["audio"] or found[1]["video"]):
                continue
            data, files = found
            frames = data.get("Frames") if isinstance(data.get("Frames"), dict) else None
            rows.append({"id": file.stem, "title": str(data.get("name") or file.stem), "artist": str(data.get("Artist") or ""),
                         "format": "MP4" if frames else "MP3", "seconds": data.get("Duration") or 0,
                         "source": data.get("SourceURL"), "added": file.stat().st_mtime,
                         "cover": bool(files["cover"]), "video": bool(files["video"]), "audio": bool(files["audio"])})
        return sorted(rows, key=lambda row: row["added"], reverse=True)

    def open_folder(self):
        place = self.place()
        if not place or not place[1].is_dir():
            raise Problem("There is no recordings folder yet.")
        os.startfile(place[1])
        return {"message": "Opened " + str(place[1])}


def handler(control, token):
    hosts = {f"127.0.0.1:{PORT}", f"localhost:{PORT}"}

    class Handler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        timeout = 60

        def log_message(self, *args):
            pass

        def reply(self, status, body, kind="application/json", **headers):
            if not isinstance(body, bytes):
                body = json.dumps(body).encode()
            self.send_response(status)
            self.send_header("Content-Type", kind)
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.send_header("X-Content-Type-Options", "nosniff")
            for name, value in headers.items():
                self.send_header(name.replace("_", "-"), value)
            if status >= 400:
                self.close_connection = True
                self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(body)

        def local(self):
            """Stops other websites from reaching the panel through the browser."""
            origin = self.headers.get("Origin")
            if self.headers.get("Host", "").lower() in hosts and (origin is None or origin.lower() in {"http://" + host for host in hosts}):
                return True
            self.reply(403, {"message": "Open the panel at http://127.0.0.1:%d" % PORT})
            return False

        def allowed(self, cookie=False):
            given = self.headers.get("X-Panel-Key", "")
            if cookie and not given:
                given = next((part.strip()[10:] for part in self.headers.get("Cookie", "").split(";") if part.strip().startswith("gen1panel=")), "")
            if secrets.compare_digest(given.encode("latin-1", "replace"), token.encode()):
                return True
            self.reply(403, {"message": "Reload this page."})
            return False

        def media(self, path):
            size, start, end = path.stat().st_size, 0, None
            asked = self.headers.get("Range", "")
            if asked.startswith("bytes=") and "," not in asked:
                first, _, last = asked[6:].partition("-")
                try:
                    start = int(first) if first else max(0, size - int(last))
                    end = int(last) if first and last else None
                except ValueError:
                    start = 0
            end = min(size - 1, end if end is not None else size - 1)
            if start > end:
                self.reply(416, b"", "text/plain", Content_Range=f"bytes */{size}")
                return
            self.send_response(206 if asked else 200)
            self.send_header("Content-Type", mimetypes.guess_type(path.name)[0] or "application/octet-stream")
            self.send_header("Content-Length", str(end - start + 1))
            self.send_header("Accept-Ranges", "bytes")
            self.send_header("Cache-Control", "private, max-age=300")
            self.send_header("X-Content-Type-Options", "nosniff")
            if asked:
                self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
            self.end_headers()
            with path.open("rb") as file:
                file.seek(start)
                left = end - start + 1
                while left > 0 and (chunk := file.read(min(262144, left))):
                    self.wfile.write(chunk)
                    left -= len(chunk)

        def do_GET(self):
            if not self.local():
                return
            path = urlsplit(self.path).path
            try:
                if path == "/":
                    page = (HERE / "panel.html").read_text(encoding="utf-8").replace("__PANEL_KEY__", token)
                    self.reply(200, page.encode(), "text/html; charset=utf-8",
                               Set_Cookie=f"gen1panel={token}; HttpOnly; SameSite=Strict; Path=/",
                               Content_Security_Policy="default-src 'none'; img-src 'self' data:; media-src 'self'; connect-src 'self'; "
                                                       "style-src 'unsafe-inline'; script-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
                               Referrer_Policy="no-referrer")
                elif not self.allowed(cookie=path.startswith("/media/")):
                    pass  # already answered
                elif path == "/api/status":
                    self.reply(200, control.status())
                elif path == "/api/recordings":
                    self.reply(200, {"recordings": control.recordings()})
                elif path.startswith("/media/"):
                    parts = path.split("/")
                    found = control.record(unquote(parts[2])) if len(parts) == 4 else None
                    file = found and found[1].get(parts[3])
                    self.media(file) if file else self.reply(404, {"message": "This file is gone."})
                else:
                    self.reply(404, {"message": "Not found."})
            except (ConnectionError, TimeoutError):
                self.close_connection = True

        def upload(self, size):
            fields = parse_qs(urlsplit(self.path).query)
            name = Path(fields.get("name", ["recording"])[0]).name[:150]
            mode = fields.get("format", ["mp3"])[0].lower()
            control.library()
            if Path(name).suffix.lower() not in MEDIA or mode not in control.core["FORMATS"]:
                raise Problem("Choose an MP4, MOV, WebM, MKV or audio file.")
            if not 0 < size <= control.core["MAX_BYTES"]:
                raise Problem("This file is over 600 MB. Use Import-YouTube.pyw for it.")
            folder = Path(tempfile.mkdtemp(prefix="gen1-upload-"))
            try:
                target = folder / ("upload" + Path(name).suffix.lower())
                with target.open("wb") as file:
                    left = size
                    while left > 0:
                        chunk = self.rfile.read(min(262144, left))
                        if not chunk:
                            raise Problem("The upload stopped early.")
                        file.write(chunk)
                        left -= len(chunk)
                return control.convert(target, name, mode, lambda: shutil.rmtree(folder, ignore_errors=True))
            except BaseException:
                shutil.rmtree(folder, ignore_errors=True)
                raise

        def do_POST(self):
            if not self.local() or not self.allowed():
                return
            path = urlsplit(self.path).path
            try:
                size = int(self.headers.get("Content-Length") or 0)
                if path == "/api/upload":
                    self.reply(200, self.upload(size))
                    return
                if size > 20000:
                    raise Problem("That request is too large.")
                data = json.loads(self.rfile.read(size) or b"{}")
                if not isinstance(data, dict):
                    raise ValueError
                if path == "/api/switch":
                    result = control.switch(data.get("on") is True)
                elif path == "/api/download":
                    result = control.download(data.get("url"), data.get("format"))
                elif path == "/api/import":
                    source = Path(str(data.get("path") or "")).expanduser()
                    mode = str(data.get("format") or "mp3").lower()
                    if mode not in control.core["FORMATS"]:
                        raise Problem("Choose mp3 or mp4.")
                    result = control.convert(source, source.name, mode)
                elif path == "/api/update":
                    result = control.update()
                elif path == "/api/open-folder":
                    result = control.open_folder()
                else:
                    self.reply(404, {"message": "Not found."})
                    return
                self.reply(200, result)
            except Problem as error:
                self.reply(400, {"message": str(error)})
            except (ValueError, UnicodeDecodeError):
                self.reply(400, {"message": "That request could not be read."})
            except (ConnectionError, TimeoutError):
                self.close_connection = True

    return Handler


def start(core, state):
    class Server(http.server.ThreadingHTTPServer):
        allow_reuse_address = False
        daemon_threads = True

    server = Server(("127.0.0.1", PORT), handler(Control(core, state), load_key()))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server
