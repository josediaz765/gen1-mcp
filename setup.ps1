# Gen1: connects AI apps to the Gen1 hub in Roblox and installs the media helper. For Windows.
# Safe to run again, which also updates everything. It installs into your own user folder and needs no administrator rights.
#   1. The MCP bridge (gen1-mcp.ps1) is saved and added as "gen1" to the AI apps on this PC.
#   2. The media helper is installed. It downloads MP3 and MP4 for the hub, and starts with Windows.
# To skip the media helper, set $env:GEN1_NO_MEDIA = '1' first. uninstall.ps1 undoes all of it.
#
# -Apps grok, antigravity   instead of the media helper, gets those two ready to chat in the hub: installs their official
#                           command line tool when it is missing, and opens a window to sign in when that is needed.
param([string[]]$Apps = @())
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $source = if ($env:GEN1_SOURCE) { $env:GEN1_SOURCE } else { 'https://raw.githubusercontent.com/josediaz765/gen1-mcp/main' }
    $folder = Join-Path $env:LOCALAPPDATA 'Gen1Helper'
    $bridge = Join-Path $folder 'gen1-mcp.ps1'
    $venv = Join-Path $folder 'venv'
    $inner = Join-Path $venv 'Scripts\python.exe'

    function Get-Part($name) {
        $target = Join-Path $folder $name
        Invoke-WebRequest -UseBasicParsing -Uri "$source/$name" -OutFile "$target.new"
        Move-Item -Force "$target.new" $target
    }
    function Connect-Apps {
        # The bridge adds itself, and the media helper once that is there. It runs in its own PowerShell, whatever this one allows.
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bridge install | Out-Host
    }
    # The official installer of another tool, saved as a file first so it can be read and scanned.
    function Install-Tool($name, $address) {
        $file = Join-Path $env:TEMP "gen1-get-$name.ps1"
        Invoke-WebRequest -UseBasicParsing -Uri $address -OutFile $file
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $file | Out-Host
        Remove-Item -Force $file -ErrorAction SilentlyContinue
    }
    # A window of its own, because the person signs in there. Nothing about it passes through this script or an AI.
    function Open-SignIn($title, $exe, $after) {
        $line = "`$Host.UI.RawUI.WindowTitle = '$title'; Write-Host 'Sign in to $title in your browser. This window closes by itself.'; & '$exe' login"
        if ($after) { $line += "; & '$exe' $after | Out-Null" }
        Start-Process powershell.exe -ArgumentList '-NoProfile', '-Command', "`"$line`""
        Write-Host "$title`: a window opened. Sign in there, in your browser. Then it is ready." -ForegroundColor Yellow
    }
    function Add-Grok {
        $exe = Join-Path $env:USERPROFILE '.grok\bin\grok.exe'
        Write-Host 'Grok (Cursor''s agent): getting the newest version...'
        Install-Tool 'grok' 'https://x.ai/cli/unified/install.ps1'
        if (-not (Test-Path $exe)) { throw 'the installer finished, but grok.exe is not there.' }
        if ("$(& $exe models 2>&1)" -match 'not authenticated') { Open-SignIn 'Grok' $exe 'models' } else { Write-Host 'Grok: ready.' -ForegroundColor Green }
    }
    function Add-Antigravity {
        $exe = Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'
        if (-not (Test-Path $exe)) { Write-Host 'Antigravity: getting its command line tool...'; Install-Tool 'antigravity' 'https://antigravity.google/cli/install.ps1' }
        if (-not (Test-Path $exe)) { throw 'the installer finished, but agy.exe is not there.' }
        # It normally shares the sign-in of the Antigravity app.
        $null = & $exe login --status 2>&1
        if ($LASTEXITCODE -ne 0) { Open-SignIn 'Antigravity' $exe } else { Write-Host 'Antigravity: ready.' -ForegroundColor Green }
    }
    function Find-Python {
        $names = @(
            (Get-Command py -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source),
            (Get-Command python -All -ErrorAction SilentlyContinue | Where-Object { $_.Source -notlike '*\WindowsApps\*' } | Select-Object -First 1 -ExpandProperty Source),
            (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe')
        )
        foreach ($name in $names) {
            if (-not $name -or -not (Test-Path $name)) { continue }
            $ErrorActionPreference = 'Continue'
            $found = & $name -c "import sys; print(sys.executable if sys.version_info >= (3, 10) and sys.maxsize > 2**32 else '')" 2>$null
            $ErrorActionPreference = 'Stop'
            if ($LASTEXITCODE -eq 0 -and $found) { return [string]$found }
        }
    }
    function Invoke-Checked($what, $program, $arguments) {
        $ErrorActionPreference = 'Continue'
        & $program @arguments 2>&1 | ForEach-Object { "$_" } | Where-Object { $_ -match '^ERROR' } | Write-Host
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -ne 0) { throw "$what failed (code $code)." }
    }

    # ------------------------------------------------------------ 1. The MCP
    Write-Host ''
    Write-Host 'Gen1 setup' -ForegroundColor Cyan
    Write-Host "Installs to $folder"
    try {
        New-Item -ItemType Directory -Force $folder | Out-Null
        Get-Part 'gen1-mcp.ps1'
        Get-Part 'uninstall.ps1'
        Connect-Apps
        Write-Host 'MCP: ready.' -ForegroundColor Green
    } catch {
        Write-Host "MCP: stopped. $($_.Exception.Message)" -ForegroundColor Red
        return
    }
    $Apps = @($Apps | ForEach-Object { $_ -split '[,\s]+' } | Where-Object { $_ } | ForEach-Object { $_.ToLower() -replace '^cursor$', 'grok' } | Select-Object -Unique)
    if ($Apps.Count) {
        foreach ($app in $Apps) {
            Write-Host ''
            $ErrorActionPreference = 'Continue'
            try {
                if ($app -eq 'grok') { Add-Grok } elseif ($app -eq 'antigravity') { Add-Antigravity } else { Write-Host "Unknown app: $app. This knows grok and antigravity." -ForegroundColor Yellow }
            } catch { Write-Host "$app`: stopped. $($_.Exception.Message)" -ForegroundColor Red }
        }
        return
    }
    if ($env:GEN1_NO_MEDIA -eq '1') { Write-Host 'Media helper: skipped, as asked.'; return }

    # ------------------------------------------------------------ 2. The media helper
    Write-Host ''
    Write-Host 'Gen1 media helper' -ForegroundColor Cyan
    Write-Host 'The first time takes a few minutes and a few hundred MB. It starts with Windows and only works while the switch in Gen1 is on.'
    try {
        $python = Find-Python
        if (-not $python) {
            if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'Python 3.10 or newer is missing. Install it from python.org and run this again.' }
            Write-Host '1/4  Installing Python...'
            Invoke-Checked 'Installing Python' 'winget' @('install', '--id', 'Python.Python.3.12', '-e', '--scope', 'user', '--silent', '--accept-package-agreements', '--accept-source-agreements')
            $python = Find-Python
            if (-not $python) { throw 'Python was installed but not found. Open a new PowerShell window and run this again.' }
        } else { Write-Host "1/4  Python found: $python" }

        $program = Join-Path $folder 'YouTube-Downloader.pyw'
        Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($program) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

        Write-Host '2/4  Downloading the helper...'
        foreach ($name in 'YouTube-Downloader.pyw', 'Import-YouTube.pyw', 'panel.py', 'panel.html', 'mcp_server.py') { Get-Part $name }

        Write-Host '3/4  Installing yt-dlp and the converter...'
        if (-not (Test-Path $inner)) { Invoke-Checked 'Creating the Python environment' $python @('-m', 'venv', $venv) }
        Invoke-Checked 'Installing packages' $inner @('-m', 'pip', 'install', '--quiet', '--disable-pip-version-check', '--upgrade', '--upgrade-strategy', 'only-if-needed', 'yt-dlp[default,deno]')
        Invoke-Checked 'Installing the converter' $inner @('-m', 'pip', 'install', '--quiet', '--disable-pip-version-check', 'imageio-ffmpeg', 'av')

        Write-Host '4/4  Starting...'
        if ($env:GEN1_NO_START -ne '1') {
            $runner = Join-Path $venv 'Scripts\pythonw.exe'
            $arguments = '"' + $program + '" --follow'
            foreach ($place in @(@('Startup', ''), @('Programs', ' --open'))) {
                $home_ = [Environment]::GetFolderPath($place[0])
                if (-not $home_) { continue }
                $link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $home_ 'Gen1 Media Helper.lnk'))
                $link.TargetPath = $runner
                $link.Arguments = $arguments + $place[1]
                $link.WorkingDirectory = $folder
                $link.Save()
            }
            Start-Process -FilePath $runner -ArgumentList $arguments -WorkingDirectory $folder
        }
        Connect-Apps
        Write-Host 'Media helper: ready.' -ForegroundColor Green
        Write-Host 'Its control panel: http://127.0.0.1:38964 (also "Gen1 Media Helper" in the Start menu)'
    } catch {
        Write-Host "Media helper: stopped. $($_.Exception.Message)" -ForegroundColor Red
        Write-Host 'The MCP works without it. Only MP4 and some downloads in the hub need the helper.'
    }
    Write-Host "To remove everything: powershell -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $folder 'uninstall.ps1')`""
}
