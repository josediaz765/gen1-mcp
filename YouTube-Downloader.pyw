"""Local yt-dlp downloads for the YouTube section in Gen1.

Import-YouTube.pyw must sit beside this file. Open it by hand to get a window, or
let setup.ps1 install it: with --follow it runs in the background and only serves
while "Local helper" is switched on in Gen1. It also opens a control panel at
http://127.0.0.1:38964. Both listen on this computer only.
yt-dlp (https://github.com/yt-dlp/yt-dlp) does the downloading. It also fetches
Internet Archive results and links from other sites that you paste into Gen1.

YouTube limits how often a network may ask for videos. Downloads run one at a
time with a pause between them. After a refusal the helper leaves YouTube alone
for 15 minutes or longer and looks for a public copy of the same video in the
Internet Archive instead. If there is none, the video waits in a queue and is
downloaded once YouTube answers again.
"""
from __future__ import annotations

import argparse
import hashlib
import http.server
import ipaddress
import json
import os
from pathlib import Path
import re
import runpy
import secrets
import shutil
import socket
import sys
import tempfile
import threading
import time
from types import SimpleNamespace
from urllib.parse import parse_qs, unquote, urlsplit

ROOT = Path(os.environ["LOCALAPPDATA"]) / "Wave" / "workspace"
CAPABILITY = ROOT / "XLQPGen1Gui" / "PublicMediaLibrary.json"
IMPORTER = Path(__file__).resolve().with_name("Import-YouTube.pyw")
PORT = int(os.environ.get("GEN1_HELPER_PORT", 38963))
REQUEST = Path("XLQPGen1Gui") / "LocalHelper.json"
FOLDER = "VerbalHubExample/Music"
MAX_BYTES = 600 * 1024 * 1024
MAX_AUDIO_SECONDS = 3 * 3600
MAX_VIDEO_SECONDS = 3600
COOLDOWN = 15 * 60
LONGEST_COOLDOWN = 2 * 3600
MAX_WAITING = 20
PAUSE = 6
# Gen1 shows 504 x 284 frames, so anything above 480p is wasted download.
FORMATS = {
    "mp3": "ba[ext=m4a]/ba[ext=mp3]/ba/b[ext=mp3]/b[height<=480]/b",
    "mp4": "bv*[height<=480][vcodec^=avc1]+ba[ext=m4a]/bv*[height<=480]+ba/b[height<=480][ext=mp4]/b[height<=480]/b[ext=mp4]/b",
}
PLAYABLE = {".mov", ".mp4", ".m4v", ".mkv", ".webm", ".mp3", ".ogg", ".wav", ".flac", ".m4a"}
# (longest video in seconds, frames per second): keeps long imports off the disk.
FRAME_RATES = ((360, 18), (1200, 10), (MAX_VIDEO_SECONDS, 6))


class Refused(Exception):
    """A failure whose text is written for the person using Gen1."""


def limited(error):
    text = str(error).lower()
    return "not a bot" in text or "http error 429" in text or "too many requests" in text


def web_address(value):
    """Accept a public https page. Anything on this computer or network is refused."""
    parts = urlsplit(value)
    host = (parts.hostname or "").lower()
    if parts.scheme != "https" or not host or parts.username or parts.port not in (None, 443) or len(value) > 2000:
        raise Refused("Paste a full https link.")
    if re.search(r"(^|\.)(youtube\.com|youtu\.be|youtube-nocookie\.com)$", host):
        raise Refused("Paste a full YouTube video link.")
    try:
        found = {row[4][0] for row in socket.getaddrinfo(host, 443)}
    except OSError:
        raise Refused("That site could not be found.") from None
    if not all(ipaddress.ip_address(item.split("%")[0]).is_global for item in found):
        raise Refused("Only public sites can be used.")
    return value


def web_name(address):
    return "web-" + hashlib.sha256(address.encode()).hexdigest()[:16]


def explain(error):
    text = str(error).lower()
    if limited(error):
        return "This site is limiting your network right now. Try again later."
    if "unsupported url" in text:
        return "No video was found at this link."
    if "private video" in text or "members-only" in text or "join this channel" in text:
        return "This video is private or for members only."
    if "confirm your age" in text or "age-restricted" in text:
        return "This video is age-restricted, so it cannot be downloaded."
    if "drm" in text:
        return "This video is DRM protected and cannot be downloaded."
    if "not available" in text or "unavailable" in text or "removed" in text:
        return "This video is unavailable."
    if "getaddrinfo" in text or "timed out" in text or "urlopen error" in text:
        return "No connection. Check your internet."
    return "The download failed. Update yt-dlp and try again."


class Limited(Exception):
    """YouTube refused this network. The video itself may be fine."""


def media_length(path):
    import av
    with av.open(str(path)) as media:
        return media.duration / 1e6 if media.duration else 0


def fetch(address, mode, target, report):
    """Download one video into target. Returns (media file, cover file, info)."""
    import yt_dlp
    program = shutil.which("ffmpeg")
    if not program:
        import imageio_ffmpeg
        program = imageio_ffmpeg.get_ffmpeg_exe()
    limit = MAX_VIDEO_SECONDS if mode == "mp4" else MAX_AUDIO_SECONDS

    def check(info, *, incomplete):
        if info.get("is_live") or info.get("live_status") == "is_upcoming":
            raise Refused("Live streams cannot be downloaded.")
        if (info.get("duration") or 0) > limit:
            raise Refused("This video is over an hour. Choose MP3 for the audio." if mode == "mp4"
                          else "This recording is over three hours.")

    def progress(state):
        if state["status"] == "downloading":
            received = state.get("downloaded_bytes") or 0
            if received > MAX_BYTES:
                raise Refused("This video is too large.")
            report(received, state.get("total_bytes") or state.get("total_bytes_estimate") or 0)

    options = {
        "format": FORMATS[mode], "outtmpl": str(target / "media.%(ext)s"), "noplaylist": True,
        "playlist_items": "1", "quiet": True, "no_warnings": True, "noprogress": True, "color": "never",
        "ffmpeg_location": program, "match_filter": check, "progress_hooks": [progress],
        "socket_timeout": 20, "retries": 3, "writethumbnail": True, "merge_output_format": "mp4/mkv",
        "js_runtimes": {name: {} for name in ("deno", "node") if shutil.which(name)} or {"deno": {}},
        "postprocessors": [{"key": "FFmpegThumbnailsConvertor", "format": "jpg", "when": "before_dl"}],
    }
    with yt_dlp.YoutubeDL(options) as client:
        info = client.extract_info(address)
    if info.get("entries"):
        info = next(iter(info["entries"]))
    covers = sorted(target.glob("*.jpg"))
    files = [path for path in target.glob("media.*") if path.suffix.lower() not in (".jpg", ".png", ".webp", ".part")]
    if not files:
        raise ValueError("yt-dlp finished without a file")
    media = max(files, key=lambda path: path.stat().st_size)
    if media.suffix.lower() not in PLAYABLE:
        # The importer goes by the suffix, while ffmpeg reads the real container.
        media = media.rename(media.with_suffix(".ogg" if info.get("vcodec") == "none" else ".mkv"))
    return media, covers[0] if covers else None, info


class Library:
    """Jobs are keyed by (name, mode). The name is a YouTube ID or "web-" plus a hash of the link."""

    def __init__(self, folder):
        self.folder = folder
        self.location = ROOT / folder
        self.token = secrets.token_hex(24)
        self.guard = threading.Lock()
        self.youtube_turn = threading.Lock()
        self.web_turn = threading.Semaphore(2)
        self.next_request = 0
        self.blocked_until = 0
        self.cooldown = COOLDOWN
        self.wayback_until = 0
        self.archive_turn = threading.Lock()
        self.waiting = {}
        self.closed = False
        self.titles = {}
        self.labels = {}
        self.jobs = {}
        self.latest = None

    def update(self, key, **changes):
        with self.guard:
            self.jobs[key].update(changes)

    def snapshot(self, key):
        with self.guard:
            return dict(self.jobs.get(key, {"phase": "idle"}))

    def manifest(self, name):
        try:
            return json.loads((self.location / (name + ".json")).read_text(encoding="utf-8-sig"))
        except FileNotFoundError:
            return None
        except (OSError, ValueError):
            return {}

    def ready_path(self, name, mode):
        data = self.manifest(name)
        try:
            if not data or (not name.startswith("web-") and data["VideoId"] != name):
                return None
            files = [data["url"]] + (data["Frames"]["Sheets"] if mode == "mp4" else [])
            if mode == "mp4" and len(files) < 2:
                return None
            for value in files:
                path = (ROOT / value).resolve()
                if not path.is_relative_to(self.location.resolve()) or not path.is_file():
                    return None
            return f"{self.folder}/{name}.json"
        except (KeyError, TypeError):
            return None

    def linked_by_hand(self, name):
        data = self.manifest(name)
        return (data is not None and not name.startswith("web-")
                and not str(data.get("url", "")).startswith(f"{self.folder}/{name}-"))

    def queue(self, name, mode, address):
        key = (name, mode)
        with self.guard:
            self.latest = key
            job = self.jobs.get(key)
            if job and job["phase"] in {"queued", "downloading", "processing"}:
                return
            self.jobs[key] = {"phase": "queued"}
        threading.Thread(target=self.run, args=(name, mode, address), daemon=True).start()

    def minutes_left(self):
        return max(1, round((self.blocked_until - time.monotonic()) / 60))

    def from_youtube(self, name, mode, address):
        """Raises Limited without contacting YouTube while the network is still limited."""
        with self.youtube_turn:
            if time.monotonic() < self.blocked_until:
                raise Limited
            time.sleep(max(0, self.next_request - time.monotonic()))
            try:
                self.download(name, mode, address)
                self.cooldown = COOLDOWN
            except Exception as error:
                if limited(error):
                    self.blocked_until = time.monotonic() + self.cooldown
                    self.cooldown = min(self.cooldown * 2, LONGEST_COOLDOWN)
                    raise Limited from None
                raise
            finally:
                self.next_request = time.monotonic() + PAUSE

    def from_archive(self, name, mode, address):
        """Use a public Internet Archive copy of exactly this video, if one exists."""
        copies = [("https://archive.org/details/youtube-" + name, False),
                  ("https://web.archive.org/web/2oe_/http://wayback-fakeurl.archive.org/yt/" + name, True)]
        with self.archive_turn:
            for copy, wayback in copies:
                if wayback and time.monotonic() < self.wayback_until:
                    continue
                try:
                    self.download(name, mode, address, copy)
                    return True
                except Refused:
                    raise
                except Exception as error:
                    if wayback and limited(error):
                        self.wayback_until = time.monotonic() + COOLDOWN
        return False

    def run(self, name, mode, address):
        key = (name, mode)
        try:
            cached = self.ready_path(name, mode)
            if not cached:
                if self.linked_by_hand(name):
                    raise Refused("You linked your own file to this video. Use My imports.")
                if name.startswith("web-"):
                    with self.web_turn:
                        self.download(name, mode, web_address(address))
                else:
                    try:
                        self.from_youtube(name, mode, address)
                    except Limited:
                        if not self.from_archive(name, mode, address):
                            with self.guard:
                                if len(self.waiting) < MAX_WAITING:
                                    self.waiting[key] = address
                            self.update(key, phase="waiting", minutes=self.minutes_left())
                            return
                cached = self.ready_path(name, mode)
                if not cached:
                    raise ValueError("the import is incomplete")
            self.update(key, phase="ready", manifest=cached)
        except Refused as error:
            self.update(key, phase="error", message=str(error))
        except Exception as error:
            if sys.stderr:
                print(f"{name} {mode}: {type(error).__name__}: {error}", file=sys.stderr, flush=True)
            self.update(key, phase="error", message=explain(error))

    def retry_waiting(self):
        """Ask YouTube once per cooldown. The first success releases the rest, still one at a time."""
        while not self.closed:
            time.sleep(5)
            with self.guard:
                key = next(iter(self.waiting), None)
                if not key or time.monotonic() < self.blocked_until:
                    continue
                address = self.waiting.pop(key)
            try:
                self.from_youtube(*key, address)
                self.update(key, phase="ready", manifest=self.ready_path(*key))
            except Limited:
                with self.guard:
                    self.waiting = {key: address, **self.waiting}
                self.update(key, phase="waiting", minutes=self.minutes_left())
            except Refused as error:
                self.update(key, phase="error", message=str(error))
            except Exception as error:
                self.update(key, phase="error", message=explain(error))

    def download(self, name, mode, address, copy=None):
        key = (name, mode)
        web = name.startswith("web-")
        with tempfile.TemporaryDirectory(prefix="gen1-youtube-") as temp:
            self.update(key, phase="downloading", received=0, total=0)
            source, cover, info = fetch(copy or address, mode, Path(temp),
                                        lambda got, size: self.update(key, received=int(got), total=int(size)))
            self.update(key, phase="processing")
            length = info.get("duration") or media_length(source)
            if length > (MAX_VIDEO_SECONDS if mode == "mp4" else MAX_AUDIO_SECONDS):
                raise Refused("This recording is too long.")
            title, artist = self.titles.get(name, ("", "")) if copy else ("", "")
            rate = next((fps for longest, fps in FRAME_RATES if length <= longest), 6)
            try:
                file, record = runpy.run_path(str(IMPORTER))["export"](SimpleNamespace(
                    file=str(source), format=mode, title=title or info.get("track") or info.get("title") or name,
                    artist=artist or info.get("artist") or info.get("channel") or info.get("uploader") or info.get("creator") or "",
                    url="" if web else address, folder=self.folder, fps=rate, cover=str(cover or ""), lyrics="", root=str(ROOT),
                ))
                if web:
                    # Without a YouTube link the importer names the manifest after the temporary file.
                    record["SourceURL"] = address
                    target = self.location / (name + ".json")
                    draft = target.with_suffix(".tmp")
                    draft.write_text(json.dumps(record, ensure_ascii=False, indent=2), encoding="utf-8")
                    os.replace(draft, target)
                    (ROOT / file).unlink()
            except Exception as error:
                if sys.stderr:
                    print(f"{name} import: {type(error).__name__}: {error}", file=sys.stderr, flush=True)
                raise Refused("The video downloaded, but it could not be converted.") from error

    def publish(self):
        CAPABILITY.parent.mkdir(parents=True, exist_ok=True)
        swap = CAPABILITY.with_suffix(".tmp")
        swap.write_text(json.dumps({"version": 1, "token": self.token, "folder": self.folder,
                                    "any": True, "links": True, "videos": []}), encoding="utf-8")
        os.replace(swap, CAPABILITY)

    def close(self):
        self.closed = True
        try:
            if json.loads(CAPABILITY.read_text(encoding="utf-8")).get("token") == self.token:
                CAPABILITY.unlink()
        except (OSError, ValueError):
            pass


def handler(library):
    class Handler(http.server.BaseHTTPRequestHandler):
        timeout = 10

        def log_message(self, *args):
            pass

        def respond(self, status, data):
            body = json.dumps(data, separators=(",", ":")).encode()
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def route(self, start):
            given = self.headers.get("Authorization", "").encode("latin-1", "replace")
            if not secrets.compare_digest(given, ("Bearer " + library.token).encode()):
                self.respond(403, {"message": "Connect your local media library."})
                return
            if self.headers.get("Origin") not in (None, "null"):
                self.respond(403, {"message": "Use Gen1 to connect."})
                return
            address = urlsplit(self.path)
            fields = parse_qs(address.query)
            match = re.fullmatch(r"/import/([a-zA-Z0-9_-]{11})", address.path)
            mode = fields.get("format", ["mp4"])[0].lower()
            link = self.headers.get("X-Gen1-Link", "").strip()
            if mode not in FORMATS or not (match or (address.path == "/link" and link)):
                self.respond(404, {"message": "Use a video link."})
                return
            name = match[1] if match else web_name(link)
            if start and match:
                # The hub knows the title from its search. Archived files often do not carry one.
                library.titles[name] = tuple(unquote(self.headers.get(field, ""))[:200] for field in ("X-Gen1-Title", "X-Gen1-Artist"))
            if start:
                library.queue(name, mode, "https://www.youtube.com/watch?v=" + name if match else link)
            self.respond(200, library.snapshot((name, mode)))

        def do_POST(self):
            self.route(True)

        def do_GET(self):
            self.route(False)

    return Handler


class Server(http.server.ThreadingHTTPServer):
    # Windows lets two servers share a port when address reuse is on.
    allow_reuse_address = False
    daemon_threads = True


def use_workspace(workspace):
    global ROOT, CAPABILITY
    ROOT = workspace
    CAPABILITY = workspace / "XLQPGen1Gui" / "PublicMediaLibrary.json"


def wanted():
    """The newest switched-on request from any executor that keeps a workspace folder in LocalAppData."""
    best = None
    for file in Path(os.environ["LOCALAPPDATA"]).glob("*/workspace/" + REQUEST.as_posix()):
        try:
            data = json.loads(file.read_text(encoding="utf-8"))
            root = file.parents[1].resolve()
            folder = (root / data["folder"]).resolve()
            if data.get("version") != 1 or data.get("enabled") is not True or folder == root or not folder.is_relative_to(root):
                continue
            row = (file.stat().st_mtime, root, folder)
        except (OSError, ValueError, KeyError, TypeError, AttributeError):
            continue
        if best is None or row[0] > best[0]:
            best = row
    return best and best[1:]


def open_panel():
    """Used by the Start menu entry. Works whether or not the helper was already running."""
    import panel
    for _ in range(40):
        try:
            socket.create_connection(("127.0.0.1", panel.PORT), timeout=1).close()
            os.startfile(f"http://127.0.0.1:{panel.PORT}")
            return
        except OSError:
            time.sleep(.5)


def follow():
    """Serve while Gen1's switch is on. The control panel stays reachable so it can be turned on there too."""
    import msvcrt
    import panel
    lock = open(Path(__file__).resolve().with_name("helper.lock"), "a+")
    for attempt in range(20):  # after an update the previous process needs a moment to leave
        try:
            lock.seek(0)
            msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
            break
        except OSError:
            time.sleep(.5)
    else:
        return
    state = SimpleNamespace(active=None, library=None, restart=False)
    server = None
    try:
        panel.start(globals(), state)
    except OSError:
        pass  # the port is taken: Gen1 still works without the panel
    while True:
        choice = None if state.restart else wanted()
        if choice != state.active:
            if server:
                state.library.close()
                server.shutdown()
                server.server_close()
                server = None
            state.active = state.library = None
            if choice:
                root, folder = choice
                use_workspace(root)
                try:
                    folder.mkdir(parents=True, exist_ok=True)
                    library = Library(folder.relative_to(root).as_posix())
                    server = Server(("127.0.0.1", PORT), handler(library))
                except OSError:
                    time.sleep(3)
                    continue
                library.publish()
                threading.Thread(target=server.serve_forever, daemon=True).start()
                threading.Thread(target=library.retry_waiting, daemon=True).start()
                state.active, state.library = choice, library
        if state.restart:
            import subprocess
            subprocess.Popen([sys.executable, str(Path(__file__).resolve()), "--follow"],
                             cwd=str(Path(__file__).resolve().parent),
                             creationflags=subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP)
            os._exit(0)
        time.sleep(1)


def window(library):
    import tkinter as tk
    from tkinter import ttk
    root = tk.Tk()
    root.title("Gen1 YouTube Downloader")
    root.minsize(465, 170)
    box = ttk.Frame(root, padding=20)
    box.pack(fill="both", expand=True)
    ttk.Label(box, text="YouTube Downloader", font=("Segoe UI", 16, "bold")).pack(anchor="w")
    ttk.Label(box, text="Keep this open. Find a video in Gen1 and press Download.", wraplength=420).pack(anchor="w", pady=(12, 10))
    status = tk.StringVar()
    ttk.Label(box, textvariable=status, wraplength=420).pack(anchor="w")
    ttk.Button(box, text="Close", command=root.destroy).pack(anchor="e", pady=(8, 0))

    def update():
        job = library.snapshot(library.latest)
        labels = {"idle": "Ready", "queued": "Queued", "downloading": "Downloading…",
                  "processing": "Preparing audio and video…", "ready": "Recording ready",
                  "waiting": "YouTube is limiting this network. The video is queued."}
        status.set(labels.get(job["phase"]) or job.get("message", "Download failed"))
        root.after(250, update)

    update()
    root.mainloop()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--folder", default=FOLDER, help="the Folder from YouTubeMusic in your hub config")
    parser.add_argument("--headless", action="store_true")
    parser.add_argument("--open", action="store_true", help="with --follow: also show the control panel")
    parser.add_argument("--follow", action="store_true", help="run in the background and obey the switch in Gen1")
    args = parser.parse_args()
    # A packaged JavaScript runtime sits beside the Python that runs this file.
    os.environ["PATH"] = str(Path(sys.executable).parent) + os.pathsep + os.environ.get("PATH", "")
    if args.follow:
        if args.open:
            threading.Thread(target=open_panel, daemon=False).start()
        follow()
        return

    def stop(message):
        if args.headless:
            parser.error(message)
        from tkinter import messagebox
        messagebox.showerror("Gen1 YouTube Downloader", message)
        raise SystemExit(1)

    root = ROOT.resolve()
    folder = (root / args.folder).resolve()
    if not root.is_dir() or not folder.is_relative_to(root) or folder == root:
        stop("Choose a music folder inside Wave's workspace.")
    if not IMPORTER.is_file():
        stop("Keep this file beside Import-YouTube.pyw.")
    missing = []
    for module in ("yt_dlp", "imageio_ffmpeg", "av"):
        try:
            __import__(module)
        except ImportError:
            missing.append({"yt_dlp": "yt-dlp", "imageio_ffmpeg": "imageio-ffmpeg"}.get(module, module))
    if missing:
        stop("Install the missing packages first:\npip install " + " ".join(missing))
    folder.mkdir(parents=True, exist_ok=True)
    library = Library(folder.relative_to(root).as_posix())
    try:
        server = Server(("127.0.0.1", PORT), handler(library))
    except OSError:
        stop("Another Gen1 download helper is already open.")
    with server:
        library.publish()
        threading.Thread(target=server.serve_forever, daemon=True).start()
        threading.Thread(target=library.retry_waiting, daemon=True).start()
        try:
            if args.headless:
                print("Gen1 YouTube Downloader ready.", flush=True)
                while True:
                    time.sleep(3600)
            window(library)
        except KeyboardInterrupt:
            pass
        finally:
            library.close()
            server.shutdown()


if __name__ == "__main__":
    main()
