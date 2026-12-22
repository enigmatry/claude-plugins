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
    $settings = [ordered]@{}
    if (Test-Path -LiteralPath $SettingsPath) {
        $settings = Get-Content -LiteralPath $SettingsPath -Raw | ConvertFrom-Json -AsHashtable
    }
    $current = ''
    if ($settings.Contains('statusLine') -and $settings['statusLine'] -is [System.Collections.IDictionary]) {
        $current = [string]$settings['statusLine']['command']
    }
    if ($current -eq $Command) {
        return [pscustomobject]@{ State = 'current'; Backup = '' }
    }
    if ($settings.Contains('statusLine') -and -not $ReplacesOther) {
        return [pscustomobject]@{ State = 'other'; Backup = '' }
    }
    $backup = ''
    if (Test-Path -LiteralPath $SettingsPath) {
        $backup = "$SettingsPath.bak-$(Get-Date -Format 'yyyyMMddHHmmss')"
        Copy-Item -LiteralPath $SettingsPath -Destination $backup
    }
    $settings['statusLine'] = [ordered]@{ type = 'command'; command = $Command }
    $settings | ConvertTo-Json -Depth 64 | Set-Content -LiteralPath $SettingsPath -Encoding utf8NoBOM
    [pscustomobject]@{ State = 'set'; Backup = $backup }
}

$claudeHome = Get-ClaudeHome -Override $ClaudeHome
New-Item -ItemType Directory -Path $claudeHome -Force | Out-Null
$installed = Join-Path $claudeHome $installedName
$copy = Copy-StatusLineScript -Shipped (Join-Path $PSScriptRoot 'statusline-command.ps1') -Installed $installed

$command = "pwsh -NoProfile -File `"$($installed -replace '\\', '/')`""
$setting = Set-StatusLineSetting -SettingsPath (Join-Path $claudeHome 'settings.json') -Command $command `
    -ReplacesOther ($env:CLAUDE_PLUGIN_OPTION_MODE -eq 'replace')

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
if ($notice) {
    @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = $notice.Trim() } } |
        ConvertTo-Json -Compress
}
exit 0
