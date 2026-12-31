# Gen1 MCP

Connects AI apps such as Claude Code, Codex, Antigravity, Grok and Cursor to the Gen1 hub in Roblox, lets you chat with them there, and installs the media helper the hub uses for MP3 and MP4. Everything runs on your own Windows PC.

## Set it up

**With your AI:** in Gen1, press **Connect to MCP** and paste the text into your AI app. It reads [AGENTS.md](AGENTS.md) and does the rest. It has to be an app that can run commands on your PC.

**By hand:** open PowerShell, paste these two lines and press Enter:

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/setup.ps1 -OutFile "$env:TEMP\gen1-setup.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gen1-setup.ps1"
```

Restart your AI apps once. Then join a game, run the hub and ask your AI: *what is in my Gen1 hub?*

Only the MCP, without the media helper: run `$env:GEN1_NO_MEDIA = '1'` first.

## Chat with Grok and Antigravity in the hub

Claude Code and Codex work in the hub's chat once they are on your PC. Grok (also known as Cursor's agent) and Antigravity need their official command line tool. Ask your AI to *set up Grok and Antigravity for my Gen1 hub*, or do it yourself:

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/setup.ps1 -OutFile "$env:TEMP\gen1-setup.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gen1-setup.ps1" -Apps grok,antigravity
```

If you are not signed in, a window opens where you do that in your browser. Grok uses your Cursor account. If its page says "Sign-in failed", sign in at [cursor.com](https://cursor.com) in that browser first, then run `grok login` again. After that, the model button beside Send in the hub's chat picks their model and reasoning. The usage ring there shows how much of each plan is used, as the app itself reports it. Messages count towards your own plan with that app, and the hub lists the Grok and Antigravity chats that were started in the hub.

## What setup does

- Saves the bridge `gen1-mcp.ps1` in `%LOCALAPPDATA%\Gen1Helper` and adds it as `gen1` to the AI apps it finds. Before it changes a settings file for the first time, it keeps a copy that ends in `.before-gen1`.
- Installs the media helper with yt-dlp, Deno, ffmpeg and PyAV, a few hundred MB. It uses your Python 3.10 or newer, or installs Python 3.12 with winget if there is none.
- Adds **Gen1 Media Helper** to your Startup folder and Start menu.

It needs no administrator rights. Run it again to update.

## How it works

The hub and the bridge leave each other small files in your executor's `workspace` folder, so it works with every executor that has one. Your AI app starts the bridge itself. Nothing goes over the network.

You decide in the hub which tools an AI may use, and scripts are shown to you before they run unless you allowed them.

The media helper and its control panel, <http://127.0.0.1:38964>, listen on `127.0.0.1` only. Other computers cannot reach them.

## Companion moves

The emotes, sword moves and the sword of the hub's companion are a module of their own in [companion](companion). You can use it in your own scripts.

## Remove

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Gen1Helper\uninstall.ps1"
```

Add `-McpOnly` to keep the media helper. Your downloads stay in the executor's workspace.

## Good to know

- YouTube limits some networks. The helper then looks for a public copy in the Internet Archive, or queues the video and tries again later. It does not get around the limit.
- MP4 up to 1 hour, MP3 up to 3 hours. No live streams, private or DRM-protected videos.
- Only download what you have the right to. Downloads are done by [yt-dlp](https://github.com/yt-dlp/yt-dlp).
