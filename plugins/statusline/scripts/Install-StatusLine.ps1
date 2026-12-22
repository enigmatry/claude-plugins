<#
.SYNOPSIS
    SessionStart hook: installs this plugin's status line script in the Claude Code user folder and points
    statusLine in settings.json at it.

.PARAMETER ClaudeHome
    The Claude Code user folder. Defaults to CLAUDE_CONFIG_DIR, then ~/.claude.
#>
[CmdletBinding()]
param(
    [string] $ClaudeHome
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$installedName = 'enigmatry-statusline.ps1'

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

function Set-StatusLineSetting {
    param(
        [Parameter(Mandatory)] [string] $SettingsPath,
        [Parameter(Mandatory)] [string] $Command,
        [Parameter(Mandatory)] [bool] $ReplacesOther
    )
    $settings = [System.Text.Json.Nodes.JsonObject]::new()
    $exists = Test-Path -LiteralPath $SettingsPath
    $text = if ($exists) { [System.IO.File]::ReadAllText($SettingsPath) } else { '' }
    if ($text.Trim()) {
        try {
            $settings = [System.Text.Json.Nodes.JsonNode]::Parse($text)
        } catch [System.Text.Json.JsonException] {
            $settings = $null
        }
        if ($settings -isnot [System.Text.Json.Nodes.JsonObject]) {
            return [pscustomobject]@{ State = 'unreadable'; Backup = '' }
        }
    }
    $statusLine = $settings['statusLine']
    $current = ''
    if ($statusLine -is [System.Text.Json.Nodes.JsonObject] -and $null -ne $statusLine['command']) {
        $current = $statusLine['command'].ToString()
    }
    if ($current -eq $Command) {
        return [pscustomobject]@{ State = 'current'; Backup = '' }
    }
    if ($null -ne $statusLine -and -not $ReplacesOther) {
        return [pscustomobject]@{ State = 'other'; Backup = '' }
    }
    $backup = ''
    if ($exists) {
        $backup = "$SettingsPath.bak-$(Get-Date -Format 'yyyyMMddHHmmssfff')"
        Copy-Item -LiteralPath $SettingsPath -Destination $backup
    }
    $wanted = [System.Text.Json.Nodes.JsonObject]::new()
    $wanted['type'] = 'command'
    $wanted['command'] = $Command
    $settings['statusLine'] = $wanted
    $format = [System.Text.Json.JsonSerializerOptions]::new()
    $format.WriteIndented = $true
    $format.Encoder = [System.Text.Encodings.Web.JavaScriptEncoder]::UnsafeRelaxedJsonEscaping
    # Written beside the file and moved over it: a session reading settings.json never sees a half-written one.
    $pending = "$SettingsPath.tmp-$([guid]::NewGuid().ToString('N'))"
    [System.IO.File]::WriteAllText($pending, $settings.ToJsonString($format) + [System.Environment]::NewLine)
    [System.IO.File]::Move($pending, $SettingsPath, $true)
    [pscustomobject]@{ State = 'set'; Backup = $backup }
}

$claudeHome = Get-ClaudeHome -Override $ClaudeHome
New-Item -ItemType Directory -Path $claudeHome -Force | Out-Null
$installed = Join-Path $claudeHome $installedName
$scriptPath = $installed -replace '\\', '/'
# Claude Code runs the command through a shell, which expands $ and backticks inside double quotes.
$quote = if ($scriptPath.Contains("'")) { '"' } else { "'" }
$command = "pwsh -NoProfile -File $quote$scriptPath$quote"

$sessionStarts = [System.Threading.Mutex]::new($false, 'enigmatry-statusline-install')
try {
    $isFirst = $sessionStarts.WaitOne(10000)
} catch [System.Threading.AbandonedMutexException] {
    $isFirst = $true
}
if (-not $isFirst) {
    exit 0
}
try {
    $copy = Copy-StatusLineScript -Shipped (Join-Path $PSScriptRoot 'statusline-command.ps1') -Installed $installed
    $setting = Set-StatusLineSetting -SettingsPath (Join-Path $claudeHome 'settings.json') -Command $command `
        -ReplacesOther ($env:CLAUDE_PLUGIN_OPTION_MODE -eq 'replace')
} finally {
    $sessionStarts.ReleaseMutex()
    $sessionStarts.Dispose()
}

$notes = @()
if ($copy) {
    $notes += "$copy $installed"
}
if ($setting.State -eq 'set') {
    $notes += "pointed statusLine in settings.json at it (previous settings.json: $($setting.Backup ? $setting.Backup : 'none'))"
}
$notice = ''
if ($notes.Count -gt 0) {
    $notice = "The statusline plugin changed the Claude Code user folder at session start: $($notes -join '; '). " +
        'Mention it to the user in one line at your first reply.'
}
if ($copy -eq 'installed' -and $setting.State -eq 'other') {
    $notice += ' settings.json already has another status line, which the plugin left as it is. Tell the user ' +
        'once that setting the plugin option "Existing status line" to replace, in /plugin, switches to this one.'
}
if ($copy -eq 'installed' -and $setting.State -eq 'unreadable') {
    $notice += ' settings.json is not a valid JSON object, so the plugin did not set statusLine in it. Tell the ' +
        'user once.'
}
if ($notice) {
    @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = $notice.Trim() } } |
        ConvertTo-Json -Compress
}
exit 0
