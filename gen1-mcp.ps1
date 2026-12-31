# Gen1 MCP bridge. Lets an AI app work with the Gen1 hub in Roblox, whichever executor runs it.
# The hub and this script leave each other small files in the executor's workspace folder. Nothing goes over the network.
param([string]$Mode = 'serve')
$ErrorActionPreference = 'Stop'
$Version = '1.3.2'
$Utf8 = New-Object Text.UTF8Encoding $false
$Self = $MyInvocation.MyCommand.Path
$Base = Split-Path -Parent $Self
$Done = '--gen1-done--'

function Get-Inside($folder) { try { return [IO.Directory]::GetDirectories($folder) } catch { return @() } }
function Get-Boxes([bool]$far) {
    # Every executor keeps its files in a folder called workspace. The hub makes XLQPGen1Gui\Mcp in it.
    $tail = '\workspace\XLQPGen1Gui\Mcp'
    $found = @{}
    $near = @($env:LOCALAPPDATA, $env:APPDATA | Where-Object { $_ } | ForEach-Object { Get-Inside $_ } | Where-Object { $_ -notlike '*\Application Data' })
    foreach ($folder in $near) { if ([IO.Directory]::Exists($folder + $tail)) { $found[($folder + $tail).ToLower()] = $folder + $tail } }
    if (-not $far) { return @($found.Values) }
    # Less usual places: one folder deeper, the personal folders, Program Files, and wherever a running program lives.
    $more = New-Object Collections.Generic.List[string]
    foreach ($folder in $near) { foreach ($deep in (Get-Inside $folder)) { $more.Add($deep) } }
    foreach ($root in @($env:USERPROFILE, [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments'), "$env:USERPROFILE\Downloads", "$env:SystemDrive\", $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData)) {
        if (-not $root) { continue }
        foreach ($folder in (Get-Inside $root)) {
            $more.Add($folder)
            if ($root -notlike '*:\') { foreach ($deep in (Get-Inside $folder)) { $more.Add($deep) } }
        }
    }
    foreach ($process in [Diagnostics.Process]::GetProcesses()) {
        try { $home_ = Split-Path -Parent $process.MainModule.FileName; $more.Add($home_); $more.Add((Split-Path -Parent $home_)) } catch { }
    }
    foreach ($folder in $more) { if ($folder -and [IO.Directory]::Exists($folder + $tail)) { $found[($folder + $tail).ToLower()] = $folder + $tail } }
    return @($found.Values)
}

function Read-Text($path) { try { return [IO.File]::ReadAllText($path, $Utf8) } catch { return $null } }
function Write-Whole($path, $text) {
    $part = $path + '.part'
    [IO.File]::WriteAllText($part, $text, $Utf8)
    if ([IO.File]::Exists($path)) { [IO.File]::Delete($path) }
    [IO.File]::Move($part, $path)
}
function Quote($text) { return (ConvertTo-Json -Compress ([string]$text)) }

# ---------------------------------------------------------------- Setup
function Add-ToJson($path, $key, $name, $entry) {
    if (-not [IO.File]::Exists($path)) {
        New-Item -ItemType Directory -Force (Split-Path -Parent $path) | Out-Null
        [IO.File]::WriteAllText($path, "{`r`n  `"$key`": {`r`n    `"$name`": $entry`r`n  }`r`n}`r`n", $Utf8)
        return 'added'
    }
    $old = [IO.File]::ReadAllText($path)
    if (-not $old.Trim()) { $old = '{}' }
    try { $data = $old | ConvertFrom-Json } catch { return 'its settings file could not be read' }
    $list = $data.$key
    if ($list -and $list.$name) { return 'ready' }
    # The entry goes in as text, so the rest of the file stays exactly as it was.
    $new = $null
    if ($list -ne $null) {
        $at = [regex]::Match($old, '"' + $key + '"\s*:\s*\{')
        $comma = if (@($list.PSObject.Properties).Count) { ',' } else { '' }
        if ($at.Success) { $new = $old.Insert($at.Index + $at.Length, "`r`n    `"$name`": $entry$comma") }
    } else {
        $comma = if (@($data.PSObject.Properties).Count) { ',' } else { '' }
        $new = $old.Insert($old.IndexOf('{') + 1, "`r`n  `"$key`": {`r`n    `"$name`": $entry`r`n  }$comma")
    }
    try { $check = $new | ConvertFrom-Json } catch { $check = $null }
    if (-not $check -or -not $check.$key.$name) { return 'its settings file has an unusual layout' }
    if (-not [IO.File]::Exists("$path.before-gen1")) { [IO.File]::Copy($path, "$path.before-gen1") }
    [IO.File]::WriteAllText($path, $new, $Utf8)
    return 'added'
}
function Add-ToToml($path, $name, $command, $arguments) {
    $old = [IO.File]::ReadAllText($path)
    if ($old -match ('(?m)^\s*\[mcp_servers\.' + [regex]::Escape($name) + '\]')) { return 'ready' }
    if (-not [IO.File]::Exists("$path.before-gen1")) { [IO.File]::Copy($path, "$path.before-gen1") }
    $list = ($arguments | ForEach-Object { "'$_'" }) -join ', '
    [IO.File]::WriteAllText($path, $old.TrimEnd() + "`r`n`r`n[mcp_servers.$name]`r`ncommand = '$command'`r`nargs = [$list]`r`n", $Utf8)
    return 'added'
}
function Install {
    $servers = @(@{ Name = 'gen1'; Command = 'powershell.exe'; Args = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Self) })
    $python = Join-Path $Base 'venv\Scripts\python.exe'
    $media = Join-Path $Base 'mcp_server.py'
    if ([IO.File]::Exists($python) -and [IO.File]::Exists($media)) { $servers += @{ Name = 'gen1-helper'; Command = $python; Args = @($media) } }
    $user = $env:USERPROFILE
    $apps = @(
        @{ Name = 'Claude Code'; Kind = 'claude' },
        @{ Name = 'Claude app'; Kind = 'json'; Need = "$env:APPDATA\Claude"; Path = "$env:APPDATA\Claude\claude_desktop_config.json" },
        @{ Name = 'Codex'; Kind = 'toml'; Need = "$user\.codex\config.toml"; Path = "$user\.codex\config.toml" },
        @{ Name = 'Antigravity'; Kind = 'json'; Need = "$user\.gemini\config"; Path = "$user\.gemini\config\mcp_config.json" },
        @{ Name = 'Grok'; Kind = 'toml'; Need = "$user\.grok\config.toml"; Path = "$user\.grok\config.toml" },
        @{ Name = 'Cursor'; Kind = 'json'; Need = "$user\.cursor"; Path = "$user\.cursor\mcp.json" },
        @{ Name = 'Gemini'; Kind = 'json'; Need = "$user\.gemini\settings.json"; Path = "$user\.gemini\settings.json" },
        @{ Name = 'Windsurf'; Kind = 'json'; Need = "$user\.codeium\windsurf"; Path = "$user\.codeium\windsurf\mcp_config.json" },
        @{ Name = 'VS Code'; Kind = 'json'; Key = 'servers'; Need = "$env:APPDATA\Code\User"; Path = "$env:APPDATA\Code\User\mcp.json" }
    )
    Write-Host ''
    Write-Host 'Gen1 MCP' -ForegroundColor Cyan
    $good = 0
    foreach ($app in $apps) {
        if ($app.Need -and -not (Test-Path $app.Need)) { continue }
        $claude = if ($app.Kind -eq 'claude') { Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1 }
        if ($app.Kind -eq 'claude' -and -not $claude) { continue }
        $state = 'ready'
        foreach ($server in $servers) {
            $result = 'ready'
            try {
                if ($app.Kind -eq 'claude') {
                    # Claude Code changes its own file while it runs, so it is asked to do this itself.
                    $ErrorActionPreference = 'Continue'
                    & $claude.Source mcp get $server.Name 2>&1 | Out-Null
                    if ($LASTEXITCODE -ne 0) {
                        $given = @('mcp', 'add', '--scope', 'user', $server.Name, '--', $server.Command) + $server.Args
                        $said = & $claude.Source @given 2>&1
                        $result = if ($LASTEXITCODE -eq 0) { 'added' } else { "$said" }
                    }
                    $ErrorActionPreference = 'Stop'
                } elseif ($app.Kind -eq 'toml') {
                    $result = Add-ToToml $app.Path $server.Name $server.Command $server.Args
                } else {
                    $kind = if ($app.Key -eq 'servers') { '"type": "stdio", ' } else { '' }
                    $list = ($server.Args | ForEach-Object { Quote $_ }) -join ', '
                    $key = if ($app.Key) { $app.Key } else { 'mcpServers' }
                    $result = Add-ToJson $app.Path $key $server.Name "{ $kind`"command`": $(Quote $server.Command), `"args`": [$list] }"
                }
            } catch { $result = $_.Exception.Message }
            if ($result -ne 'ready') { $state = $result }
        }
        $ErrorActionPreference = 'Stop'
        if ($state -eq 'added' -or $state -eq 'ready') { $good++ ; Write-Host ("  {0,-13} {1}" -f $app.Name, $(if ($state -eq 'added') { 'connected' } else { 'was already connected' })) -ForegroundColor Green }
        else { Write-Host ("  {0,-13} skipped: {1}" -f $app.Name, $state) -ForegroundColor Yellow }
    }
    if ($good) { Write-Host 'Done. Restart those apps once, then ask one of them: "what is in my Gen1 hub?"' }
    else { Write-Host "No AI app was found. For another app, add this MCP server: powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$Self`"" }
}

# ---------------------------------------------------------------- Bridge
$script:Boxes = @()
$script:Looked = [DateTime]::MinValue
function Update-Boxes([int]$seconds, [bool]$far) {
    if (([DateTime]::UtcNow - $script:Looked).TotalSeconds -ge $seconds) { $script:Boxes = @(Get-Boxes $far); $script:Looked = [DateTime]::UtcNow }
}
function Get-Hubs {
    $now = [DateTime]::UtcNow
    $list = foreach ($box in $script:Boxes) {
        foreach ($file in (Get-ChildItem (Join-Path $box 'hubs') -Filter '*.json' -ErrorAction SilentlyContinue)) {
            if (($now - $file.LastWriteTimeUtc).TotalSeconds -gt 20 -or $file.BaseName -notmatch '^[0-9a-f]{12}$') { continue }
            $raw = Read-Text $file.FullName
            try { $about = $raw | ConvertFrom-Json } catch { continue }
            [pscustomobject]@{ Id = $file.BaseName; Box = $box; Raw = $raw; Executor = [string]$about.executor; At = $file.LastWriteTimeUtc }
        }
    }
    return @($list | Sort-Object At -Descending)
}
function Wait-Hubs {
    $stop = [DateTime]::UtcNow.AddSeconds(8)
    $far = $false
    while ($true) {
        $hubs = @(Get-Hubs)
        if ($hubs.Count -or [DateTime]::UtcNow -gt $stop) { return $hubs }
        # A hub looks for AI apps every two seconds and answers then. After four seconds without one, look in more places.
        if (-not $far -and [DateTime]::UtcNow -gt $stop.AddSeconds(-4)) {
            $far = $true
            Update-Boxes 0 $true
            $stop = [DateTime]::UtcNow.AddSeconds(4)
            Write-Presence -Now
        }
        Write-Presence
        Start-Sleep -Milliseconds 300
    }
}

$script:Client = $null
$script:Stamp = $null
$script:Used = New-Object Collections.Generic.List[string]
$script:Calls = 0
$script:Beat = [DateTime]::MinValue
$script:Since = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$script:Count = 0
function Write-Presence([switch]$Now) {
    if (-not $script:Client) { return }
    if (-not $Now -and ([DateTime]::UtcNow - $script:Beat).TotalSeconds -lt 7) { return }
    $script:Beat = [DateTime]::UtcNow
    $used = ($script:Used | ForEach-Object { Quote $_ }) -join ','
    $row = "{`"v`":1,`"server`":`"gen1`",`"client`":$(Quote $script:Client.name),`"title`":$(Quote $script:Client.title),`"version`":$(Quote $script:Client.version),`"tools`":$($script:Count),`"used`":[$used],`"calls`":$($script:Calls),`"chat`":1,`"since`":$($script:Since),`"at`":$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())}"
    foreach ($box in $script:Boxes) {
        try {
            $folder = Join-Path (Split-Path -Parent $box) 'McpClients'
            [IO.Directory]::CreateDirectory($folder) | Out-Null
            Write-Whole (Join-Path $folder "$PID.json") $row
        } catch { }
    }
}
function Remove-Presence {
    foreach ($box in $script:Boxes) { try { [IO.File]::Delete((Join-Path (Split-Path -Parent $box) "McpClients\$PID.json")) } catch { } }
}
function Clear-Old {
    foreach ($box in $script:Boxes) {
        foreach ($folder in 'in', 'out', 'hubs') {
            Get-ChildItem (Join-Path $box $folder) -File -ErrorAction SilentlyContinue | Where-Object { ([DateTime]::UtcNow - $_.LastWriteTimeUtc).TotalMinutes -gt 5 } |
                ForEach-Object { try { $_.Delete() } catch { } }
        }
        Get-ChildItem (Join-Path (Split-Path -Parent $box) 'McpClients') -File -ErrorAction SilentlyContinue | Where-Object { ([DateTime]::UtcNow - $_.LastWriteTimeUtc).TotalMinutes -gt 5 } |
            ForEach-Object { try { $_.Delete() } catch { } }
    }
}

function Get-Tools {
    # The hub describes its own tools. The last description is kept for when no hub is running.
    $newest = $script:Boxes | ForEach-Object { Get-Item (Join-Path $_ 'tools.json') -ErrorAction SilentlyContinue } | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    $kept = Join-Path $Base 'gen1-tools.json'
    $text = if ($newest) { Read-Text $newest.FullName } else { Read-Text $kept }
    try { $data = $text | ConvertFrom-Json } catch { $data = $null }
    if (-not $data -or -not $data.tools) { return @{ List = '[]'; Help = 'Run the Gen1 hub in Roblox once, then reconnect.'; Count = 0; Skills = @() } }
    if ($newest) { try { [IO.File]::WriteAllText($kept, $text, $Utf8) } catch { } }
    return @{ List = (ConvertTo-Json -Compress -Depth 30 -InputObject @($data.tools)); Help = [string]$data.help; Count = @($data.tools).Count; Skills = @($data.skills | Where-Object { $_ }) }
}
function Say($text, $bad) { return "{`"content`":[{`"type`":`"text`",`"text`":$(Quote $text)}],`"isError`":$(if ($bad) { 'true' } else { 'false' })}" }

function Invoke-Tool($line, $message) {
    $tool = [string]$message.params.name
    $script:Calls++
    if (-not $script:Used.Contains($tool)) { $script:Used.Add($tool) }
    Write-Presence -Now
    $hubs = @(Wait-Hubs)
    if (-not $hubs.Count) { return Say 'The Gen1 hub is not running. Open Roblox, run the hub in any executor, then try again. If it is running, open AI settings > Connect in the hub and check that AIs may use it.' $true }
    if ($tool -eq 'list_hubs') { return Say ('[' + (($hubs | ForEach-Object { $_.Raw }) -join ',') + ']') $false }
    $wanted = [string]$message.params.arguments.hub
    $hub = if ($wanted) { $hubs | Where-Object { $_.Id -eq $wanted -or $_.Executor -eq $wanted } | Select-Object -First 1 } else { $hubs[0] }
    if (-not $hub) { return Say "No running hub is called '$wanted'. Use list_hubs." $true }
    $ticket = [guid]::NewGuid().ToString('N').Substring(0, 12)
    $answer = Join-Path $hub.Box "out\$ticket.json"
    Write-Whole (Join-Path $hub.Box "in\$($hub.Id).$PID.$ticket.json") $line
    $stop = [DateTime]::UtcNow.AddSeconds(150)
    while ([DateTime]::UtcNow -lt $stop) {
        if ([IO.File]::Exists($answer)) {
            $text = Read-Text $answer
            if ($text -and $text.TrimEnd().EndsWith($Done)) {
                try { [IO.File]::Delete($answer) } catch { }
                $text = $text.TrimEnd()
                return ($text.Substring(0, $text.Length - $Done.Length).Trim() -replace "[\r\n]", ' ')
            }
        }
        Write-Presence
        Start-Sleep -Milliseconds 60
    }
    return Say 'The hub did not answer in time. The game may have been closed.' $true
}

function Serve {
    $out = New-Object IO.StreamWriter([Console]::OpenStandardOutput(), $Utf8)
    $out.AutoFlush = $true
    $in = New-Object IO.StreamReader([Console]::OpenStandardInput(), $Utf8)
    Update-Boxes 0 $false
    Clear-Old
    try {
        while ($true) {
            $reading = $in.ReadLineAsync()
            while (-not $reading.Wait(1200)) {
                if (-not $script:Client) { continue }
                if (-not $script:Boxes.Count) { Update-Boxes 30 $false }
                Write-Presence
                try { Start-Chat } catch { }
                $stamp = ($script:Boxes | ForEach-Object { try { [IO.File]::GetLastWriteTimeUtc((Join-Path $_ 'tools.json')).Ticks } catch { } }) -join ','
                if ($script:Stamp -and $stamp -ne $script:Stamp) { $out.WriteLine('{"jsonrpc":"2.0","method":"notifications/tools/list_changed"}'); $script:Count = (Get-Tools).Count }
                $script:Stamp = $stamp
            }
            $line = $reading.Result
            if ($line -eq $null) { break }
            if (-not $line.Trim()) { continue }
            $id = 'null'
            try {
                $message = $line | ConvertFrom-Json
                if (-not $message.method -or $message.PSObject.Properties.Name -notcontains 'id') { continue }
                $id = ConvertTo-Json -Compress $message.id
                $body = switch ([string]$message.method) {
                    'initialize' {
                        $asked = [string]$message.params.protocolVersion
                        if (@('2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05') -notcontains $asked) { $asked = '2025-11-25' }
                        $script:Client = $message.params.clientInfo
                        if (-not $script:Client) { $script:Client = [pscustomobject]@{ name = 'AI app' } }
                        $tools = Get-Tools
                        $script:Count = $tools.Count
                        Write-Presence -Now
                        "`"result`":{`"protocolVersion`":`"$asked`",`"capabilities`":{`"tools`":{`"listChanged`":true},`"prompts`":{}},`"serverInfo`":{`"name`":`"gen1`",`"title`":`"Gen1 hub`",`"version`":`"$Version`"},`"instructions`":$(Quote $tools.Help)}"
                    }
                    'ping' { '"result":{}' }
                    'tools/list' { $tools = Get-Tools; $script:Count = $tools.Count; "`"result`":{`"tools`":$($tools.List)}" }
                    'tools/call' { '"result":' + (Invoke-Tool $line $message) }
                    'prompts/list' {
                        $rows = foreach ($skill in (Get-Tools).Skills) {
                            $given = if ($skill.argument) { "[{`"name`":$(Quote $skill.argument),`"required`":true}]" } else { '[]' }
                            "{`"name`":$(Quote $skill.name),`"title`":$(Quote $skill.title),`"description`":$(Quote $skill.description),`"arguments`":$given}"
                        }
                        "`"result`":{`"prompts`":[$(@($rows) -join ',')]}"
                    }
                    'prompts/get' {
                        $wanted = [string]$message.params.name
                        $skill = (Get-Tools).Skills | Where-Object { $_.name -eq $wanted } | Select-Object -First 1
                        if ($skill) {
                            $words = [string]$skill.text
                            if ($skill.argument) { $words = $words.Replace('{' + $skill.argument + '}', [string]$message.params.arguments.($skill.argument)) }
                            "`"result`":{`"description`":$(Quote $skill.description),`"messages`":[{`"role`":`"user`",`"content`":{`"type`":`"text`",`"text`":$(Quote $words)}}]}"
                        } else { '"error":{"code":-32602,"message":"Unknown skill"}' }
                    }
                    default { '"error":{"code":-32601,"message":"Method not found"}' }
                }
            } catch { $body = "`"error`":{`"code`":-32603,`"message`":$(Quote $_.Exception.Message)}" }
            $out.WriteLine("{`"jsonrpc`":`"2.0`",`"id`":$id,$body}")
        }
    } finally { Remove-Presence }
}

# ---------------------------------------------------------------- Chat
# The hub shows the chats of the AI apps on this PC and sends messages to them. Codex is asked through its own app server, Claude Code through its command line.
# This runs as a program of its own, started by the bridge when a hub asks for it, and ends a few minutes after the last question.
$Allowed = Join-Path $Base 'chat-allowed.txt'
$ChatHome = Join-Path $Base 'chats'
function Get-Field($map, $name) { if ($map -is [Collections.Generic.Dictionary[string, object]]) { if ($map.ContainsKey($name)) { return , $map[$name] } } elseif ($map -is [hashtable]) { return , $map[$name] }; return $null }
function Dig($map) { foreach ($name in $args) { $map = Get-Field $map $name; if ($null -eq $map) { return $null } }; return , $map }
function Get-List($map) { foreach ($name in $args) { $map = Get-Field $map $name }; foreach ($one in $map) { if ($null -ne $one) { $one } } }
function From-Json($text) { return , $script:Js.DeserializeObject($text) }
function To-Json($value) {
    if ($null -eq $value) { return 'null' }
    if ($value -is [bool]) { return $(if ($value) { 'true' } else { 'false' }) }
    if ($value -is [string]) { return $script:Js.Serialize([string]$value.ToString()) }
    if ($value -is [ValueType] -and $value -isnot [char]) { return ([IConvertible]$value).ToString([Globalization.CultureInfo]::InvariantCulture) }
    if ($value -is [Collections.IDictionary]) { return '{' + ((@($value.Keys) | ForEach-Object { (To-Json ([string]$_)) + ':' + (To-Json $value[$_]) }) -join ',') + '}' }
    if ($value -is [Collections.IEnumerable]) { return '[' + ((@($value) | ForEach-Object { To-Json $_ }) -join ',') + ']' }
    return $script:Js.Serialize([string]$value)
}
function Cut($text, [int]$most) { $text = [string]$text; if ($text.Length -le $most) { return $text }; if ([char]::IsHighSurrogate($text[$most - 1])) { $most-- }; return $text.Substring(0, $most) + [char]0x2026 }
function One-Line($text, [int]$most) { return Cut (([string]$text) -replace '\s+', ' ').Trim() $most }
function Now-Unix { return [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

# ---- Programs that talk in lines of JSON
function Open-Program($file, $arguments, $folder) {
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $file
    $start.Arguments = ($arguments | ForEach-Object { if ($_ -match '[\s"]') { '"' + (($_ -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1') + '"' } else { $_ } }) -join ' '
    $start.WorkingDirectory = $folder
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardInput = $start.RedirectStandardOutput = $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = $start.StandardErrorEncoding = $Utf8
    foreach ($name in 'CLAUDECODE', 'CLAUDE_CODE_ENTRYPOINT', 'CODEX_SANDBOX', 'CODEX_THREAD_ID') { if ($start.EnvironmentVariables.ContainsKey($name)) { $start.EnvironmentVariables.Remove($name) } }
    $process = [Diagnostics.Process]::Start($start)
    $pipe = @{ Process = $process; In = (New-Object IO.StreamWriter($process.StandardInput.BaseStream, $Utf8)); Next = $process.StandardOutput.ReadLineAsync(); Trouble = $process.StandardError.ReadToEndAsync(); Id = 0; Events = (New-Object Collections.Queue); Ended = $false }
    $pipe.In.AutoFlush = $true
    return $pipe
}
function Read-Lines($pipe) {
    # Everything that has arrived so far, without waiting.
    while (-not $pipe.Ended -and $pipe.Next.IsCompleted) {
        $line = $null
        try { $line = $pipe.Next.Result } catch { }
        if ($null -eq $line) { $pipe.Ended = $true; break }
        $pipe.Next = $pipe.Process.StandardOutput.ReadLineAsync()
        if ($line.StartsWith('{')) { try { $pipe.Events.Enqueue((From-Json $line)) } catch { } }
    }
}
function Close-Program($pipe) {
    if (-not $pipe) { return }
    try { $pipe.In.Close() } catch { }
    try { if (-not $pipe.Process.WaitForExit(2500)) { $pipe.Process.Kill() } } catch { }
}
function Ask-Program($pipe, $method, $params, [int]$seconds) {
    $pipe.Id++
    $mine = $pipe.Id
    $pipe.In.WriteLine((To-Json @{ id = $mine; method = $method; params = $params }))
    $stop = [DateTime]::UtcNow.AddSeconds($seconds)
    $kept = New-Object Collections.Queue
    while ([DateTime]::UtcNow -lt $stop) {
        Read-Lines $pipe
        while ($pipe.Events.Count) {
            $said = $pipe.Events.Dequeue()
            if ((Get-Field $said 'id') -eq $mine -and -not (Get-Field $said 'method')) {
                while ($pipe.Events.Count) { $kept.Enqueue($pipe.Events.Dequeue()) }
                $pipe.Events = $kept
                $wrong = Dig $said 'error' 'message'
                if ($wrong) { throw [string]$wrong }
                return , (Get-Field $said 'result')
            }
            $kept.Enqueue($said)
        }
        if ($pipe.Ended) { throw 'It closed by itself.' }
        Start-Sleep -Milliseconds 15
    }
    $pipe.Events = $kept
    throw 'It did not answer in time.'
}

# ---- Pictures: a small copy goes to the workspace folder, because Roblox can only show files from there.
function Save-Picture($source, $box) {
    try {
        $folder = Join-Path $box 'chat\pics'
        [IO.Directory]::CreateDirectory($folder) | Out-Null
        $seed = $source
        if ($source -notmatch '^data:') {
            $source = $source -replace '^file:///', ''
            if (-not [IO.Path]::IsPathRooted($source) -or $source.StartsWith('\\') -or -not [IO.File]::Exists($source)) { return }
            if ($source -notmatch '\.(png|jpe?g|webp|gif|bmp)$') { return }
            $seed = $source + [IO.File]::GetLastWriteTimeUtc($source).Ticks
        }
        $hash = -join ([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($seed))[0..9] | ForEach-Object { $_.ToString('x2') })
        foreach ($made in (Get-ChildItem $folder -Filter "$hash-*.jpg" -ErrorAction SilentlyContinue)) { $made.LastWriteTimeUtc = [DateTime]::UtcNow; return "XLQPGen1Gui/Mcp/chat/pics/$($made.Name)" }
        $bytes = if ($source -match '^data:') { [Convert]::FromBase64String($source.Substring($source.IndexOf(',') + 1)) } else { [IO.File]::ReadAllBytes($source) }
        Add-Type -AssemblyName System.Drawing
        $memory = New-Object IO.MemoryStream(, $bytes)
        try { $image = [Drawing.Image]::FromStream($memory) } catch {
            # WebP and others: Windows itself can read them.
            Add-Type -AssemblyName PresentationCore, WindowsBase
            $memory.Position = 0
            $frame = [Windows.Media.Imaging.BitmapFrame]::Create($memory, 'None', 'OnLoad')
            $coder = New-Object Windows.Media.Imaging.PngBitmapEncoder; $coder.Frames.Add($frame)
            $memory = New-Object IO.MemoryStream; $coder.Save($memory); $memory.Position = 0
            $image = [Drawing.Image]::FromStream($memory)
        }
        $scale = [Math]::Min(1.0, 960 / [Math]::Max($image.Width, $image.Height))
        $wide = [Math]::Max(1, [int]($image.Width * $scale)); $high = [Math]::Max(1, [int]($image.Height * $scale))
        $small = New-Object Drawing.Bitmap $wide, $high
        $paint = [Drawing.Graphics]::FromImage($small)
        $paint.Clear([Drawing.Color]::FromArgb(24, 24, 28))
        $paint.InterpolationMode = 'HighQualityBicubic'
        $paint.DrawImage($image, 0, 0, $wide, $high)
        $name = "$hash-${wide}x$high.jpg"
        $small.Save((Join-Path $folder $name), [Drawing.Imaging.ImageFormat]::Jpeg)
        $paint.Dispose(); $small.Dispose(); $image.Dispose(); $memory.Dispose()
        return "XLQPGen1Gui/Mcp/chat/pics/$name"
    } catch { return }
}

# ---- Pictures an AI makes
# Only what the app itself just made is shown: files in its own folders, nothing else on this PC.
$PictureHomes = @("$env:USERPROFILE\.gemini\antigravity-cli\brain", "$env:USERPROFILE\.grok", "$env:USERPROFILE\.codex\generated_images", $ChatHome)
$PictureLink = '!?\[[^\]\r\n]*\]\(\s*<?((?:file:/*)?[A-Za-z]:[\\/][^)\r\n<>]+?\.(?:png|jpe?g|webp|gif|bmp))>?\s*\)|`((?:file:/*)?[A-Za-z]:[\\/][^`\r\n]+?\.(?:png|jpe?g|webp|gif|bmp))`|(?<![\w(])((?:file:/*)?[A-Za-z]:[\\/][^\s`<>"|()]+?\.(?:png|jpe?g|webp|gif|bmp))(?![\w])'
function Get-MadePath($link) {
    try {
        $path = [string]$link
        if ($path -match '^file:') { $path = [Uri]::UnescapeDataString(($path -replace '^file:/*', '')) }
        $path = [IO.Path]::GetFullPath($path.Replace('/', '\'))
        foreach ($one in $PictureHomes) { if ($path.StartsWith($one + '\', [StringComparison]::OrdinalIgnoreCase) -and [IO.File]::Exists($path)) { return $path } }
    } catch { }
}
# Takes the links to made pictures out of an answer. Roblox cannot open them, and the pictures are shown instead.
function Split-Pictures($text) {
    $paths = New-Object Collections.Generic.List[string]
    $lines = foreach ($line in ([string]$text).Split("`n")) {
        $left = [regex]::Replace($line, $PictureLink, [Text.RegularExpressions.MatchEvaluator] {
            param($match)
            $path = Get-MadePath ($match.Groups[1].Value + $match.Groups[2].Value + $match.Groups[3].Value)
            if (-not $path) { return $match.Value }
            if (-not $paths.Contains($path)) { $paths.Add($path) }
            return ''
        })
        if ($left -ne $line) { if ($left -match '^\W*(?:(?:it|the|your|this)\W+)?(?:(?:image|picture|file|path|result|photo)s?\W*)?(?:(?:is|was|has been)\W+)?(?:(?:saved|stored|written|located|generated|created|available)\W*)?(?:it\W+)?(?:to|at|as|in|under|here)?\W*$') { continue }; $left = ($left -replace '\s*(?:saved |stored )?(?:to|at|as|in|here|:)\s*([.:]?)\s*$', '$1').TrimEnd() }
        $left
    }
    return @{ Text = (($lines -join "`n") -replace '\n{3,}', "`n`n").Trim(); Paths = $paths.ToArray() }
}
function Add-Made($turn, $source) {
    # Gives the picture's place in the hub's folder. The same one is only added once.
    $made = Save-Picture ([string]$source) $turn.Box
    if (-not $made) { return }
    if (-not (@($turn.Made) -contains $made)) { $turn.Made = @($turn.Made) + $made }
    if ([string]$source -notmatch '^data:' -and -not (@($turn.Paths) -contains [string]$source)) { $turn.Paths = @($turn.Paths) + [string]$source }
    $turn.Dirty = $true
    return $made
}
# A picture is being made: the hub shows that until it is there.
function Start-Draw($turn, $id) {
    foreach ($draw in $turn.Draws) { if ($draw.Id -eq $id) { return } }
    $turn.Draws = @($turn.Draws) + @{ Id = $id; Began = [DateTime]::UtcNow; Pic = ''; Bad = $false }
    $turn.Dirty = $true
}
function Stop-Draw($turn, $id, $source) {
    $open = @($turn.Draws | Where-Object { -not $_.Pic -and -not $_.Bad -and (-not $id -or $_.Id -eq $id) }) | Select-Object -First 1
    $made = if ($source) { Add-Made $turn $source }
    if ($open) { if ($made) { $open.Pic = $made } elseif (-not $source) { $open.Bad = $true } }
    $turn.Dirty = $true
}
# Antigravity does not say when its picture is done. The file in the chat's own folder does.
function Watch-Pictures($turn, $folder) {
    if (-not @($turn.Draws | Where-Object { -not $_.Pic -and -not $_.Bad }).Count) { return }
    if ($turn.LookAt -and ([DateTime]::UtcNow - $turn.LookAt).TotalMilliseconds -lt 300) { return }
    $turn.LookAt = [DateTime]::UtcNow
    foreach ($file in (Get-ChildItem $folder -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -match '^\.(png|jpe?g|webp|gif|bmp)$' -and $_.LastWriteTimeUtc -ge $turn.Draws[0].Began.AddSeconds(-2) } | Sort-Object LastWriteTimeUtc)) {
        if ($turn.Paths -contains $file.FullName) { continue }
        # A file that is still being written cannot be opened alone.
        try { $test = [IO.File]::Open($file.FullName, 'Open', 'Read', 'None'); $long = $test.Length; $test.Dispose() } catch { continue }
        if ($long -gt 500) { Stop-Draw $turn $null $file.FullName }
    }
}
function Finish-Pictures($turn) {
    $split = Split-Pictures $turn.Answer
    foreach ($path in $split.Paths) { if (-not (@($turn.Paths) -contains $path)) { Stop-Draw $turn $null $path } }
    # "Generating the image..." has nothing to say any more once it is there.
    $turn.Answer = if (@($turn.Made).Count) { ($split.Text -replace '(?m)^(?:Generating|Creating|Making|Drawing)\b[^\n]{0,160}(?:\.\.\.|\u2026|ready\.?|now\.?)\s*(?:\n|\z)', '').Trim() } else { $split.Text }
    foreach ($draw in $turn.Draws) { if (-not $draw.Pic) { $draw.Bad = $true } }
}

# ---- Codex
function Find-Codex {
    $found = New-Object Collections.Generic.List[object]
    foreach ($path in (Get-ChildItem "$env:LOCALAPPDATA\OpenAI\Codex\bin" -Recurse -Filter codex.exe -ErrorAction SilentlyContinue)) { $found.Add($path.FullName) }
    foreach ($process in (Get-Process codex -ErrorAction SilentlyContinue)) { try { $found.Add($process.Path) } catch { } }
    try { foreach ($package in (Get-AppxPackage OpenAI.Codex -ErrorAction SilentlyContinue)) { $found.Add((Join-Path $package.InstallLocation 'app\resources\codex.exe')) } } catch { }
    foreach ($command in (Get-Command codex.exe -All -ErrorAction SilentlyContinue)) { $found.Add($command.Source) }
    $npm = "$env:APPDATA\npm\node_modules\@openai\codex"
    foreach ($path in (Get-ChildItem $npm -Recurse -Filter codex.exe -ErrorAction SilentlyContinue)) { $found.Add($path.FullName) }
    # The newest one knows every model and chat of the others.
    $best = $null; $top = [version]'0.0'
    foreach ($path in ($found | Where-Object { $_ -and [IO.File]::Exists($_) } | Select-Object -Unique)) {
        try { $said = [string](& $path --version 2>$null); if ($said -match '(\d+\.\d+\.\d+)' -and [version]$Matches[1] -gt $top) { $top = [version]$Matches[1]; $best = $path } } catch { }
    }
    return $best
}
function Open-Codex([bool]$writer) {
    $given = @('app-server', '-c', 'features.hooks=false')
    # Only the hub's own tools start with it. That is faster, and nothing else on the PC can be reached from the game.
    $names = @()
    try { $names = [regex]::Matches([IO.File]::ReadAllText("$env:USERPROFILE\.codex\config.toml"), '(?m)^\s*\[mcp_servers\.("?)([\w-]+)\1\]') | ForEach-Object { $_.Groups[2].Value } | Select-Object -Unique } catch { }
    foreach ($name in $names) { if ($name -ne 'gen1' -or -not $writer) { $given += '-c'; $given += "mcp_servers.$name.enabled=false" } }
    if ($writer -and $names -contains 'gen1') { $given += '-c'; $given += 'mcp_servers.gen1.default_tools_approval_mode="approve"' }
    $pipe = Open-Program $script:Codex $given $ChatHome
    try {
        $null = Ask-Program $pipe 'initialize' @{ clientInfo = @{ name = 'gen1_hub'; title = 'Gen1 hub'; version = $Version }; capabilities = @{ experimentalApi = $true } } 25
        $pipe.In.WriteLine('{"method":"initialized"}')
    } catch { Close-Program $pipe; throw }
    return $pipe
}
function Ask-Codex($method, $params) {
    # One quiet reader stays open. It never holds a chat, so the app can always write.
    if (-not $script:Reader -or $script:Reader.Ended) { $script:Reader = Open-Codex $false }
    try { return , (Ask-Program $script:Reader $method $params 25) } catch { if ($script:Reader.Ended) { $script:Reader = $null }; throw }
}
$script:Room = [long]::MaxValue
function New-Step($words, $code, $lang, $result) {
    # What was run goes along, so the hub can show it. A long chat has a limit, the newest steps are what is looked at.
    $step = @{ t = [string]$words }
    if ($script:Room -le 0) { return $step }
    if ($code) { $step.c = Cut ([string]$code).Trim() 9000; $step.l = $lang; $script:Room -= $step.c.Length }
    if ($result) { $step.o = Cut ([string]$result).Trim() 2500; $script:Room -= $step.o.Length }
    return $step
}
function Name-Step($item) {
    switch ([string](Get-Field $item 'type')) {
        'commandExecution' {
            $words = [string](Get-Field $item 'command')
            if ($words -match '(?s)-Command\s+(.+)$') { $words = $Matches[1] }
            $words = $words -replace '^[''"]|[''"]$', ''
            return New-Step ('Ran ' + (One-Line $words 90)) $words 'shell' (Get-Field $item 'aggregatedOutput')
        }
        'fileChange' {
            $all = @(Get-List $item 'changes')
            $text = ($all | ForEach-Object { "$(Get-Field $_ 'path')`n$(Get-Field $_ 'diff')" }) -join "`n`n"
            return New-Step "Changed $($all.Count) $(if ($all.Count -eq 1) { 'file' } else { 'files' })" $text 'changes'
        }
        'mcpToolCall' {
            $tool = [string](Get-Field $item 'tool'); $given = Get-Field $item 'arguments'
            $said = (@(Get-List $item 'result' 'content') | ForEach-Object { Get-Field $_ 'text' }) -join "`n"
            if (-not $said) { $said = Dig $item 'error' 'message' }
            $script = Get-Field $given 'code'
            if ($script -is [string] -and $script) { return New-Step $(if ($tool -eq 'run_script') { 'Ran a script' } else { 'Used ' + ($tool -replace '_', ' ') }) $script 'luau' $said }
            $more = Get-Field $given 'do'
            return New-Step ('Used ' + ($tool -replace '_', ' ') + $(if ($more) { ": $more" }) + $(if ((Get-Field $item 'server') -ne 'gen1') { ' of ' + (Get-Field $item 'server') })) "$tool($(To-Json $given))" 'call' $said
        }
        'webSearch' { return New-Step 'Searched the web' (Get-Field $item 'query') 'search' }
        'imageView' { return New-Step 'Looked at a picture' (Get-Field $item 'path') 'file' }
        'imageGeneration' { return New-Step 'Made a picture' }
        'contextCompaction' { return New-Step 'Compacted the chat' }
        'dynamicToolCall' { return New-Step ('Used ' + (Get-Field $item 'tool')) (To-Json (Get-Field $item 'arguments')) 'call' }
        default { return }
    }
}
function Get-ItemPictures($item, $box) {
    $list = @()
    if ((Get-Field $item 'type') -eq 'userMessage') {
        foreach ($part in @(Get-List $item 'content')) {
            $from = if ((Get-Field $part 'type') -eq 'localImage') { Get-Field $part 'path' } elseif ((Get-Field $part 'type') -eq 'image') { Get-Field $part 'url' }
            if ($from) { $made = Save-Picture ([string]$from) $box; if ($made) { $list += $made } }
        }
    } elseif ((Get-Field $item 'type') -eq 'imageGeneration') {
        $from = Get-Field $item 'savedPath'
        if (-not $from -and (Get-Field $item 'result')) { $from = 'data:image/png;base64,' + (Get-Field $item 'result') }
        if ($from) { $made = Save-Picture ([string]$from) $box; if ($made) { $list += $made } }
    }
    return , $list
}
function Test-Running($turn, [long]$changed) {
    # Seen from outside, a turn the app is still working on is called interrupted, but it has no end yet.
    $status = [string](Get-Field $turn 'status')
    return $status -eq 'inProgress' -or ($status -eq 'interrupted' -and $null -eq (Get-Field $turn 'completedAt') -and ((Now-Unix) - $changed) -lt 600)
}
function Convert-Turn($turn, $box) {
    $rows = @(); $steps = @(); $answer = $null; $made = @()
    $items = @(Get-List $turn 'items')
    $id = [string](Get-Field $turn 'id')
    foreach ($item in $items) {
        $kind = [string](Get-Field $item 'type')
        if ($kind -eq 'userMessage') {
            $words = (@(Get-List $item 'content') | Where-Object { (Get-Field $_ 'type') -eq 'text' } | ForEach-Object { Get-Field $_ 'text' }) -join "`n"
            $rows += @{ i = "$id/$(Get-Field $item 'id')"; r = 'you'; t = (Cut $words.Trim() 6000); p = (Get-ItemPictures $item $box) }
        } elseif ($kind -eq 'agentMessage') {
            if ($answer) { $steps += One-Line $answer 160 }
            $answer = [string](Get-Field $item 'text')
        } else {
            $step = Name-Step $item
            if ($step) { $steps += $step }
            if ($kind -eq 'imageGeneration') { $made += (Get-ItemPictures $item $box) }
        }
    }
    if ($steps.Count) { $rows += @{ i = "$id/work"; r = 'work'; s = @($steps | Select-Object -Last 60); ms = [long](Get-Field $turn 'durationMs') } }
    if ($answer -or $made.Count) { $rows += @{ i = "$id/answer"; r = 'ai'; t = (Cut ([string]$answer).Trim() 14000); p = $made } }
    $status = [string](Get-Field $turn 'status')
    if ($status -eq 'failed') { $rows += @{ i = "$id/failed"; r = 'ai'; t = 'This turn failed. ' + (Cut (Dig $turn 'error' 'message') 300); p = @() } }
    return @{ Rows = $rows }
}
function List-Codex($find, $cursor) {
    # Its own search reads every chat and takes half a minute, so names and first messages are searched here.
    $rows = New-Object Collections.Generic.List[object]
    for ($round = 0; $round -lt 1; $round++) {
        $ask = @{ limit = $(if ($find) { 100 } else { 25 }); sortKey = 'updated_at'; sortDirection = 'desc' }
        if ($cursor) { $ask.cursor = [string]$cursor }
        $page = Ask-Codex 'thread/list' $ask
        foreach ($thread in @(Get-List $page 'data')) {
            if (Get-Field $thread 'parentThreadId') { continue }
            $name = Get-Field $thread 'name'
            $first = One-Line (Get-Field $thread 'preview') 140
            if ($find -and "$name $first".IndexOf($find, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
            $rows.Add(@{ id = [string](Get-Field $thread 'id'); app = 'codex'; title = (One-Line $(if ($name) { $name } elseif ($first) { $first } else { 'New chat' }) 80); about = $first; at = [long](Get-Field $thread 'updatedAt') })
        }
        $cursor = Get-Field $page 'nextCursor'
        if (-not $cursor -or $rows.Count -ge 25) { break }
    }
    return @{ rows = $rows.ToArray(); more = $cursor }
}
function Read-CodexContext($path) {
    # Codex notes after every step how much of the model's memory the chat takes, and how much of the plan is used.
    if (-not $path -or -not [IO.File]::Exists($path)) { return @{} }
    $found = @{}
    foreach ($size in 250000, 3000000) {
        $text = Read-Part $path (-$size) $size
        $all = [regex]::Matches($text, '"last_token_usage":\{[^}]*?"total_tokens":(\d+)\}[^{}]*?"model_context_window":(\d+)')
        if ($all.Count) {
            $last = $all[$all.Count - 1]
            $found.ctx = @{ used = [long]$last.Groups[1].Value; limit = [long]$last.Groups[2].Value }
            $plan = [regex]::Match($text.Substring($last.Index), '"primary":\{"used_percent":([\d.]+),"window_minutes":(\d+),"resets_at":(\d+)')
            if ($plan.Success) { $found.plan = @{ used = [double]::Parse($plan.Groups[1].Value, [Globalization.CultureInfo]::InvariantCulture); resets = [long]$plan.Groups[3].Value } }
            break
        }
        if ((Get-Item $path).Length -le $size) { break }
    }
    return $found
}
function Read-Codex($chat, [int]$most, $known, $box) {
    $script:Room = 700000
    $thread = Get-Field (Ask-Codex 'thread/read' @{ threadId = $chat }) 'thread'
    $page = Ask-Codex 'thread/turns/list' @{ threadId = $chat; limit = $most; sortDirection = 'desc'; itemsView = 'full' }
    $turns = @(Get-List $page 'data')
    $last = $null; if ($turns.Count) { $last = $turns[0] }
    $mark = "$(Get-Field $thread 'updatedAt').$(Get-Field $last 'id').$(Get-Field $last 'status').$(Get-Field $last 'completedAt').$(@(Get-List $last 'items').Count).$most"
    if ($known -and $known -eq $mark) { return @{ same = $true } }
    [array]::Reverse($turns)
    $rows = @(); $busy = $false
    foreach ($turn in $turns) { $rows += (Convert-Turn $turn $box).Rows; $busy = Test-Running $turn ([long](Get-Field $thread 'updatedAt')) }
    $name = Get-Field $thread 'name'
    $facts = Read-CodexContext ([string](Get-Field $thread 'path'))
    return @{ ctx = $facts.ctx; plan = $facts.plan; title = (One-Line $(if ($name) { $name } else { Get-Field $thread 'preview' }) 80); model = [string](Get-Field $thread 'model'); rows = $rows; busy = $busy; more = [bool](Get-Field $page 'nextCursor'); mark = $mark }
}
function Models-Codex {
    if ($script:CodexModels -and ([DateTime]::UtcNow - $script:CodexModelsAt).TotalMinutes -lt 10) { return $script:CodexModels }
    $page = Ask-Codex 'model/list' @{ limit = 60 }
    $rows = @(foreach ($model in @(Get-List $page 'data')) {
        if ((Get-Field $model 'hidden') -eq $true) { continue }
        @{ id = [string](Get-Field $model 'model'); name = (([string](Get-Field $model 'displayName')) -replace '-', ' ' -replace '^GPT ', 'GPT-'); about = (One-Line (Get-Field $model 'description') 90); default = [string](Get-Field $model 'defaultReasoningEffort'); first = ((Get-Field $model 'isDefault') -eq $true)
            levels = @(foreach ($level in @(Get-List $model 'supportedReasoningEfforts')) { @{ id = [string](Get-Field $level 'reasoningEffort'); about = (One-Line (Get-Field $level 'description') 70) } }) }
    })
    $script:CodexModels = @{ models = $rows }; $script:CodexModelsAt = [DateTime]::UtcNow
    return $script:CodexModels
}
# Every version by its own name, newest first. "needs" is the first Claude Code that may use it, as Anthropic lists it.
$ClaudeAll = 'low', 'medium', 'high', 'xhigh', 'max'
$ClaudeOlder = 'low', 'medium', 'high', 'max'
$ClaudeKnown = @(
    @{ id = 'claude-opus-5-6'; needs = '2.1.354'; about = 'Newest, for long and hard work'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-opus-5-5'; needs = '2.1.280'; about = 'Complex work and coding'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-opus-5'; needs = '2.1.219'; about = 'Complex work and coding'; default = 'high'; levels = $ClaudeAll },
    @{ id = 'claude-opus-4-8'; needs = '2.1.154'; about = 'Older'; default = 'high'; levels = $ClaudeAll },
    @{ id = 'claude-opus-4-7'; needs = '2.1.111'; about = 'Older'; default = 'xhigh'; levels = $ClaudeAll },
    @{ id = 'claude-opus-4-6'; about = 'Older'; default = 'high'; levels = $ClaudeOlder },
    @{ id = 'claude-sonnet-5-6'; needs = '2.1.354'; about = 'Newest, fast and smart'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-sonnet-5-5'; needs = '2.1.284'; about = 'Fast and smart'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-sonnet-5'; needs = '2.1.197'; about = 'Fast and smart'; default = 'high'; levels = $ClaudeAll },
    @{ id = 'claude-sonnet-4-6'; about = 'Older'; default = 'high'; levels = $ClaudeOlder },
    @{ id = 'claude-haiku-5-5'; needs = '2.1.293'; about = 'Newest, the quickest'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-haiku-4-5'; about = 'Quick answers'; levels = @() },
    @{ id = 'claude-fable-5-2'; needs = '2.1.321'; about = 'Most capable, may need credits'; default = 'medium'; levels = $ClaudeAll },
    @{ id = 'claude-fable-5-1'; needs = '2.1.257'; about = 'May need credits'; default = 'high'; levels = $ClaudeAll },
    @{ id = 'claude-fable-5'; about = 'May need credits'; default = 'high'; levels = $ClaudeAll })
function Name-ClaudeModel($id) {
    $words = $id -replace '^claude-', '' -replace '-\d{8}$', '' -replace '-(\d+)-(\d+)$', ' $1.$2' -replace '-', ' '
    return 'Claude ' + $words.Substring(0, 1).ToUpper() + $words.Substring(1)
}
function Ask-ClaudeModels {
    # A Claude Code newer than this list may know newer models. It says so without a message being sent.
    $pipe = $null; $rows = @()
    try {
        $pipe = Open-Program $script:Claude @('-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--strict-mcp-config') $ChatHome
        $pipe.In.WriteLine((To-Json @{ type = 'control_request'; request_id = 'models'; request = @{ subtype = 'initialize' } }))
        $stop = [DateTime]::UtcNow.AddSeconds(12); $said = $null
        while (-not $said -and [DateTime]::UtcNow -lt $stop -and -not $pipe.Ended) {
            Read-Lines $pipe
            while ($pipe.Events.Count) { $line = $pipe.Events.Dequeue(); if ((Get-Field $line 'type') -eq 'control_response') { $said = $line } }
            if (-not $said) { Start-Sleep -Milliseconds 40 }
        }
        foreach ($model in @(Get-List $said 'response' 'response' 'models')) {
            $id = ([string](Get-Field $model 'resolvedModel')) -replace '\[.*\]$', '' -replace '-\d{8}$', ''
            if ($id -notmatch '^claude-[a-z]+-\d' -or ($rows | Where-Object { $_.id -eq $id })) { continue }
            $rows += @{ id = $id; about = 'New'; levels = @(Get-List $model 'supportedEffortLevels') }
        }
    } catch { } finally { if ($pipe) { try { $pipe.Process.Kill() } catch { } } }
    return $rows
}
function Models-Claude {
    $mark = "$script:Claude|$((Get-Item $script:Claude).LastWriteTimeUtc.Ticks)"
    if ($script:ClaudeModels -and $script:ClaudeModelsFor -eq $mark) { return $script:ClaudeModels }
    $have = $null
    try { if ([string](& $script:Claude --version 2>$null) -match '(\d+\.\d+\.\d+)') { $have = [version]$Matches[1] } } catch { }
    $known = $ClaudeKnown
    if ($have -and $have -gt [version]'2.1.354') { $known = @(Ask-ClaudeModels | Where-Object { $id = $_.id; -not ($ClaudeKnown | Where-Object { $_.id -eq $id }) }) + $known }
    $chosen = $false
    $rows = @(foreach ($model in $known) {
        $late = $have -and $model.needs -and $have -lt [version]$model.needs
        $row = @{ id = $model.id; name = (Name-ClaudeModel $model.id); about = $(if ($late) { 'Update Claude Code' } else { $model.about }); levels = @($model.levels | ForEach-Object { @{ id = [string]$_ } }) }
        if ($model.default) { $row.default = $model.default }
        if ($late) { $row.needs = $model.needs; $row.have = "$have" }
        elseif (-not $chosen -and $model.id -like 'claude-opus-*') { $row.first = $true; $chosen = $true }
        $row
    })
    $script:ClaudeModels = @{ models = $rows }; $script:ClaudeModelsFor = $mark
    return $script:ClaudeModels
}
function Codex-Input($text, $pics) {
    $list = @(@{ type = 'text'; text = $text; text_elements = @() })
    foreach ($path in $pics) { $list += @{ type = 'localImage'; path = $path } }
    return , $list
}
$Manner = 'This message comes from the chat inside the Gen1 hub, a script hub the user runs in Roblox. The chat is small, so keep answers short. The gen1 MCP tools work that hub and the game. When they want a script opened in VSC, VS Code or the editor, use open_in_vsc: do not write a file yourself.'
function Start-CodexTurn($turn) {
    $pipe = Open-Codex (-not $turn.Compact)
    $turn.Pipe = $pipe
    $safe = @{ approvalPolicy = 'never'; sandbox = 'read-only' }
    if ($turn.Chat) {
        try { $null = Ask-Program $pipe 'thread/resume' ($safe + @{ threadId = $turn.Chat; excludeTurns = $true }) 40 }
        catch {
            if ("$_" -notmatch 'active writer') { throw }
            # The app has this chat open and is the only one that may write to it. The message waits in the app's own line, and the app answers it.
            Close-Program $pipe
            $turn.Pipe = $null
            if ($turn.Compact) { throw 'The Codex app has this chat open. Compact it there, or close the chat in the app first.' }
            $turn.Mine = [guid]::NewGuid().ToString()
            $page = Ask-Codex 'thread/turns/list' @{ threadId = $turn.Chat; limit = 1; sortDirection = 'desc'; itemsView = 'notLoaded' }
            $turn.Before = [string](Dig (@(Get-List $page 'data')[0]) 'id')
            $null = Ask-Codex 'thread/queue/add' @{ threadId = $turn.Chat; clientUserMessageId = $turn.Mine; input = (Codex-Input $turn.Text $turn.Pics) }
            $turn.Queued = $true
            return
        }
    } else {
        $new = $safe + @{ cwd = $ChatHome; developerInstructions = $Manner }
        if ($turn.Want) { $new.model = $turn.Want }
        $made = Ask-Program $pipe 'thread/start' $new 40
        $turn.Chat = [string](Dig $made 'thread' 'id')
        $turn.Title = One-Line $turn.Text 60
        $turn.Model = [string](Get-Field $made 'model')
    }
    if ($turn.Compact) { $null = Ask-Program $pipe 'thread/compact/start' @{ threadId = $turn.Chat } 40; return }
    $how = @{ threadId = $turn.Chat; input = (Codex-Input $turn.Text $turn.Pics); approvalPolicy = 'never'; sandboxPolicy = @{ type = 'readOnly' } }
    if ($turn.Want) { $how.model = $turn.Want; $turn.Model = $turn.Want }
    if ($turn.Effort) { $how.effort = $turn.Effort }
    $began = Ask-Program $pipe 'turn/start' $how 40
    $turn.Turn = [string](Dig $began 'turn' 'id')
}
function Step-CodexTurn($turn) {
    $script:Room = 700000
    if ($turn.Queued) {
        if (([DateTime]::UtcNow - $turn.Looked).TotalMilliseconds -lt 900) { return }
        $turn.Looked = [DateTime]::UtcNow
        $page = Ask-Codex 'thread/turns/list' @{ threadId = $turn.Chat; limit = 3; sortDirection = 'desc'; itemsView = 'full' }
        $mine = $null
        foreach ($one in @(Get-List $page 'data')) {
            if ([string](Get-Field $one 'id') -eq $turn.Before) { break }
            foreach ($item in @(Get-List $one 'items')) { if ((Get-Field $item 'type') -eq 'userMessage' -and (Get-Field $item 'clientId') -eq $turn.Mine) { $mine = $one } }
        }
        if (-not $mine) { $turn.Note = 'Waiting for the Codex app'; return }
        $turn.Note = ''
        $turn.Turn = [string](Get-Field $mine 'id')
        $seen = Convert-Turn $mine $turn.Box
        foreach ($row in $seen.Rows) { if ($row.r -eq 'work') { $turn.Steps = @($row.s) } elseif ($row.r -eq 'ai') { $turn.Answer = $row.t; $turn.Made = @($row.p) } }
        $turn.Dirty = $true
        # Only an end time says that the app is done with it.
        if ($null -ne (Get-Field $mine 'completedAt') -or @('completed', 'failed') -contains [string](Get-Field $mine 'status')) { $turn.State = if ((Get-Field $mine 'status') -eq 'interrupted') { 'stopped' } else { 'done' } }
        return
    }
    Read-Lines $turn.Pipe
    while ($turn.Pipe.Events.Count) {
        $said = $turn.Pipe.Events.Dequeue()
        $what = [string](Get-Field $said 'method')
        $item = Dig $said 'params' 'item'
        if ($null -ne (Get-Field $said 'id') -and $what) {
            # A question only the app can show. Nothing is allowed on the user's behalf.
            $turn.Pipe.In.WriteLine((To-Json @{ id = (Get-Field $said 'id'); error = @{ code = -32000; message = 'Not available in this chat' } }))
        } elseif ($what -eq 'item/agentMessage/delta') {
            $id = [string](Dig $said 'params' 'itemId')
            if ($turn.Part -ne $id) { if ($turn.Answer) { $turn.Steps += One-Line $turn.Answer 160 }; $turn.Part = $id; $turn.Answer = '' }
            $turn.Answer += [string](Dig $said 'params' 'delta')
            $turn.Dirty = $true
        } elseif ($what -eq 'item/started') {
            if ((Get-Field $item 'type') -eq 'imageGeneration') { Start-Draw $turn ([string](Get-Field $item 'id')) }
            $step = Name-Step $item
            if ($step) { if ($turn.Answer) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = ''; $turn.Part = '' }; $turn.Places[[string](Get-Field $item 'id')] = $turn.Steps.Count; $turn.Steps += $step; $turn.Dirty = $true }
        } elseif ($what -eq 'item/completed') {
            $kind = [string](Get-Field $item 'type')
            # Now the result is known as well.
            $place = $turn.Places[[string](Get-Field $item 'id')]
            if ($null -ne $place) { $turn.Steps[$place] = Name-Step $item }
            if ($kind -eq 'agentMessage') {
                $id = [string](Get-Field $item 'id')
                if ($turn.Part -ne $id -and $turn.Answer) { $turn.Steps += One-Line $turn.Answer 160 }
                $turn.Part = $id
                $turn.Answer = [string](Get-Field $item 'text')
            } elseif ($kind -eq 'imageGeneration') {
                $id = [string](Get-Field $item 'id'); Start-Draw $turn $id
                $pics = @((Get-ItemPictures $item $turn.Box) | Where-Object { $_ }); $turn.Made = @($turn.Made) + $pics
                foreach ($draw in $turn.Draws) { if ($draw.Id -eq $id) { if ($pics.Count) { $draw.Pic = $pics[0] } else { $draw.Bad = $true } } }
            }
            $turn.Dirty = $true
        } elseif ($what -eq 'thread/tokenUsage/updated') {
            $now = Dig $said 'params' 'tokenUsage' 'last' 'totalTokens'; $room = Dig $said 'params' 'tokenUsage' 'modelContextWindow'
            if ($now) { $turn.Ctx = @{ used = [long]$now; limit = $(if ($room) { [long]$room }) }; $turn.Dirty = $true }
        } elseif ($what -eq 'account/rateLimits/updated') {
            $main = Dig $said 'params' 'rateLimits' 'primary'
            if ($main) { $turn.Plan = @{ used = [double](Get-Field $main 'usedPercent'); resets = [long](Get-Field $main 'resetsAt') } }
        } elseif ($what -eq 'error' -and -not (Dig $said 'params' 'willRetry')) {
            $turn.Wrong = [string](Dig $said 'params' 'error' 'message')
        } elseif ($what -eq 'turn/completed') {
            $status = [string](Dig $said 'params' 'turn' 'status')
            if (-not $turn.Wrong) { $turn.Wrong = [string](Dig $said 'params' 'turn' 'error' 'message') }
            $turn.State = switch ($status) { 'completed' { 'done' } 'interrupted' { 'stopped' } default { 'failed' } }
        }
    }
    if ($turn.Pipe.Ended -and $turn.State -eq 'working') { $turn.State = 'failed'; $turn.Wrong = 'Codex closed by itself.' }
}
function Stop-CodexTurn($turn) {
    if ($turn.Queued) { $turn.State = 'stopped'; $turn.Note = 'Stop it in the Codex app'; return }
    try { $null = Ask-Program $turn.Pipe 'turn/interrupt' @{ threadId = $turn.Chat; turnId = $turn.Turn } 5 } catch { $turn.State = 'stopped' }
}

# ---- Claude Code
function Find-Claude {
    foreach ($command in (Get-Command claude -All -ErrorAction SilentlyContinue)) { if ($command.Source -like '*.exe') { return $command.Source } }
    foreach ($path in "$env:USERPROFILE\.local\bin\claude.exe", "$env:APPDATA\npm\node_modules\@anthropic-ai\claude-code\bin\claude.exe") { if ([IO.File]::Exists($path)) { return $path } }
}
function Get-ClaudeFiles { return @(Get-ChildItem "$env:USERPROFILE\.claude\projects\*\*.jsonl" -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 400 -and $_.BaseName -match '^[0-9a-f-]{36}$' } | Sort-Object LastWriteTimeUtc -Descending) }
function Read-Part($path, [long]$from, [int]$most) {
    $file = New-Object IO.FileStream($path, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        if ($from -lt 0) { $from = [Math]::Max(0, $file.Length + $from) }
        $null = $file.Seek($from, 'Begin')
        $size = [int][Math]::Min($most, $file.Length - $from)
        $bytes = New-Object byte[] $size
        $at = 0
        while ($at -lt $size) { $got = $file.Read($bytes, $at, $size - $at); if ($got -le 0) { break }; $at += $got }
        return $Utf8.GetString($bytes, 0, $at)
    } finally { $file.Dispose() }
}
$script:Titles = @{}
function Name-Claude($file) {
    $key = $file.FullName + $file.Length
    if ($script:Titles.ContainsKey($key)) { return $script:Titles[$key] }
    $title = $null
    # The newest name is near the end, the first message near the start.
    $found = [regex]::Matches((Read-Part $file.FullName -300000 300000), '"(?:customTitle|aiTitle|summary)":("(?:[^"\\]|\\.)*")')
    if ($found.Count) { try { $title = [string]$script:Js.DeserializeObject($found[$found.Count - 1].Groups[1].Value) } catch { } }
    $first = ''
    foreach ($line in (Read-Part $file.FullName 0 400000).Split("`n")) {
        if ($line -notmatch '"type":"user"' -or $line -match '"isMeta":true|"tool_result"') { continue }
        try { $words = Words-Claude (From-Json $line); if ($words) { $first = One-Line $words 140; break } } catch { }
    }
    $script:Titles[$key] = @{ Title = (One-Line $(if ($title) { $title } elseif ($first) { $first } else { 'Chat' }) 80); First = $first }
    return $script:Titles[$key]
}
function Words-Claude($entry) {
    $content = Dig $entry 'message' 'content'
    $text = if ($content -is [string]) { $content } else { (@(Get-List $entry 'message' 'content') | Where-Object { (Get-Field $_ 'type') -eq 'text' } | ForEach-Object { Get-Field $_ 'text' }) -join "`n`n" }
    # Notes the program adds for itself are not part of the talk.
    $text = [regex]::Replace([string]$text, '(?s)<(system-reminder|command-[a-z]+|local-command-[a-z]+|task-notification|ide_[a-z_]+)>.*?</\1>', '')
    return $text.Trim()
}
function List-Claude($find, $cursor) {
    $skip = [int]$cursor; $rows = @(); $at = $skip; $files = Get-ClaudeFiles
    for (; $at -lt $files.Count -and $rows.Count -lt 20; $at++) {
        $about = Name-Claude $files[$at]
        if ($find -and ($about.Title + ' ' + $about.First).IndexOf($find, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
        $rows += @{ id = $files[$at].BaseName; app = 'claude'; title = $about.Title; about = $about.First; at = ([DateTimeOffset]$files[$at].LastWriteTimeUtc).ToUnixTimeSeconds() }
    }
    return @{ rows = $rows; more = $(if ($at -lt $files.Count) { "$at" }) }
}
function File-Claude($chat) {
    if ($chat -notmatch '^[0-9a-f-]{36}$') { throw 'That chat does not exist.' }
    $file = Get-ChildItem "$env:USERPROFILE\.claude\projects\*\$chat.jsonl" -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if (-not $file) { throw 'That chat does not exist any more.' }
    return $file
}
function Step-Claude($part) {
    $tool = ([string](Get-Field $part 'name')) -replace '^mcp__([^_].*?)__', ''
    $about = Get-Field $part 'input'
    $more = foreach ($key in 'description', 'file_path', 'pattern', 'query', 'command', 'do') { $value = Get-Field $about $key; if ($value -is [string] -and $value) { if ($key -eq 'file_path') { Split-Path -Leaf $value } else { One-Line $value 80 }; break } }
    $verb = switch ($tool) { 'Bash' { 'Ran' } 'PowerShell' { 'Ran' } 'Read' { 'Read' } 'Edit' { 'Edited' } 'Write' { 'Wrote' } 'Grep' { 'Searched for' } 'Glob' { 'Looked for' } 'WebSearch' { 'Searched the web for' } 'run_script' { 'Ran a script' } default { 'Used ' + ($tool -replace '_', ' ') } }
    $words = if ($more -and $verb -like 'Used *') { "${verb}: $more" } elseif ($more) { "$verb $more" } else { $verb }
    $command = Get-Field $about 'command'; $code = Get-Field $about 'code'
    if ($command -is [string] -and $command) { return New-Step $words $command 'shell' }
    if ($code -is [string] -and $code) { return New-Step $words $code 'luau' }
    if ($tool -eq 'Edit') { return New-Step $words ("$(Get-Field $about 'file_path')`n" + (((Get-Field $about 'old_string') -split "`n" | ForEach-Object { "- $_" }) -join "`n") + "`n" + (((Get-Field $about 'new_string') -split "`n" | ForEach-Object { "+ $_" }) -join "`n")) 'changes' }
    if ($tool -eq 'Write') { return New-Step $words "$(Get-Field $about 'file_path')`n$(Get-Field $about 'content')" 'file' }
    return New-Step $words "$tool($(To-Json $about))" 'call'
}
function Measure-Claude($usage, $model) {
    # What the last answer was given to read, plus the answer itself.
    if (-not $usage) { return }
    $used = [long]0
    foreach ($key in 'input_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens', 'output_tokens') { $used += [long](Get-Field $usage $key) }
    if ($used -le 0) { return }
    # The chat files do not say how much fits. Newer models and very long chats have the large size.
    return @{ used = $used; limit = $(if ($used -gt 200000 -or "$model" -match '\[1m\]|(opus|fable|sonnet)-5|haiku-5-5') { 1000000 } else { 200000 }) }
}
function Read-Claude($chat, [int]$most, $known, $box) {
    $script:Room = 700000
    $file = File-Claude $chat
    $mark = "$($file.Length).$most"
    if ($known -and $known -eq $mark) { return @{ same = $true } }
    $rows = @(); $talks = 0; $model = ''; $size = 0
    # Long chats have files of hundreds of megabytes. Only the end is read, a little more until enough is found.
    foreach ($size in 700000, 3000000, 12000000) {
        $rows = @(); $talks = 0; $steps = @(); $answer = $null; $answerId = ''; $usage = $null
        $text = Read-Part $file.FullName (-$size) $size
        $lines = $text.Split("`n")
        for ($n = $(if ($size -lt $file.Length) { 1 } else { 0 }); $n -lt $lines.Length; $n++) {
            $line = $lines[$n]
            $head = $line.Substring(0, [Math]::Min(700, $line.Length))
            $isUser = $line.Contains('"type":"user"'); $isAi = $line.Contains('"type":"assistant"')
            if (-not ($isUser -or $isAi) -or $head.Contains('"isSidechain":true') -or $line.Contains('"isMeta":true')) { continue }
            if ($isUser -and $line.Contains('"type":"tool_result"')) { continue }
            if ($isAi -and $line.Contains('"type":"thinking"') -and -not $line.Contains('"type":"text"')) { continue }
            try { $entry = From-Json $line } catch { continue }
            $kind = Get-Field $entry 'type'; $id = [string](Get-Field $entry 'uuid')
            if ($kind -eq 'user') {
                $words = Words-Claude $entry; $pics = @()
                foreach ($part in @(Get-List $entry 'message' 'content')) { if ((Get-Field $part 'type') -eq 'image' -and (Dig $part 'source' 'data')) { $made = Save-Picture ("data:$(Dig $part 'source' 'media_type');base64," + (Dig $part 'source' 'data')) $box; if ($made) { $pics += $made } } }
                if (-not $words -and -not $pics.Count) { continue }
                if ($steps.Count) { $rows += @{ i = "$answerId/work"; r = 'work'; s = @($steps | Select-Object -Last 60); ms = 0 } }
                if ($answer) { $rows += @{ i = $answerId; r = 'ai'; t = (Cut $answer 14000); p = @() } }
                $steps = @(); $answer = $null; $answerId = $id
                $rows += @{ i = $id; r = 'you'; t = (Cut $words 6000); p = $pics }
                $talks++
            } elseif ($kind -eq 'assistant') {
                $name = Dig $entry 'message' 'model'; if ($name -and $name -ne '<synthetic>') { $model = [string]$name; $spent = Dig $entry 'message' 'usage'; if ($spent) { $usage = $spent } }
                foreach ($part in @(Get-List $entry 'message' 'content')) {
                    if ((Get-Field $part 'type') -eq 'text') { if ($answer) { $steps += One-Line $answer 160 }; $answer = ([string](Get-Field $part 'text')).Trim(); $answerId = $id }
                    elseif ((Get-Field $part 'type') -eq 'tool_use') { if ($answer) { $steps += One-Line $answer 160; $answer = $null }; $steps += Step-Claude $part }
                }
            }
        }
        $open = -not $answer
        if ($steps.Count) { $rows += @{ i = "$answerId/work"; r = 'work'; s = @($steps | Select-Object -Last 60); ms = 0 } }
        if ($answer) { $rows += @{ i = $answerId; r = 'ai'; t = (Cut $answer 14000); p = @() } }
        if ($talks -ge $most -or $size -ge $file.Length) { break }
    }
    # Keep the newest talks.
    $left = $most
    for ($n = $rows.Count - 1; $n -gt 0; $n--) { if ($rows[$n].r -eq 'you') { $left--; if ($left -le 0) { break } } }
    $cut = $n -gt 0
    if ($cut) { $rows = @($rows[$n..($rows.Count - 1)]) }
    return @{ ctx = (Measure-Claude $usage $model); title = (Name-Claude $file).Title; model = $model; rows = $rows; busy = ($open -and ([DateTime]::UtcNow - $file.LastWriteTimeUtc).TotalSeconds -lt 90); more = ($cut -or $size -lt $file.Length); mark = $mark }
}
function Start-ClaudeTurn($turn) {
    $folder = $ChatHome
    $given = @('-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--include-partial-messages', '--permission-mode', 'default', '--allowedTools', 'mcp__gen1', '--append-system-prompt', $Manner)
    if ($turn.Chat) {
        $file = File-Claude $turn.Chat
        if (([DateTime]::UtcNow - $file.LastWriteTimeUtc).TotalSeconds -lt 20) { throw 'Claude is working in this chat right now. Try again when it is done.' }
        $where = [regex]::Matches((Read-Part $file.FullName -200000 200000), '"cwd":("(?:[^"\\]|\\.)*")')
        if ($where.Count) { $place = [string]$script:Js.DeserializeObject($where[$where.Count - 1].Groups[1].Value); if ([IO.Directory]::Exists($place)) { $folder = $place } }
        $given += '--resume'; $given += $turn.Chat
    } else { $turn.Title = One-Line $turn.Text 60 }
    if ($turn.Want) { $given += '--model'; $given += $turn.Want }
    if ($turn.Effort) { $given += '--effort'; $given += $turn.Effort }
    $parts = @()
    foreach ($path in $turn.Pics) { $type = if ($path -match '\.png$') { 'image/png' } else { 'image/jpeg' }; $parts += @{ type = 'image'; source = @{ type = 'base64'; media_type = $type; data = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path)) } } }
    $parts += @{ type = 'text'; text = $turn.Text }
    $turn.Pipe = Open-Program $script:Claude $given $folder
    $turn.Pipe.In.WriteLine((To-Json @{ type = 'user'; message = @{ role = 'user'; content = $parts } }))
    $turn.Pipe.In.Close()
}
function Step-ClaudeTurn($turn) {
    $script:Room = 700000
    Read-Lines $turn.Pipe
    while ($turn.Pipe.Events.Count) {
        $said = $turn.Pipe.Events.Dequeue()
        switch ([string](Get-Field $said 'type')) {
            'system' { if (Get-Field $said 'session_id') { $turn.Chat = [string](Get-Field $said 'session_id') }; if (Get-Field $said 'model') { $turn.Model = [string](Get-Field $said 'model') } }
            'stream_event' {
                if (Get-Field $said 'parent_tool_use_id') { break }
                $event_ = Get-Field $said 'event'
                if ((Get-Field $event_ 'type') -eq 'content_block_start' -and (Dig $event_ 'content_block' 'type') -eq 'text' -and $turn.Answer) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }
                if ((Dig $event_ 'delta' 'type') -eq 'text_delta') { $turn.Answer += [string](Dig $event_ 'delta' 'text'); $turn.Dirty = $true }
            }
            'assistant' {
                if (Get-Field $said 'parent_tool_use_id') { break }
                $now = Measure-Claude (Dig $said 'message' 'usage') $turn.Model; if ($now) { $turn.Ctx = $now }
                foreach ($part in @(Get-List $said 'message' 'content')) { if ((Get-Field $part 'type') -eq 'tool_use') { if ($turn.Answer) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }; $turn.Steps += Step-Claude $part; $turn.Dirty = $true } }
            }
            'result' {
                $words = [string](Get-Field $said 'result')
                $models = Get-Field $said 'modelUsage'
                if ($turn.Ctx -and $models) { foreach ($key in $models.Keys) { $room = Get-Field $models[$key] 'contextWindow'; if ($room) { $turn.Ctx.limit = [long]$room } } }
                if ((Get-Field $said 'is_error') -eq $true) { $turn.Wrong = $words; $turn.State = 'failed' } else { if ($words) { $turn.Answer = $words }; $turn.State = 'done' }
            }
        }
    }
    if ($turn.Pipe.Ended -and $turn.State -eq 'working') { $turn.State = 'failed'; if (-not $turn.Wrong) { try { $turn.Wrong = One-Line $turn.Pipe.Trouble.Result 300 } catch { }; if (-not $turn.Wrong) { $turn.Wrong = 'Claude closed by itself.' } } }
}
function Stop-ClaudeTurn($turn) { try { $turn.Pipe.Process.Kill() } catch { }; $turn.State = 'stopped' }

# What is missing before an app can chat from the hub. The hub then offers the setup.
function Stop-Need($what, $words) { $script:Need = $what; throw $words }

# ---- Chats that start in the hub
# Grok and Antigravity keep their chats in databases of their own. What was said from the hub is written down here as well, one small file each.
function Get-OwnFile($app, $chat) { if ($chat -notmatch '^[0-9a-f-]{36}$') { throw 'That chat does not exist.' }; return Join-Path $ChatHome "$app-$chat.jsonl" }
function List-Own($app, $find, $cursor) {
    $rows = @()
    foreach ($file in (Get-ChildItem (Join-Path $ChatHome "$app-*.jsonl") -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending)) {
        try { $first = From-Json (Read-Part $file.FullName 0 20000).Split("`n")[0] } catch { continue }
        $title = One-Line (Get-Field $first 't') 80
        if ($find -and $title.IndexOf($find, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
        $rows += @{ id = $file.BaseName.Substring($app.Length + 1); app = $app; title = $title; about = ''; at = ([DateTimeOffset]$file.LastWriteTimeUtc).ToUnixTimeSeconds() }
    }
    $skip = [int]$cursor
    return @{ rows = @($rows | Select-Object -Skip $skip -First 20); more = $(if ($rows.Count -gt $skip + 20) { "$($skip + 20)" }) }
}
function Read-Own($app, $chat, [int]$most, $known, $box) {
    $path = Get-OwnFile $app $chat
    if (-not [IO.File]::Exists($path)) { throw 'That chat does not exist any more.' }
    $file = Get-Item $path; $mark = "$($file.Length).$most"
    if ($known -and $known -eq $mark) { return @{ same = $true } }
    $script:Room = 700000
    $rows = New-Object Collections.Generic.List[object]; $n = 0; $title = ''; $model = ''
    foreach ($line in (Read-Text $path).Split("`n")) {
        if (-not $line.Trim()) { continue }
        try { $entry = From-Json $line } catch { continue }
        $n++
        $role = [string](Get-Field $entry 'r'); if (-not $title) { $title = One-Line (Get-Field $entry 't') 80 }
        if (Get-Field $entry 'm') { $model = [string](Get-Field $entry 'm') }
        $rows.Add(@{ i = "$n"; r = $role; t = (Cut (Get-Field $entry 't') 14000); p = @(Get-List $entry 'p') })
    }
    $left = $most; $from = 0
    for ($from = $rows.Count - 1; $from -gt 0; $from--) { if ($rows[$from].r -eq 'you') { $left--; if ($left -le 0) { break } } }
    $from = [Math]::Max(0, $from)
    $rows = @($rows | Select-Object -Skip $from)
    foreach ($row in $rows) {
        if ($row.r -ne 'ai') { $row.p = @(); continue }
        $split = Split-Pictures $row.t
        $all = @(@(@($row.p) | ForEach-Object { Get-MadePath $_ }) + $split.Paths | Where-Object { $_ } | Select-Object -Unique)
        $row.t = $split.Text; $row.p = @($all | ForEach-Object { Save-Picture $_ $box } | Where-Object { $_ })
    }
    return @{ title = $title; model = $model; rows = $rows; busy = $false; more = ($from -gt 0); mark = $mark }
}
function Save-Own($turn) {
    if ($turn.State -ne 'done' -or -not $turn.Chat) { return }
    try { [IO.File]::AppendAllText((Get-OwnFile $turn.App $turn.Chat), (To-Json @{ r = 'you'; t = $turn.Text }) + "`n" + (To-Json @{ r = 'ai'; t = $turn.Answer; m = $turn.Model; p = @($turn.Paths) }) + "`n", $Utf8) } catch { }
}
function List-Grok($find, $cursor) { return List-Own 'grok' $find $cursor }
function Read-Grok($chat, [int]$most, $known, $box) { return Read-Own 'grok' $chat $most $known $box }
function List-Antigravity($find, $cursor) { return List-Own 'antigravity' $find $cursor }
function Read-Antigravity($chat, [int]$most, $known, $box) { return Read-Own 'antigravity' $chat $most $known $box }

# ---- Grok, which is also Cursor's agent
# Its command line keeps every chat in a folder of its own and can answer one message without its window.
function Find-Grok {
    foreach ($command in (Get-Command grok.exe -All -ErrorAction SilentlyContinue)) { return $command.Source }
    $path = "$env:USERPROFILE\.grok\bin\grok.exe"; if ([IO.File]::Exists($path)) { return $path }
}
function Test-GrokLogin {
    # Only before a message goes out. A "no" counts until somebody signs in, which changes that file's date.
    $file = "$env:USERPROFILE\.grok\auth.json"
    $date = if ([IO.File]::Exists($file)) { [IO.File]::GetLastWriteTimeUtc($file) } else { [DateTime]::MinValue }
    if ($null -ne $script:GrokSigned -and $date -eq $script:GrokDate -and (-not $script:GrokSigned -or ([DateTime]::UtcNow - $script:GrokAt).TotalMinutes -lt 10)) { return $script:GrokSigned }
    $said = Ask-Tool $script:Grok @('models') 20
    $script:GrokSigned = $said.Text -match 'You are logged in' -or $said.Text -notmatch 'not (authenticated|logged in)|sign in'; $script:GrokDate = $date; $script:GrokAt = [DateTime]::UtcNow
    return $script:GrokSigned
}
function Ask-Tool($file, $arguments, [int]$seconds) {
    $pipe = Open-Program $file $arguments $ChatHome
    $all = $pipe.Next
    $rest = New-Object Text.StringBuilder
    try { $pipe.In.Close() } catch { }
    $stop = [DateTime]::UtcNow.AddSeconds($seconds)
    while ([DateTime]::UtcNow -lt $stop) {
        if (-not $all.Wait(200)) { continue }
        if ($null -eq $all.Result) { break }
        $null = $rest.AppendLine($all.Result)
        $all = $pipe.Process.StandardOutput.ReadLineAsync()
    }
    try { if (-not $pipe.Process.WaitForExit(2000)) { $pipe.Process.Kill() } } catch { }
    $code = try { $pipe.Process.ExitCode } catch { -1 }
    return @{ Text = $rest.ToString(); Code = $code }
}
function Models-Grok {
    # Read from the list Grok saved, without starting Grok: it tidies its old chats when it starts, and looking at a list is no reason for that.
    $file = "$env:USERPROFILE\.grok\agent-host\models_cache.json"
    if (-not [IO.File]::Exists($file) -or ($script:GrokSigned -eq $false -and -not (Test-GrokDate))) { Stop-Need 'signin' 'Grok has to be updated and signed in once.' }
    if (([DateTime]::UtcNow - [IO.File]::GetLastWriteTimeUtc($file)).TotalDays -gt 21) { Stop-Need 'signin' 'Grok was not used here for a while. It has to be updated and signed in once.' }
    $order = @('none', 'minimal', 'low', 'medium', 'high', 'xhigh', 'max')
    $rows = @()
    $all = Get-Field (From-Json (Read-Text $file)) 'models'
    foreach ($key in ($all.Keys | Sort-Object)) {
        $info = $all[$key]; $id = [string](Get-Field $info 'name')
        if (-not $id -or (Get-Field $info 'supportsAgent') -ne $true) { continue }
        $have = @(); $usual = ''
        foreach ($part in @(Get-List $info 'parameterDefinitions')) {
            $name = [string](Get-Field $part 'id')
            if ($name -notin 'reasoning_effort', 'effort', 'reasoning') { continue }
            $have = @(foreach ($value in @(Get-List $part 'parameterType' 'enumParameter' 'values')) { ([string](Get-Field $value 'value')) -replace '^extra-high$', 'xhigh' })
            foreach ($kind in @(Get-List $info 'variants')) { if (-not $usual -and (Get-Field $kind 'isDefaultNonMaxConfig') -eq $true) { foreach ($set in @(Get-List $kind 'parameterValues')) { if ((Get-Field $set 'id') -eq $name) { $usual = ([string](Get-Field $set 'value')) -replace '^extra-high$', 'xhigh' } } } }
        }
        if (-not $usual -and $have.Count) { $usual = $(if ($have -contains 'medium') { 'medium' } else { $have[0] }) }
        # Grok's own first, then the ones Cursor shows by default, then the rest.
        $rank = if ($id -match '^grok') { 0 } elseif ((Get-Field $info 'defaultOn') -eq $true) { 1 } else { 2 }
        $rows += @{ id = $id; name = [string](Get-Field $info 'clientDisplayName'); about = $(if ($id -eq 'default') { 'Picks one for you' } else { '' }); default = $usual; first = $false; rank = $rank; at = $rows.Count
            levels = @($order | Where-Object { $have -contains $_ } | ForEach-Object { @{ id = $_ } }) }
    }
    if (-not $rows.Count) { throw 'Grok gave no list of models.' }
    $rows = @($rows | Sort-Object { $_.rank }, { $_.at }); $rows[0].first = $true
    return @{ models = $rows }
}
function Test-GrokDate {
    # Somebody signed in since the last "no".
    $file = "$env:USERPROFILE\.grok\auth.json"
    if ($script:GrokSigned -eq $false -and [IO.File]::Exists($file) -and [IO.File]::GetLastWriteTimeUtc($file) -ne $script:GrokDate) { $script:GrokSigned = $null; return $true }
    return $false
}
# Grok answers in its live mode: it asks before it uses a tool, and only the hub's tools and making pictures get a yes.
$GrokOff = 'run_terminal_cmd,search_replace,write,spawn_subagent,ask_user_question,exit_plan_mode,send_feedback,image_to_video,reference_to_video'
function Send-Grok($turn, $data) { $data.jsonrpc = '2.0'; try { $turn.Pipe.In.WriteLine((To-Json $data)) } catch { } }
function Start-GrokTurn($turn) {
    if ($turn.Compact) { throw 'Grok compacts its chats by itself.' }
    if (-not (Test-GrokLogin)) { Stop-Need 'signin' 'Grok is on this PC, but nobody is signed in to it.' }
    $given = @('--no-auto-update', '--disallowed-tools', $GrokOff, '--deny', 'Bash', '--allow', 'MCPTool(gen1__*)', 'agent')
    if ($turn.Want) { $given += '--model'; $given += $turn.Want; $turn.Model = $turn.Want }
    if ($turn.Effort) { $given += '--reasoning-effort'; $given += $turn.Effort }
    $given += 'stdio'
    if ($turn.Chat) { $null = Get-OwnFile 'grok' $turn.Chat } else { $turn.Title = One-Line $turn.Text 60 }
    $turn.Parts = @(foreach ($path in $turn.Pics) { @{ type = 'image'; mimeType = $(if ($path -match '\.png$') { 'image/png' } else { 'image/jpeg' }); data = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path)) } }) + @{ type = 'text'; text = $turn.Text }
    $turn.Pipe = Open-Program $script:Grok $given $ChatHome
    Send-Grok $turn @{ id = 1; method = 'initialize'; params = @{ protocolVersion = 1; clientCapabilities = @{ fs = @{ readTextFile = $false; writeTextFile = $false }; terminal = $false } } }
}
function Step-GrokTurn($turn) {
    $script:Room = 700000
    Read-Lines $turn.Pipe
    while ($turn.Pipe.Events.Count -and $turn.State -eq 'working') {
        $said = $turn.Pipe.Events.Dequeue()
        $what = [string](Get-Field $said 'method'); $id = Get-Field $said 'id'
        $wrong = Dig $said 'error' 'message'
        if (-not $what -and $wrong) {
            # A setting that an older chat does not take is no reason to stop.
            if ($id -in 4, 5) { continue }
            $turn.Wrong = [string]$wrong; $turn.State = 'failed'
        } elseif (-not $what -and $id -eq 1) {
            if ($turn.Chat) { Send-Grok $turn @{ id = 2; method = 'session/load'; params = @{ sessionId = $turn.Chat; cwd = $ChatHome; mcpServers = @() } } }
            else { Send-Grok $turn @{ id = 2; method = 'session/new'; params = @{ cwd = $ChatHome; mcpServers = @(); _meta = @{ rules = "$Manner Only the gen1 tools and making pictures are allowed here." } } } }
        } elseif (-not $what -and $id -eq 2) {
            $old = [bool]$turn.Chat
            if (Dig $said 'result' 'sessionId') { $turn.Chat = [string](Dig $said 'result' 'sessionId') }
            if (-not $turn.Want -and -not $turn.Model) { $turn.Model = [string](Dig $said 'result' 'models' 'currentModelId') }
            if ($old -and $turn.Want) { Send-Grok $turn @{ id = 4; method = 'session/set_config_option'; params = @{ sessionId = $turn.Chat; configId = 'model'; value = $turn.Want } } }
            if ($old -and $turn.Effort) { Send-Grok $turn @{ id = 5; method = 'session/set_config_option'; params = @{ sessionId = $turn.Chat; configId = 'reasoning_effort'; value = $turn.Effort } } }
            $turn.Asked = $true
            Send-Grok $turn @{ id = 3; method = 'session/prompt'; params = @{ sessionId = $turn.Chat; prompt = @($turn.Parts) } }
            $turn.Dirty = $true
        } elseif (-not $what -and $id -eq 3) {
            $used = Dig $said 'result' '_meta' 'totalTokens'; if ($used) { $turn.Ctx = @{ used = [long]$used; limit = 256000 } }
            if ([string](Dig $said 'result' 'stopReason') -eq 'cancelled' -and $turn.Refused -and $turn.Again -lt 3) {
                # A "no" ends its whole answer. It is told what it cannot have here, and goes on.
                $turn.Again++; if ($turn.Answer.Trim()) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }; $turn.Dirty = $true
                Send-Grok $turn @{ id = 3; method = 'session/prompt'; params = @{ sessionId = $turn.Chat; prompt = @(@{ type = 'text'; text = "(From the hub, not from the person: this is not available here: $($turn.Refused). Only the gen1 tools, reading and making pictures are. Do not look for a way around it, answer the person's last message without it.)" }) } }
                $turn.Refused = ''
                continue
            }
            if ([string](Dig $said 'result' 'stopReason') -eq 'cancelled' -and $turn.Refused) { $turn.Answer = ($turn.Answer.Trim() + "`n`nI stopped there. From the hub Grok may only use the hub's own tools and make pictures, not: $($turn.Refused).").Trim() }
            $turn.State = 'done'
        } elseif ($what -eq 'session/request_permission') {
            $call = [string](Dig $said 'params' 'toolCall' 'toolCallId'); $tool = [string]$turn.Places[$call]
            $yes = $tool -in 'image_gen', 'image_edit'
            if (-not $yes) { $turn.Refused = One-Line ([string](Dig $said 'params' 'toolCall' 'title')) 80 }
            $pick = @(Get-List $said 'params' 'options') | Where-Object { (Get-Field $_ 'kind') -eq $(if ($yes) { 'allow_once' } else { 'reject_once' }) } | Select-Object -First 1
            Send-Grok $turn @{ id = $id; result = @{ outcome = $(if ($pick) { @{ outcome = 'selected'; optionId = [string](Get-Field $pick 'optionId') } } else { @{ outcome = 'cancelled' } }) } }
        } elseif ($what -eq 'session/update' -and $turn.Asked) {
            $new = Dig $said 'params' 'update'
            switch ([string](Get-Field $new 'sessionUpdate')) {
                'agent_message_chunk' { $turn.Answer += [string](Dig $new 'content' 'text'); $turn.Dirty = $true }
                'tool_call' {
                    $call = [string](Get-Field $new 'toolCallId')
                    $tool = [string](Dig $new '_meta' 'x.ai/tool' 'name'); if (-not $tool) { $tool = [string](Get-Field $new 'title') }
                    $turn.Places[$call] = $tool; $given = Get-Field $new 'rawInput'
                    if ($tool -eq 'search_tool' -or "$(Get-Field $given 'target_file')" -match 'SKILL\.md$') { break }
                    if ($turn.Answer.Trim()) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }
                    if ($tool -in 'image_gen', 'image_edit') { $turn.Steps += New-Step 'Made a picture' ([string](Get-Field $given 'prompt')) 'call'; Start-Draw $turn $call; break }
                    if ($tool -eq 'use_tool') { $tool = ([string](Get-Field $given 'tool_name')) -replace '^.*?__', ''; $given = Get-Field $given 'tool_input' }
                    $code = Get-Field $given 'code'
                    $words = if ($tool -eq 'run_script') { 'Ran a script' } else { 'Used ' + ($tool -replace '_', ' ') }
                    $turn.Steps += $(if ($code -is [string] -and $code) { New-Step $words $code $(if ($tool -eq 'run_script') { 'luau' } else { 'call' }) } else { New-Step $words "$tool($(To-Json $given))" 'call' })
                    $turn.Dirty = $true
                }
                'tool_call_update' {
                    $call = [string](Get-Field $new 'toolCallId'); $state = [string](Get-Field $new 'status')
                    if ([string]$turn.Places[$call] -in 'image_gen', 'image_edit' -and $state -in 'completed', 'failed') {
                        $path = Get-MadePath ([string](Dig $new 'rawOutput' 'path'))
                        if ($path) { Stop-Draw $turn $call $path } else { Stop-Draw $turn $call $null }
                    }
                }
            }
        } elseif ($what -and $null -ne $id) { Send-Grok $turn @{ id = $id; error = @{ code = -32601; message = 'Not available in this chat' } } }
    }
    if ($turn.Pipe.Ended -and $turn.State -eq 'working') { if ($turn.Answer) { $turn.State = 'done' } else { $turn.State = 'failed'; if (-not $turn.Wrong) { try { $turn.Wrong = One-Line $turn.Pipe.Trouble.Result 300 } catch { }; if (-not $turn.Wrong) { $turn.Wrong = 'Grok closed by itself.' } } } }
    if ($turn.State -ne 'working') {
        try { $turn.Pipe.In.Close(); if (-not $turn.Pipe.Process.WaitForExit(300)) { $turn.Pipe.Process.Kill() } } catch { }
        if ($turn.Wrong -match 'authenticat|401|logged in') { $script:GrokSigned = $null }
        Save-Own $turn
    }
}
function Stop-GrokTurn($turn) {
    if ($turn.Chat) { Send-Grok $turn @{ method = 'session/cancel'; params = @{ sessionId = $turn.Chat } }; Start-Sleep -Milliseconds 250 }
    try { $turn.Pipe.Process.Kill() } catch { }; $turn.State = 'stopped'
}

# ---- Antigravity
# Its command line shares the sign-in of the Antigravity app. 
function Find-Antigravity {
    foreach ($command in (Get-Command agy.exe -All -ErrorAction SilentlyContinue)) { return $command.Source }
    $path = "$env:LOCALAPPDATA\agy\bin\agy.exe"; if ([IO.File]::Exists($path)) { return $path }
}
function Test-AntigravityLogin {
    if ($script:AgySigned -and ([DateTime]::UtcNow - $script:AgyAt).TotalMinutes -lt 10) { return $true }
    $said = Ask-Tool $script:Antigravity @('login', '--status') 20
    $script:AgySigned = $said.Code -eq 0; $script:AgyAt = [DateTime]::UtcNow
    return $script:AgySigned
}
function Models-Antigravity {
    if ($script:AgyModels -and ([DateTime]::UtcNow - $script:AgyModelsAt).TotalMinutes -lt 10) { return $script:AgyModels }
    if (-not (Test-AntigravityLogin)) { Stop-Need 'signin' 'Antigravity is on this PC, but nobody is signed in to its command line.' }
    $said = Ask-Tool $script:Antigravity @('models') 30
    # "gemini-4-neon-high <tab> Gemini Neon (High)": one line for every model and level. Its usual level comes first.
    $rows = New-Object Collections.Generic.List[object]; $known = @{}
    foreach ($line in $said.Text.Split("`n")) {
        if ($line -notmatch '^\s*[*-]?\s*([a-z0-9][\w.\-]+)(?:\t\s*|\s{2,})(\S.*?)\s*$') { continue }
        $id = $Matches[1]; $name = $Matches[2]; $level = ''
        if ($id -match '^(.+)-(minimal|low|medium|high|xhigh|max)$' -and $name -match '^(.+?)\s*\([^()]+\)$') { $name = $Matches[1]; $null = $id -match '^(.+)-(minimal|low|medium|high|xhigh|max)$'; $id = $Matches[1]; $level = $Matches[2] }
        if (-not $known.ContainsKey($id)) { $known[$id] = @{ id = $id; name = $name; about = ''; default = ''; first = ($rows.Count -eq 0); levels = @() }; $rows.Add($known[$id]) }
        if ($level) { $known[$id].levels += @{ id = $level } }
    }
    if (-not $rows.Count) { throw "Antigravity gave no list of models. $(One-Line $said.Text 160)" }
    foreach ($row in $rows) {
        $have = @($row.levels | ForEach-Object { $_.id })
        $row.levels = @('minimal', 'low', 'medium', 'high', 'xhigh', 'max' | Where-Object { $have -contains $_ } | ForEach-Object { @{ id = $_ } })
        if ($have.Count) { $row.default = $have[0] }
    }
    $script:AgyModels = @{ models = $rows.ToArray() }; $script:AgyModelsAt = [DateTime]::UtcNow
    return $script:AgyModels
}
function Start-AntigravityTurn($turn) {
    if ($turn.Compact) { throw 'Antigravity compacts its chats by itself.' }
    if ($turn.Pics.Count) { throw 'Pictures cannot go to Antigravity from the hub.' }
    if (-not (Test-AntigravityLogin)) { Stop-Need 'signin' 'Antigravity is on this PC, but nobody is signed in to its command line.' }
    # Only for this one message: the tools of the hub are allowed, commands and changes to files are not.
    $rules = Join-Path $ChatHome 'antigravity-settings.json'
    [IO.File]::WriteAllText($rules, '{"permissions":{"allow":["mcp(gen1/*)"],"deny":["command(*)","write_file(*)"]}}', $Utf8)
    $given = @('--input-format', 'stream-json', '--output-format', 'stream-json', '--settings', $rules)
    $text = $turn.Text
    if ($turn.Chat) { $null = Get-OwnFile 'antigravity' $turn.Chat; $given += '--conversation'; $given += $turn.Chat } else { $turn.Title = One-Line $text 60; $text = "($Manner)`n`n$text" }
    if ($text.StartsWith('/')) { $text = " $text" }
    if ($turn.Want) {
        $slug = $turn.Want
        foreach ($row in (Models-Antigravity).models) { if ($row.id -eq $turn.Want -and $row.levels.Count) { $have = @($row.levels | ForEach-Object { $_.id }); $slug += '-' + $(if ($have -contains $turn.Effort) { $turn.Effort } else { $row.default }) } }
        $given += '--model'; $given += $slug; $turn.Model = $turn.Want
    }
    $turn.Step = -1
    $turn.Pipe = Open-Program $script:Antigravity $given $ChatHome
    $turn.Pipe.In.WriteLine((To-Json @{ event = 'user'; message = @{ content = $text } }))
    $turn.Pipe.In.Close()
}
function Step-AntigravityTurn($turn) {
    $script:Room = 700000
    Read-Lines $turn.Pipe
    while ($turn.Pipe.Events.Count) {
        $said = $turn.Pipe.Events.Dequeue()
        if (Get-Field $said 'conversation_id') { $turn.Chat = [string](Get-Field $said 'conversation_id') }
        switch ([string](Get-Field $said 'event')) {
            'step_update' {
                $step = Get-Field $said 'step_update'; $kind = [string](Get-Field $step 'step_type')
                if ($kind -eq 'agent_response') {
                    # A new answer begins after a tool was used. What was said before it becomes a step.
                    $index = [int](Get-Field $step 'step_index')
                    if ($index -ne $turn.Step) { $turn.Step = $index; if ($turn.Answer.Trim()) { $turn.Steps += One-Line $turn.Answer 160 }; $turn.Answer = '' }
                    $turn.Answer += [string](Get-Field $step 'text_delta'); $turn.Dirty = $true
                    $used = Dig $step 'usage' 'input_tokens'; if ($used) { $turn.Ctx = @{ used = [long]$used; limit = $(if ("$($turn.Model)" -match 'gemini|^$') { 1000000 } else { 200000 }) } }
                } elseif ($kind -eq 'subagent') {
                    $index = [string](Get-Field $step 'step_index'); $place = 0
                    foreach ($one in @(Get-List $step 'subagent_info' 'subagents')) {
                        $place++; if ([string](Get-Field $one 'type_name') -notmatch 'image') { continue }
                        $id = "helper$index-$place"; if (@($turn.Draws | Where-Object { $_.Id -eq $id }).Count) { continue }
                        if ($turn.Answer.Trim()) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }
                        $turn.Steps += New-Step 'Made a picture' ([string](Get-Field $one 'initial_prompt')) 'call'
                        Start-Draw $turn $id
                    }
                } elseif ($kind -eq 'tool' -and (Get-Field $step 'tool_name') -eq 'generate_image' -and (Get-Field $step 'state') -ne 'DONE') {
                    Start-Draw $turn "tool$(Get-Field $step 'step_index')"
                } elseif ($kind -eq 'tool' -and (Get-Field $step 'state') -eq 'DONE') {
                    if ($turn.Answer.Trim()) { $turn.Steps += One-Line $turn.Answer 160; $turn.Answer = '' }
                    $info = Get-Field $step 'tool_info'; $given = Get-Field $info 'parameters'
                    $tool = [string](Get-Field $step 'tool_name'); foreach ($key in 'ToolName', 'tool_name', 'toolName') { $value = Get-Field $given $key; if ($value -is [string] -and $value) { $tool = $value } }
                    $inside = $given; foreach ($key in 'Arguments', 'arguments') { $value = Get-Field $given $key; if ($value) { $inside = $value; if ($value -is [string]) { try { $inside = From-Json $value } catch { } } } }
                    $code = if ($inside -isnot [string]) { Get-Field $inside 'code' }
                    $words = if ($tool -eq 'run_script') { 'Ran a script' } else { 'Used ' + ($tool -replace '_', ' ') }
                    $turn.Steps += $(if ($code -is [string] -and $code) { New-Step $words $code 'luau' (Get-Field $info 'output') } else { New-Step $words "$tool($(To-Json $inside))" 'call' (Get-Field $info 'output') })
                    $turn.Dirty = $true
                }
            }
            'result' {
                $end = Get-Field $said 'result'
                if (Get-Field $end 'conversation_id') { $turn.Chat = [string](Get-Field $end 'conversation_id') }
                $words = ([string](Get-Field $end 'response')).Trim()
                if ((Get-Field $end 'status') -eq 'SUCCESS') { if ($words) { $turn.Answer = $words }; $turn.State = 'done' } else { $turn.Wrong = ([string](Get-Field $end 'error')).Split("`n")[0]; $turn.State = 'failed' }
            }
        }
    }
    if ($turn.Chat -match '^[0-9a-f-]{36}$') { Watch-Pictures $turn "$env:USERPROFILE\.gemini\antigravity-cli\brain\$($turn.Chat)" }
    if ($turn.Pipe.Ended -and $turn.State -eq 'working') { $turn.State = 'failed'; if (-not $turn.Wrong) { try { $turn.Wrong = One-Line $turn.Pipe.Trouble.Result 300 } catch { }; if (-not $turn.Wrong) { $turn.Wrong = 'Antigravity closed by itself.' } } }
    if ($turn.State -ne 'working') { Save-Own $turn }
}

# ---- How much of the person's own plan is used, as each app reports it itself
# Asking takes some seconds, so it runs beside everything else and the hub gets the answer when it is there.
$script:Jobs = New-Object Collections.Generic.List[object]
$script:UsageKept = @{}
function Start-Usage($app, $ticket, $box) {
    $kept = $script:UsageKept[$app]
    if ($kept -and ([DateTime]::UtcNow - $kept.At).TotalSeconds -lt 40) { return $kept.Data }
    if ($app -eq 'codex') {
        $said = Get-Field (Ask-Codex 'account/rateLimits/read' @{}) 'rateLimits'
        $limits = @(foreach ($name in 'primary', 'secondary') {
            $one = Get-Field $said $name; if (-not $one) { continue }
            $minutes = [int](Get-Field $one 'windowDurationMins')
            @{ name = $(if ($minutes -ge 40000) { 'This month' } elseif ($minutes -ge 10000) { 'This week' } elseif ($minutes -ge 1400) { 'Today' } else { "$([Math]::Round($minutes / 60)) hours" }); used = [double](Get-Field $one 'usedPercent'); resets = [long](Get-Field $one 'resetsAt') }
        })
        return Save-Usage $app @{ limits = $limits; plan = [string](Get-Field $said 'planType') }
    }
    foreach ($job in $script:Jobs) { if ($job.App -eq $app) { $job.Tickets += , @($ticket, $box); return $null } }
    $program, $given = switch ($app) { 'claude' { $script:Claude, @('-p', '/usage', '--output-format', 'json') } 'grok' { $script:Grok, @('usage', '--json') } 'antigravity' { $script:Antigravity, @('usage', '--json') } }
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $program; $start.WorkingDirectory = $ChatHome; $start.UseShellExecute = $false; $start.CreateNoWindow = $true
    $start.Arguments = $given -join ' '
    $start.RedirectStandardInput = $start.RedirectStandardOutput = $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = $Utf8
    foreach ($name in 'CLAUDECODE', 'CLAUDE_CODE_ENTRYPOINT', 'CODEX_SANDBOX', 'CODEX_THREAD_ID') { if ($start.EnvironmentVariables.ContainsKey($name)) { $start.EnvironmentVariables.Remove($name) } }
    $process = [Diagnostics.Process]::Start($start)
    $process.StandardInput.Close()
    $script:Jobs.Add(@{ App = $app; Process = $process; Out = $process.StandardOutput.ReadToEndAsync(); Err = $process.StandardError.ReadToEndAsync(); Began = [DateTime]::UtcNow; Tickets = @(, @($ticket, $box)) })
    return $null
}
function Save-Usage($app, $data) { $data.at = Now-Unix; $script:UsageKept[$app] = @{ At = [DateTime]::UtcNow; Data = $data }; return $data }
function To-Unix($text) { $when = [DateTimeOffset]::MinValue; if ($text -and [DateTimeOffset]::TryParse([string]$text, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$when)) { return $when.ToUnixTimeSeconds() }; return 0 }
function Read-Usage($app, $text) {
    # Grok says what it waits for before its answer.
    $from = $text.IndexOf('{'); if ($from -lt 0) { throw 'It gave no report about its usage.' }
    $said = From-Json $text.Substring($from)
    if ($app -eq 'grok') {
        if ((Get-Field $said 'status') -ne 'ok') { throw 'Grok gave no report about its usage.' }
        $period = [string](Get-Field $said 'period')
        return @{ limits = @(@{ name = $(switch ($period) { 'weekly' { 'This week' } 'monthly' { 'This month' } 'daily' { 'Today' } default { 'Your plan' } }); used = [double](Get-Field $said 'usedPercent'); resets = (To-Unix (Get-Field $said 'resetsAt')) }); plan = [string](Get-Field $said 'plan') }
    }
    if ($app -eq 'antigravity') {
        $limits = @(foreach ($group in @(Get-List $said 'command' 'data' 'groups')) { foreach ($one in @(Get-List $group 'buckets')) {
            $left = Get-Field $one 'remaining_fraction'; if ($null -eq $left) { continue }
            @{ name = $(switch ([string](Get-Field $one 'window')) { 'weekly' { 'This week' } '5h' { '5 hours' } default { [string](Get-Field $one 'window') } }); group = ([string](Get-Field $group 'name')) -replace ' models?$', ''; used = [Math]::Round((1 - [double]$left) * 100, 2); resets = (To-Unix (Get-Field $one 'reset_time')) }
        } })
        return @{ limits = $limits; plan = '' }
    }
    # Claude Code answers in words: "Current session: 12% used · resets Jan 5 at 3pm".
    $words = [string](Get-Field $said 'result')
    if ((Get-Field $said 'is_error') -eq $true) { throw $words }
    $limits = @(foreach ($match in [regex]::Matches($words, '(?im)^\W*(current [^:\n]+?|usage credits[^:\n]*)\s*:\s*(\d+(?:\.\d+)?)%\s*used(?:[^\n]*?resets?\s+([^\n]+))?')) {
        $name = $match.Groups[1].Value
        @{ name = $(if ($name -match 'session') { '5 hours' } elseif ($name -match 'week \(all') { 'This week' } elseif ($name -match 'week \((.+)\)') { "This week, $($Matches[1])" } else { $name }); used = [double]::Parse($match.Groups[2].Value, [Globalization.CultureInfo]::InvariantCulture); resets = 0; when = (One-Line $match.Groups[3].Value 60) }
    })
    if (-not $limits.Count) { throw 'Claude Code shows no plan limits. Sign in with your Claude subscription: open a terminal, run claude and type /login.' }
    return @{ limits = $limits; plan = '' }
}
function Step-Usage {
    foreach ($job in $script:Jobs.ToArray()) {
        if (-not $job.Out.IsCompleted) {
            if (([DateTime]::UtcNow - $job.Began).TotalSeconds -lt 35) { continue }
            try { $job.Process.Kill() } catch { }
        }
        $null = $script:Jobs.Remove($job)
        $script:Need = $null
        try { $reply = (Save-Usage $job.App (Read-Usage $job.App ([string]$job.Out.Result))).Clone(); $reply.ok = $true } catch { $reply = @{ ok = $false; wrong = (One-Line "$($_.Exception.Message)" 300) } }
        foreach ($to in $job.Tickets) { try { Write-Whole (Join-Path $to[1] "chat\out\$($to[0]).json") ((To-Json $reply) + "`n" + $Done) } catch { } }
    }
}

# ---- Answers for the hub
function Write-Turn($turn) {
    if ($turn.State -ne 'working' -and -not $turn.Tidy) { $turn.Tidy = $true; Finish-Pictures $turn }
    # While it is written, a link to a picture is not shown either.
    $words = if ($turn.State -eq 'working' -and $turn.Answer -match 'file:|\.(png|jpe?g|webp)') { (Split-Pictures ($turn.Answer -replace '!?\[[^\]\r\n]*\]?\(?\s*<?file:[^)\r\n]*$', '')).Text } else { $turn.Answer }
    $turn.Dirty = $false
    $turn.Wrote = [DateTime]::UtcNow
    # The scripts themselves are in a file of their own, written only when a step was added or finished.
    $size = $turn.Steps.Count; foreach ($step in $turn.Steps) { if ($step -is [hashtable]) { $size += ([string]$step.c).Length + ([string]$step.o).Length } }
    if ($size -ne $turn.Seen) { $turn.Seen = $size; try { Write-Whole (Join-Path $turn.Box "chat\live\$($turn.Ticket).steps.json") ((To-Json @{ steps = @($turn.Steps | Select-Object -Last 60) }) + "`n" + $Done) } catch { } }
    $row = @{ state = $turn.State; app = $turn.App; chat = $turn.Chat; title = $turn.Title; model = $turn.Model; text = (Cut $words 14000); sv = $turn.Seen; pics = @($turn.Made); draws = @($turn.Draws | ForEach-Object { @{ id = [string]$_.Id; s = [Math]::Round(([DateTime]::UtcNow - $_.Began).TotalSeconds, 1); pic = $_.Pic; bad = $_.Bad } }); note = $turn.Note; ctx = $turn.Ctx; plan = $turn.Plan; wrong = (One-Line $turn.Wrong 300); at = (Now-Unix) }
    try { Write-Whole (Join-Path $turn.Box "chat\live\$($turn.Ticket).json") ((To-Json $row) + "`n" + $Done) } catch { }
}
function Get-Apps {
    if (-not $script:Looked2) {
        $script:Looked2 = $true
        $script:Codex = Find-Codex
        $script:Claude = Find-Claude
        $script:Grok = Find-Grok
        $script:Antigravity = Find-Antigravity
    }
    $list = @()
    if ($script:Codex) { $list += @{ id = 'codex'; name = 'Codex' } }
    if ($script:Claude) { $list += @{ id = 'claude'; name = 'Claude Code' } }
    if ($script:Grok) { $list += @{ id = 'grok'; name = 'Grok' } }
    if ($script:Antigravity) { $list += @{ id = 'antigravity'; name = 'Antigravity' } }
    return , $list
}
function Answer-Chat($ask, $box, $ticket) {
    $apps = Get-Apps
    $op = [string](Get-Field $ask 'op'); $app = [string](Get-Field $ask 'app'); $chat = [string](Get-Field $ask 'chat')
    if ($op -eq 'apps') { return @{ apps = $apps } }
    if ($op -eq 'stop') {
        foreach ($turn in $script:Turns) { if ($turn.Ticket -eq [string](Get-Field $ask 'turn') -and $turn.State -eq 'working') { if ($turn.App -eq 'codex') { Stop-CodexTurn $turn } elseif ($turn.App -eq 'grok') { Stop-GrokTurn $turn } else { Stop-ClaudeTurn $turn }; $turn.Dirty = $true } }
        return @{}
    }
    $words = switch ($app) { 'codex' { 'Codex' } 'claude' { 'Claude' } 'grok' { 'Grok' } 'antigravity' { 'Antigravity' } default { throw 'That app was not found on this PC.' } }
    if (-not @($apps | Where-Object { $_.id -eq $app }).Count) {
        # Looked for again, so a tool that was just installed is found.
        $script:Looked2 = $false; $apps = Get-Apps
        if (-not @($apps | Where-Object { $_.id -eq $app }).Count) { Stop-Need 'install' "$(switch ($app) { 'claude' { 'Claude Code' } 'grok' { 'The Grok program' } 'antigravity' { "Antigravity's command line" } default { $words } }) is not on this PC yet. It is separate from the app." }
    }
    if ($op -eq 'models') { return (& "Models-$words") }
    if ($op -eq 'usage') { return (Start-Usage $app $ticket $box) }
    # The first question named Codex and Claude Code, so the others have one of their own.
    $yes = Join-Path $Base "chat-allowed-$app.txt"
    if ($app -notin 'codex', 'claude' -and -not [IO.File]::Exists($yes)) {
        Tell 'asking'
        $said = Ask-Permission $words $yes
        Tell 'ready'
        if (-not $said) { throw 'You said no in the window on your desktop. Try again if you want to allow it.' }
    }
    if ($op -eq 'list') { return (& "List-$words" ([string](Get-Field $ask 'find')) (Get-Field $ask 'cursor')) }
    if ($op -eq 'read') { return (& "Read-$words" $chat ([Math]::Min(60, [Math]::Max(1, [int](Get-Field $ask 'most')))) ([string](Get-Field $ask 'mark')) $box) }
    if ($op -eq 'send' -or $op -eq 'compact') {
        $text = ([string](Get-Field $ask 'text')).Trim()
        if ($op -eq 'compact') { if (-not $chat) { throw 'There is nothing to compact yet.' }; $text = '/compact' }
        if (-not $text) { throw 'There is nothing to send.' }
        foreach ($turn in $script:Turns) { if ($turn.State -eq 'working' -and $chat -and $turn.Chat -eq $chat) { throw 'It is still answering the last message.' } }
        if (@($script:Turns | Where-Object { $_.State -eq 'working' }).Count -ge 3) { throw 'Three chats are answering already. Wait for one of them.' }
        $want = "$(Get-Field $ask 'model')"; if ($want -notmatch '^[A-Za-z0-9][\w.\-\[\]]{1,60}$') { $want = '' }
        $effort = "$(Get-Field $ask 'effort')"; if ($effort -notmatch '^[a-z]{2,12}$') { $effort = '' }
        # Pictures may only come from the workspace folder of the hub that asks.
        $root = [IO.Path]::GetFullPath((Join-Path $box '..\..')); $pics = @()
        foreach ($path in @(Get-List $ask 'pics')) {
            if (-not $path) { continue }
            $full = [IO.Path]::GetFullPath((Join-Path $root ([string]$path)))
            if ($full.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase) -and $full -match '\.(png|jpe?g)$' -and [IO.File]::Exists($full) -and (Get-Item $full).Length -lt 8MB -and $pics.Count -lt 4) { $pics += $full }
        }
        $turn = @{ Ticket = $ticket; App = $app; Chat = $chat; Text = (Cut $text 12000); Pics = $pics; Box = $box; State = 'working'; Title = ''; Model = ''; Answer = ''; Part = ''; Steps = @(); Places = @{}; Seen = -1; Made = @(); Draws = @(); Paths = @(); LookAt = $null; Tidy = $false; Parts = $null; Asked = $false; Refused = ''; Again = 0; Note = ''; Wrong = ''; Dirty = $true; Queued = $false; Compact = ($op -eq 'compact'); Want = $want; Effort = $effort; Ctx = $null; Plan = $null; Looked = [DateTime]::MinValue; Wrote = [DateTime]::MinValue; Began = [DateTime]::UtcNow }
        & "Start-${words}Turn" $turn
        $script:Turns.Add($turn)
        Write-Turn $turn
        return @{ turn = $ticket; chat = $turn.Chat; title = $turn.Title }
    }
    throw 'Unknown question.'
}
function Ask-Permission($who, $file) {
    if ([IO.File]::Exists($file)) { return $true }
    Add-Type -AssemblyName System.Windows.Forms
    $front = New-Object Windows.Forms.Form
    $front.TopMost = $true; $front.ShowInTaskbar = $false; $front.Opacity = 0; $front.StartPosition = 'CenterScreen'
    $front.Show(); $front.Activate()
    $said = [Windows.Forms.MessageBox]::Show($front, "The Gen1 hub in Roblox wants to show your $who chats and send messages to them.`n`nMessages use your own accounts. They can read files on this PC and work the hub, but not change files.`n`nOnly allow this if you just opened it in the hub yourself.", 'Gen1 hub', 'YesNo', 'Question', 'Button2')
    $front.Dispose()
    if ("$said" -ne 'Yes') { return $false }
    [IO.File]::WriteAllText($file, "Allowed $(Get-Date -Format s). Delete this file to be asked again.", $Utf8)
    return $true
}
function Chat {
    $created = $false
    $only = New-Object Threading.Mutex($true, 'Local\Gen1HubChat', [ref]$created)
    if (-not $created) { return }
    Add-Type -AssemblyName System.Web.Extensions
    $script:Js = New-Object Web.Script.Serialization.JavaScriptSerializer
    $script:Js.MaxJsonLength = [int]::MaxValue
    $script:Js.RecursionLimit = 300
    $script:Turns = New-Object Collections.Generic.List[object]
    $script:Reader = $null
    [IO.Directory]::CreateDirectory($ChatHome) | Out-Null
    $script:Boxes = @(Get-Boxes $false)
    if (-not $script:Boxes.Count) { $script:Boxes = @(Get-Boxes $true) }
    $state = 'starting'; $last = [DateTime]::UtcNow; $beat = [DateTime]::MinValue
    function Tell($word) { foreach ($box in $script:Boxes) { try { $null = [IO.Directory]::CreateDirectory((Join-Path $box 'chat\live')); $null = [IO.Directory]::CreateDirectory((Join-Path $box 'chat\out')); Write-Whole (Join-Path $box 'chat\state.json') (To-Json @{ state = $word; at = (Now-Unix) }) } catch { } } }
    try {
        foreach ($box in $script:Boxes) {
            foreach ($folder in 'live', 'out', 'ask') { Get-ChildItem (Join-Path $box "chat\$folder") -File -ErrorAction SilentlyContinue | Where-Object { ([DateTime]::UtcNow - $_.LastWriteTimeUtc).TotalMinutes -gt 10 } | ForEach-Object { try { $_.Delete() } catch { } } }
            Get-ChildItem (Join-Path $box 'chat\pics') -File -ErrorAction SilentlyContinue | Where-Object { ([DateTime]::UtcNow - $_.LastWriteTimeUtc).TotalDays -gt 3 } | ForEach-Object { try { $_.Delete() } catch { } }
        }
        Tell 'asking'
        if (-not (Ask-Permission 'Codex and Claude Code' $Allowed)) { Tell 'refused'; return }
        while ($true) {
            $now = [DateTime]::UtcNow
            if (($now - $beat).TotalSeconds -gt 4) { $beat = $now; Tell 'ready' }
            foreach ($box in $script:Boxes) {
                foreach ($path in @(try { [IO.Directory]::GetFiles((Join-Path $box 'chat\ask'), '*.json') } catch { })) {
                    $ticket = [IO.Path]::GetFileNameWithoutExtension($path)
                    if ($ticket -notmatch '^[0-9a-f]{12}$') { continue }
                    $text = Read-Text $path
                    if (-not $text -or -not $text.TrimEnd().EndsWith($Done)) { continue }
                    try { [IO.File]::Delete($path) } catch { continue }
                    $last = [DateTime]::UtcNow
                    $script:Need = $null
                    try {
                        $reply = Answer-Chat (From-Json $text.TrimEnd().Substring(0, $text.TrimEnd().Length - $Done.Length)) $box $ticket
                        # Nothing yet: the answer is written when it is there.
                        if ($null -eq $reply) { continue }
                        $reply = $reply.Clone(); $reply.ok = $true
                    } catch { $reply = @{ ok = $false; wrong = (One-Line $_.Exception.Message 300); need = $script:Need } }
                    try { Write-Whole (Join-Path $box "chat\out\$ticket.json") ((To-Json $reply) + "`n" + $Done) } catch { }
                }
            }
            if ($script:Jobs.Count) { Step-Usage; $last = [DateTime]::UtcNow }
            foreach ($turn in $script:Turns.ToArray()) {
                if ($turn.State -eq 'working') {
                    try { if ($turn.App -eq 'codex') { Step-CodexTurn $turn } elseif ($turn.App -eq 'grok') { Step-GrokTurn $turn } elseif ($turn.App -eq 'antigravity') { Step-AntigravityTurn $turn } else { Step-ClaudeTurn $turn } } catch { $turn.Wrong = "$($_.Exception.Message)"; $turn.State = 'failed' }
                    if ($turn.State -eq 'working' -and ([DateTime]::UtcNow - $turn.Began).TotalMinutes -gt 30) { $turn.Wrong = 'It took longer than half an hour.'; $turn.State = 'failed' }
                }
                $since = ([DateTime]::UtcNow - $turn.Wrote).TotalMilliseconds
                if ($turn.State -ne 'working') { Close-Program $turn.Pipe; Write-Turn $turn; $null = $script:Turns.Remove($turn) }
                elseif (($turn.Dirty -and $since -gt 160) -or $since -gt 4000) { Write-Turn $turn }
                $last = [DateTime]::UtcNow
            }
            if (([DateTime]::UtcNow - $last).TotalMinutes -gt 4) { break }
            Start-Sleep -Milliseconds $(if ($script:Turns.Count) { 40 } else { 90 })
        }
    } finally {
        foreach ($turn in $script:Turns) { Close-Program $turn.Pipe }
        Close-Program $script:Reader
        Tell 'off'
        $only.ReleaseMutex()
    }
}
function Start-Chat {
    # Only when a hub asks, and only once.
    foreach ($box in $script:Boxes) {
        $wait = try { [IO.Directory]::GetFiles((Join-Path $box 'chat\ask'), '*.json').Count } catch { 0 }
        if (-not $wait) { continue }
        $there = $null
        if ([Threading.Mutex]::TryOpenExisting('Local\Gen1HubChat', [ref]$there)) { $there.Dispose(); return }
        Start-Process powershell.exe -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$Self`"", 'chat'
        return
    }
}

if ($Mode -eq 'install') { Install } elseif ($Mode -eq 'chat') { Chat } else { Serve }
