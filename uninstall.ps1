# Removes the Gen1 MCP and the Gen1 media helper from this PC. Songs and videos you downloaded stay in your executor's workspace.
# With -McpOnly the media helper stays.
# Copies of Grok and Antigravity chats that started in the hub go too. The chats stay in those apps themselves.
param([switch]$McpOnly)
$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:LOCALAPPDATA 'Gen1Helper'
$utf8 = New-Object Text.UTF8Encoding $false
$names = if ($McpOnly) { @('gen1') } else { @('gen1', 'gen1-helper') }

# Cuts one entry out of the text, so the rest of the file stays exactly as it was.
function Remove-Json($path, $key, $name) {
    $old = [IO.File]::ReadAllText($path)
    $data = $old | ConvertFrom-Json
    if (-not $data.$key -or -not $data.$key.$name) { return $false }
    $list = [regex]::Match($old, '"' + $key + '"\s*:\s*\{')
    $start = [regex]::new('"' + [regex]::Escape($name) + '"\s*:\s*\{').Match($old, $list.Index + $list.Length)
    if (-not $list.Success -or -not $start.Success) { throw 'its settings file has an unusual layout' }
    $depth = 0; $inside = $false; $end = -1
    for ($i = $start.Index + $start.Length - 1; $i -lt $old.Length; $i++) {
        $char = $old[$i]
        if ($inside) { if ($char -eq '\') { $i++ } elseif ($char -eq '"') { $inside = $false }; continue }
        if ($char -eq '"') { $inside = $true } elseif ($char -eq '{') { $depth++ } elseif ($char -eq '}') { $depth--; if ($depth -eq 0) { $end = $i + 1; break } }
    }
    if ($end -lt 0) { throw 'its settings file has an unusual layout' }
    $before = $old.Substring(0, $start.Index); $after = $old.Substring($end)
    if ($after -match '^\s*,') { $after = $after.Substring($Matches[0].Length); $before = $before.TrimEnd() }
    else { $before = $before.TrimEnd(); if ($before.EndsWith(',')) { $before = $before.Substring(0, $before.Length - 1) } }
    $new = $before + $after
    $check = $new | ConvertFrom-Json
    $data.$key.PSObject.Properties.Remove($name)
    if (($check | ConvertTo-Json -Depth 50 -Compress) -ne ($data | ConvertTo-Json -Depth 50 -Compress)) { throw 'its settings file has an unusual layout' }
    [IO.File]::WriteAllText($path, $new, $utf8)
    return $true
}
function Remove-Toml($path, $name) {
    $old = [IO.File]::ReadAllText($path)
    $new = [regex]::Replace($old, '(?m)^[ \t]*\[mcp_servers\.' + [regex]::Escape($name) + '\][^\n]*\n(?:(?![ \t]*\[).*(?:\n|\z))*', '')
    if ($new -eq $old) { return $false }
    [IO.File]::WriteAllText($path, $new, $utf8)
    return $true
}

$user = $env:USERPROFILE
$apps = @(
    @{ Name = 'Claude app'; Path = "$env:APPDATA\Claude\claude_desktop_config.json"; Key = 'mcpServers' },
    @{ Name = 'Codex'; Path = "$user\.codex\config.toml" },
    @{ Name = 'Antigravity'; Path = "$user\.gemini\config\mcp_config.json"; Key = 'mcpServers' },
    @{ Name = 'Grok'; Path = "$user\.grok\config.toml" },
    @{ Name = 'Cursor'; Path = "$user\.cursor\mcp.json"; Key = 'mcpServers' },
    @{ Name = 'Gemini'; Path = "$user\.gemini\settings.json"; Key = 'mcpServers' },
    @{ Name = 'Windsurf'; Path = "$user\.codeium\windsurf\mcp_config.json"; Key = 'mcpServers' },
    @{ Name = 'VS Code'; Path = "$env:APPDATA\Code\User\mcp.json"; Key = 'servers' }
)
foreach ($app in $apps) {
    if (-not (Test-Path $app.Path)) { continue }
    foreach ($name in $names) {
        try {
            $gone = if ($app.Key) { Remove-Json $app.Path $app.Key $name } else { Remove-Toml $app.Path $name }
            if ($gone) { Write-Host "Removed $name from $($app.Name)" }
        } catch { Write-Host "Could not remove $name from $($app.Name): $($_.Exception.Message)" -ForegroundColor Yellow }
    }
}
$claude = Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1
if ($claude) {
    $ErrorActionPreference = 'Continue'
    foreach ($name in $names) {
        & $claude.Source mcp remove --scope user $name 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) { Write-Host "Removed $name from Claude Code" }
    }
    $ErrorActionPreference = 'Stop'
}

Set-Location $user
$files = @('gen1-mcp.ps1', 'gen1-tools.json', 'chat-allowed.txt', 'chat-allowed-grok.txt', 'chat-allowed-antigravity.txt', 'chats')
if (-not $McpOnly) {
    $script = Join-Path $folder 'YouTube-Downloader.pyw'
    Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($script) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Milliseconds 700
    foreach ($place in 'Startup', 'Programs') {
        $home_ = [Environment]::GetFolderPath($place)
        if (-not $home_) { continue }
        $link = Join-Path $home_ 'Gen1 Media Helper.lnk'
        if ((Test-Path $link) -and (New-Object -ComObject WScript.Shell).CreateShortcut($link).Arguments.Contains($script)) { Remove-Item -Force $link }
    }
    $files += 'venv', '__pycache__', 'helper.lock', 'YouTube-Downloader.pyw', 'Import-YouTube.pyw', 'panel.py', 'panel.html', 'panel.json', 'mcp_server.py', 'uninstall.ps1'
}
foreach ($name in $files) {
    $item = Join-Path $folder $name
    if (Test-Path $item) { try { Remove-Item -Recurse -Force $item } catch { Write-Host "$name is in use. Close your AI apps and run this again." -ForegroundColor Yellow } }
}
if ((Test-Path $folder) -and -not (Get-ChildItem -Force $folder)) { Remove-Item -Force $folder }
Write-Host 'Done. Restart your AI apps once.'
