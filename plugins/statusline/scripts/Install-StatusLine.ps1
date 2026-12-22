<#
.SYNOPSIS
    Installs, switches on or switches off this plugin's status line in the Claude Code user folder.

.PARAMETER Action
    Sync (the SessionStart hook): install or update the script and set statusLine when settings.json has none;
    does nothing once the status line was switched off. On: switch to this status line, also over another one.
    Off: put back the status line that was there before, remove the script and stay off.

.PARAMETER ClaudeHome
    The Claude Code user folder. Defaults to CLAUDE_CONFIG_DIR, then ~/.claude.
#>
[CmdletBinding()]
param(
    [ValidateSet('Sync', 'On', 'Off')] [string] $Action = 'Sync',
    [string] $ClaudeHome
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Get-ClaudeHome {
    param([string] $Override)
    if ($Override) {
        return $Override
    }
    if ($env:CLAUDE_CONFIG_DIR) {
        return $env:CLAUDE_CONFIG_DIR
    }
    Join-Path $HOME '.claude'
}

function Read-JsonObject {
    # $null when the file holds something other than a JSON object; an empty object when it is missing or empty.
    param([Parameter(Mandatory)] [string] $Path)
    $text = if (Test-Path -LiteralPath $Path) { [System.IO.File]::ReadAllText($Path) } else { '' }
    if (-not $text.Trim()) {
        return , [System.Text.Json.Nodes.JsonObject]::new()
    }
    try {
        $node = [System.Text.Json.Nodes.JsonNode]::Parse($text)
    } catch [System.Text.Json.JsonException] {
        return $null
    }
    if ($node -is [System.Text.Json.Nodes.JsonObject]) {
        return , $node
    }
    $null
}

function Save-JsonObject {
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [System.Text.Json.Nodes.JsonObject] $Json
    )
    $format = [System.Text.Json.JsonSerializerOptions]::new()
    $format.WriteIndented = $true
    $format.Encoder = [System.Text.Encodings.Web.JavaScriptEncoder]::UnsafeRelaxedJsonEscaping
    # Written beside the file and moved over it: a session reading settings.json never sees a half-written one.
    $pending = "$Path.tmp-$([guid]::NewGuid().ToString('N'))"
    [System.IO.File]::WriteAllText($pending, $Json.ToJsonString($format) + [System.Environment]::NewLine)
    [System.IO.File]::Move($pending, $Path, $true)
}

function Backup-File {
    param([Parameter(Mandatory)] [string] $Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return ''
    }
    $backup = "$Path.bak-$(Get-Date -Format 'yyyyMMddHHmmssfff')"
    Copy-Item -LiteralPath $Path -Destination $backup
    $backup
}

function Copy-StatusLineScript {
    param(
        [Parameter(Mandatory)] [string] $Shipped,
        [Parameter(Mandatory)] [string] $Installed
    )
    if (-not (Test-Path -LiteralPath $Installed)) {
        Copy-Item -LiteralPath $Shipped -Destination $Installed
        return 'installed'
    }
    if ((Get-FileHash -LiteralPath $Shipped).Hash -eq (Get-FileHash -LiteralPath $Installed).Hash) {
        return ''
    }
    Copy-Item -LiteralPath $Shipped -Destination $Installed -Force
    'updated'
}

function Get-StatusLineCommand {
    param([System.Text.Json.Nodes.JsonObject] $Settings)
    $statusLine = $Settings['statusLine']
    if ($statusLine -is [System.Text.Json.Nodes.JsonObject] -and $null -ne $statusLine['command']) {
        return $statusLine['command'].ToString()
    }
    ''
}

function Enable-StatusLine {
    # Returns current, other (another status line was kept), unreadable, or set with the settings backup.
    param(
        [Parameter(Mandatory)] [string] $SettingsPath,
        [Parameter(Mandatory)] [string] $StatePath,
        [Parameter(Mandatory)] [string] $Command,
        [Parameter(Mandatory)] [bool] $ReplacesOther
    )
    $settings = Read-JsonObject -Path $SettingsPath
    if ($null -eq $settings) {
        return [pscustomobject]@{ State = 'unreadable'; Backup = '' }
    }
    if ((Get-StatusLineCommand -Settings $settings) -eq $Command) {
        return [pscustomobject]@{ State = 'current'; Backup = '' }
    }
    $previous = $settings['statusLine']
    if ($null -ne $previous -and -not $ReplacesOther) {
        return [pscustomobject]@{ State = 'other'; Backup = '' }
    }
    $state = [System.Text.Json.Nodes.JsonObject]::new()
    if ($null -ne $previous) {
        $state['previousStatusLine'] = [System.Text.Json.Nodes.JsonNode]::Parse($previous.ToJsonString())
    }
    Save-JsonObject -Path $StatePath -Json $state
    $backup = Backup-File -Path $SettingsPath
    $wanted = [System.Text.Json.Nodes.JsonObject]::new()
    $wanted['type'] = 'command'
    $wanted['command'] = $Command
    $settings['statusLine'] = $wanted
    Save-JsonObject -Path $SettingsPath -Json $settings
    [pscustomobject]@{ State = 'set'; Backup = $backup }
}

function Disable-StatusLine {
    # Returns restored, removed, kept (statusLine was not this plugin's) or unreadable.
    param(
        [Parameter(Mandatory)] [string] $SettingsPath,
        [Parameter(Mandatory)] [string] $StatePath,
        [Parameter(Mandatory)] [string] $Command
    )
    $state = Read-JsonObject -Path $StatePath
    $previousJson = ''
    if ($null -ne $state -and $null -ne $state['previousStatusLine']) {
        $previousJson = $state['previousStatusLine'].ToJsonString()
    }
    $result = Restore-StatusLineSetting -SettingsPath $SettingsPath -Command $Command -PreviousJson $previousJson
    $off = [System.Text.Json.Nodes.JsonObject]::new()
    $off['off'] = $true
    Save-JsonObject -Path $StatePath -Json $off
    $result
}

function Restore-StatusLineSetting {
    param(
        [Parameter(Mandatory)] [string] $SettingsPath,
        [Parameter(Mandatory)] [string] $Command,
        [string] $PreviousJson
    )
    $settings = Read-JsonObject -Path $SettingsPath
    if ($null -eq $settings) {
        return 'unreadable'
    }
    if ((Get-StatusLineCommand -Settings $settings) -ne $Command) {
        return 'kept'
    }
    Backup-File -Path $SettingsPath | Out-Null
    if ($PreviousJson) {
        $settings['statusLine'] = [System.Text.Json.Nodes.JsonNode]::Parse($PreviousJson)
        Save-JsonObject -Path $SettingsPath -Json $settings
        return 'restored'
    }
    $settings.Remove('statusLine') | Out-Null
    Save-JsonObject -Path $SettingsPath -Json $settings
    'removed'
}

function Test-SwitchedOff {
    param([Parameter(Mandatory)] [string] $StatePath)
    $state = Read-JsonObject -Path $StatePath
    $null -ne $state -and $null -ne $state['off'] -and $state['off'].ToString() -eq 'true'
}

function Write-SessionContext {
    param([string] $Text)
    if ($Text) {
        @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = $Text } } |
            ConvertTo-Json -Compress
    }
}

$claudeHome = Get-ClaudeHome -Override $ClaudeHome
New-Item -ItemType Directory -Path $claudeHome -Force | Out-Null
$shipped = Join-Path $PSScriptRoot 'statusline-command.ps1'
$installed = Join-Path $claudeHome 'enigmatry-statusline.ps1'
$settingsPath = Join-Path $claudeHome 'settings.json'
$statePath = Join-Path $claudeHome 'enigmatry-statusline.json'
$scriptPath = $installed -replace '\\', '/'
# Claude Code runs the command through a shell, which expands $ and backticks inside double quotes.
$quote = if ($scriptPath.Contains("'")) { '"' } else { "'" }
$command = "pwsh -NoProfile -File $quote$scriptPath$quote"

$oneAtATime = [System.Threading.Mutex]::new($false, 'enigmatry-statusline-install')
try {
    $hasTurn = $oneAtATime.WaitOne(10000)
} catch [System.Threading.AbandonedMutexException] {
    $hasTurn = $true
}
if (-not $hasTurn) {
    if ($Action -ne 'Sync') {
        Write-Output 'Another session is setting up the status line. Try again in a moment.'
    }
    exit 0
}
try {
    if ($Action -eq 'Off') {
        $result = Disable-StatusLine -SettingsPath $settingsPath -StatePath $statePath -Command $command
        Remove-Item -LiteralPath $installed -ErrorAction SilentlyContinue
        Write-Output $(switch ($result) {
            'restored' { 'The status line is off. Your previous status line is back in settings.json.' }
            'removed' { 'The status line is off. statusLine was removed from settings.json.' }
            'kept' { 'The status line is off. statusLine in settings.json was not this one, so it was left as it is.' }
            'unreadable' { 'The status line is off, but settings.json is not valid JSON: remove statusLine by hand.' }
        })
        exit 0
    }
    if ($Action -eq 'Sync' -and (Test-SwitchedOff -StatePath $statePath)) {
        exit 0
    }
    $copy = Copy-StatusLineScript -Shipped $shipped -Installed $installed
    $setting = Enable-StatusLine -SettingsPath $settingsPath -StatePath $statePath -Command $command `
        -ReplacesOther ($Action -eq 'On')
    if ($Action -eq 'On' -and $setting.State -eq 'current' -and (Test-SwitchedOff -StatePath $statePath)) {
        Save-JsonObject -Path $statePath -Json ([System.Text.Json.Nodes.JsonObject]::new())
    }
} finally {
    $oneAtATime.ReleaseMutex()
    $oneAtATime.Dispose()
}

if ($Action -eq 'On') {
    Write-Output $(switch ($setting.State) {
        'set' { "The status line is on. Previous settings.json: $(if ($setting.Backup) { $setting.Backup } else { 'none' })." }
        'current' { 'The status line is on. settings.json already pointed at it.' }
        'unreadable' { 'settings.json is not valid JSON, so statusLine was not set. Fix the file and run this again.' }
    })
    exit 0
}

$notes = @()
if ($copy) {
    $notes += "$copy $installed"
}
if ($setting.State -eq 'set') {
    $notes += 'pointed statusLine in settings.json at it'
}
$notice = ''
if ($notes.Count -gt 0) {
    $notice = "The statusline plugin changed the Claude Code user folder at session start: $($notes -join '; '). " +
        'Mention it to the user in one line at your first reply, and that /statusline:off turns it off.'
}
if ($copy -eq 'installed' -and $setting.State -eq 'other') {
    $notice = 'The statusline plugin is enabled, but settings.json already has another status line, which the ' +
        'plugin left as it is. Tell the user once, in one line at your first reply, that /statusline:on switches ' +
        'to the plugin''s status line and /statusline:off turns it off for good.'
}
if ($copy -eq 'installed' -and $setting.State -eq 'unreadable') {
    $notice = 'The statusline plugin could not set statusLine: settings.json is not valid JSON. Tell the user once.'
}
Write-SessionContext -Text $notice
exit 0
