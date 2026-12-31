"""Import a local video or an upload exported from YouTube Studio into Gen1."""
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
from urllib.parse import parse_qs, urlparse


def video_key(text):
    text=text.strip()
    if re.fullmatch(r"[\w-]{11}",text,re.ASCII):
        return text
    url=urlparse(text if "://" in text else "https://"+text)
    host=(url.hostname or "").removeprefix("www.")
    fields=url.path.strip("/").split("/")
    key=""
    if host=="youtu.be":
        key=fields[0]
    elif host in ("youtube.com","music.youtube.com","m.youtube.com","studio.youtube.com","youtube-nocookie.com"):
        if fields[0]=="watch":
            key=parse_qs(url.query).get("v",[""])[0]
        elif len(fields)>1 and fields[0] in ("embed","shorts","live","v","video"):
            key=fields[1]
    if not re.fullmatch(r"[\w-]{11}",key,re.ASCII):
        raise ValueError("Use a YouTube video link or leave the link blank for a local video.")
    return key


def ffmpeg():
    program=shutil.which("ffmpeg")
    if program:
        return program
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


def export(args):
    source=Path(args.file).expanduser().resolve(strict=True)
    if not source.is_file() or source.suffix.lower() not in {".mov",".mp4",".m4v",".mkv",".webm",".mp3",".ogg",".wav",".flac",".m4a"}:
        raise ValueError("Choose a local MP4, MOV, WebM, MKV or audio file.")
    import av
    import uuid
    with av.open(str(source),options={"protocol_whitelist":"file,pipe"}) as media:
        audio=bool(media.streams.audio)
        video=any(not (int(s.disposition)&1024) for s in media.streams.video)
        length=media.duration/1e6 if media.duration else 0
        tags={key.lower():value for key,value in media.metadata.items()}
    if not audio and not video:
        raise ValueError("This file has no audio or video stream.")
    mode=getattr(args,"format","auto").lower()
    if mode=="mp3" and not audio:
        raise ValueError("This recording has no audio. Choose a file with a soundtrack.")
    if mode=="mp4" and not video:
        raise ValueError("MP4 needs a video. Choose MP3 for an audio file.")
    if mode=="mp3":
        video=False
    root=Path(getattr(args,"root","") or Path(os.environ["LOCALAPPDATA"])/"Wave"/"workspace")
    library=(root/args.folder).resolve()
    if not library.is_relative_to(root.resolve()):
        raise ValueError("Choose a folder in the Wave workspace.")
    library.mkdir(parents=True,exist_ok=True)
    key=video_key(args.url) if args.url else "clip-"+hashlib.sha256(str(source).encode()).hexdigest()[:12]
    target=library/(key+".json")
    title=args.title or tags.get("title") or source.stem
    artist=args.artist or tags.get("artist") or tags.get("album_artist") or ""
    with tempfile.TemporaryDirectory(prefix=".import-",dir=library) as tmp:
        staging=Path(tmp)
        saved=library/(key+"-"+uuid.uuid4().hex[:8])
        def location(name):
            return (saved/name).relative_to(root).as_posix()
        def run(*flags):
            cmd=[ffmpeg(),"-nostdin","-hide_banner","-loglevel","error","-protocol_whitelist","file,pipe",
                 "-i",str(source),*flags]
            result=subprocess.run(cmd,capture_output=True,creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
            if result.returncode:
                raise ValueError("Media conversion failed. Check the recording and available storage.")
        record={"name":title,"Artist":artist,"Channel":artist,
                "PlaybackFormat":"MP4" if video else "MP3","Duration":length}
        if source.is_relative_to(root):
            record["SourceFile"]=source.relative_to(root).as_posix()
        if args.url:
            record.update(VideoId=key,SourceURL="https://www.youtube.com/watch?v="+key)
        if audio:
            run("-map","0:a:0","-vn","-c:a","libmp3lame","-q:a","2","-ar","48000",str(staging/"track.mp3"))
            with av.open(str(staging/"track.mp3")) as check:
                if not check.streams.audio or not next(check.decode(audio=0),None):
                    raise ValueError("No playable audio was produced.")
            record["url"]=location("track.mp3")
        lyrics=Path(args.lyrics) if args.lyrics else source.with_suffix(".lrc")
        if lyrics.is_file() and lyrics.suffix.lower()==".lrc":
            if lyrics.stat().st_size>524288:
                raise ValueError("The lyric file exceeds 512 KB.")
            (staging/"track.lrc").write_text(lyrics.read_text(encoding="utf-8-sig"),encoding="utf-8")
            record["LyricsPath"]=location("track.lrc")
        art=Path(args.cover) if args.cover else next((source.with_suffix(ext) for ext in (".jpg",".png",".jpeg") if source.with_suffix(ext).is_file()),None)
        if art and art.suffix.lower() in (".jpg",".png",".jpeg"):
            name="cover"+art.suffix.lower()
            shutil.copyfile(art,staging/name)
            record["ImagePath"]=location(name)
        elif video:
            run("-map","0:V:0","-an","-frames:v","1","-vf","scale=768:-2","-q:v","3",str(staging/"cover.jpg"))
            record["ImagePath"]=location("cover.jpg")
        if video:
            if source.suffix.lower()==".mp4":
                if source.is_relative_to(root):
                    record["VideoPath"]=source.relative_to(root).as_posix()
                else:
                    shutil.copyfile(source,staging/"video.mp4")
                    record["VideoPath"]=location("video.mp4")
            elif mode=="mp4":
                run("-map","0:V:0","-map","0:a:0?","-c:v","libx264","-pix_fmt","yuv420p","-preset","veryfast",
                    "-vf","scale=trunc(iw/2)*2:trunc(ih/2)*2","-c:a","aac","-movflags","+faststart",str(staging/"video.mp4"))
                record["VideoPath"]=location("video.mp4")
            pattern="sheet-%05d.jpg"
            # Six frames fit within a single 1008 x 852 Roblox texture.
            rate=args.fps
            filters=(f"fps={rate},scale=504:284:force_original_aspect_ratio=decrease,"
                     "pad=504:284:(ow-iw)/2:(oh-ih)/2,setsar=1,tile=2x3:nb_frames=6")
            run("-map","0:V:0","-an","-vf",filters,"-fps_mode","vfr","-q:v","3","-start_number","1",str(staging/pattern))
            sheets=sorted(staging.glob("sheet-*.jpg"))
            if not sheets:
                raise ValueError("The video yielded no frames.")
            count=min(len(sheets)*6,max(1,round(length*rate))) if length else len(sheets)*6
            record["Frames"]={"FPS":rate,"Width":504,"Height":284,"Columns":2,"Rows":3,"Count":count,
                              "Sheets":[location(path.name) for path in sheets]}
        # Publish the manifest last. A failed import leaves the previous recording usable.
        doc=staging/"index.json"
        doc.write_text(json.dumps(record,ensure_ascii=False,indent=2),encoding="utf8")
        staging.rename(saved)
        os.replace(saved/"index.json",target)
    return target.relative_to(root).as_posix(),record


def interface(args):
    import tkinter as tk
    from tkinter import ttk, filedialog, messagebox
    import webbrowser
    import threading
    import queue
    window=tk.Tk()
    window.title("Gen1  •  Import media")
    window.geometry("640x540")
    window.minsize(590,535)
    window.columnconfigure(0,weight=1)
    box=ttk.Frame(window,padding=24)
    box.grid(sticky="nsew")
    box.columnconfigure(1,weight=1)
    ttk.Label(box,text="Import media",font=("Segoe UI",17,"bold")).grid(row=0,column=0,columnspan=3,sticky="w")
    ttk.Label(box,text="Choose your own local recording or a download from YouTube Studio.").grid(row=1,column=0,columnspan=3,sticky="w",pady=(4,16))
    fields={}
    format_choice=tk.StringVar(value=args.format)
    def choose(key):
        selection=filedialog.askopenfilename(title="Choose "+key,initialdir=str(Path.home()/"Downloads"),
            filetypes={"file":[("Media","*.mp4 *.mov *.mkv *.webm *.m4v *.mp3 *.ogg *.flac *.m4a *.wav")],
                       "cover":[("Cover","*.png *.jpg *.jpeg")],"lyrics":[("Timed lyrics","*.lrc")]}[key])
        if selection:fields[key].set(selection)
    rows=[("url","YouTube link"),("file","Recording"),("title","Track title"),("artist","Artist"),("cover","Cover art"),("lyrics","Lyrics file")]
    for i,(key,label) in enumerate(rows,2):
        fields[key]=tk.StringVar(value=getattr(args,key) or "")
        ttk.Label(box,text=label).grid(row=i,column=0,sticky="w",padx=(0,14),pady=8)
        ttk.Entry(box,textvariable=fields[key]).grid(row=i,column=1,sticky="ew",ipady=4)
        if key in ("file","cover","lyrics"):
            ttk.Button(box,text="Choose…",command=lambda k=key:choose(k)).grid(row=i,column=2,padx=(12,0))
        if key=="url":
            ttk.Button(box,text="Open Studio",command=lambda:webbrowser.open("https://studio.youtube.com/")).grid(row=i,column=2,padx=(12,0))
    ttk.Label(box,text="Format").grid(row=8,column=0,sticky="w",pady=10)
    formats=ttk.Frame(box)
    formats.grid(row=8,column=1,columnspan=2,sticky="w")
    for label,value in (("Auto","auto"),("MP3  •  Audio","mp3"),("MP4  •  Video + audio","mp4")):
        ttk.Radiobutton(formats,text=label,variable=format_choice,value=value).pack(side="left",padx=(0,18))
    status=tk.StringVar(value="Choose the recording. A YouTube link is optional. Find the result in Gen1 under My imports.")
    ttk.Label(box,textvariable=status,wraplength=540).grid(row=9,column=0,columnspan=3,sticky="w",pady=(12,8))
    events=queue.Queue()
    def done():
        if events.empty():
            window.after(170,done)
            return
        ok,info=events.get()
        submit.configure(state="normal")
        if not ok:
            status.set("Import failed")
            messagebox.showerror("Import media",info)
            return
        path,record=info
        link=record.get("SourceURL") or path
        window.clipboard_clear()
        window.clipboard_append(link)
        status.set("Ready. Open YouTube → My imports, or paste the copied link into Music or Background.")
        messagebox.showinfo("Imported",link+"\n\nCopied to your clipboard.")
    def start():
        for key,variable in fields.items():setattr(args,key,variable.get().strip())
        if not args.file:
            messagebox.showerror("Choose a file","Select your local recording.")
            return
        args.format=format_choice.get()
        submit.configure(state="disabled")
        status.set("Importing audio, artwork and background frames…")
        def worker():
            try:events.put((True,export(args)))
            except Exception as error:events.put((False,str(error)))
        threading.Thread(target=worker).start()
        window.after(170,done)
    submit=ttk.Button(box,text="Import into Gen1",command=start)
    submit.grid(row=10,column=0,columnspan=3,sticky="ew",pady=6,ipady=5)
    window.mainloop()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    for key in ("url","file","title","artist","cover","lyrics"):parser.add_argument("--"+key,default="")
    parser.add_argument("--folder",default="VerbalHubExample/Music")
    parser.add_argument("--format",type=str.lower,default="auto",choices=("auto","mp3","mp4"))
    parser.add_argument("--fps",type=int,default=24,choices=(6,8,10,12,15,20,24))
    args=parser.parse_args()
    if args.file:
        path,record=export(args)
        print(path,record.get("Frames",{}).get("Count",0),"frames","audio" if "url" in record else "silent")
    else:interface(args)
