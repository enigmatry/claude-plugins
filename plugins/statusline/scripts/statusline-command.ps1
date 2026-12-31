[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Claude Code sends the payload as UTF-8; [Console]::In decodes it with the console code page and garbles paths.
$stdinReader = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)
$rawInput = $stdinReader.ReadToEnd()
$parsedData = $null
try {
    $parsedData = $rawInput | ConvertFrom-Json
} catch {
    $parsedData = $null
}

function Get-Field($sourceObject, [string]$propertyName) {
    if ($null -eq $sourceObject) {
        return $null
    }
    $matchedProperty = $sourceObject.PSObject.Properties[$propertyName]
    if ($null -eq $matchedProperty) {
        return $null
    }
    return $matchedProperty.Value
}

$workspace = Get-Field $parsedData 'workspace'
$currentDirectory = Get-Field $workspace 'current_dir'
if ([string]::IsNullOrEmpty([string]$currentDirectory)) {
    $currentDirectory = Get-Field $parsedData 'cwd'
}

$contextWindow = Get-Field $parsedData 'context_window'
$usedPercentage = Get-Field $contextWindow 'used_percentage'

$modelInfo = Get-Field $parsedData 'model'
$modelDisplayName = Get-Field $modelInfo 'display_name'
$effortInfo = Get-Field $parsedData 'effort'
$effortLevel = Get-Field $effortInfo 'level'

$rateLimits = Get-Field $parsedData 'rate_limits'
$fiveHour = Get-Field $rateLimits 'five_hour'
$sevenDay = Get-Field $rateLimits 'seven_day'
$fiveHourUsage = Get-Field $fiveHour 'used_percentage'
$fiveHourReset = Get-Field $fiveHour 'resets_at'
if ($null -eq $fiveHourReset) {
    $fiveHourReset = Get-Field $fiveHour 'reset_at'
}
$sevenDayUsage = Get-Field $sevenDay 'used_percentage'
$sevenDayReset = Get-Field $sevenDay 'resets_at'
if ($null -eq $sevenDayReset) {
    $sevenDayReset = Get-Field $sevenDay 'reset_at'
}

$claudeVersion = Get-Field $parsedData 'version'

$branch = ''
$gitDirectory = [string]$currentDirectory
if ([string]::IsNullOrEmpty($gitDirectory)) {
    $gitDirectory = '.'
}
& git -C $gitDirectory --no-optional-locks rev-parse --is-inside-work-tree 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
    $branch = (& git -C $gitDirectory --no-optional-locks branch --show-current 2>$null | Select-Object -First 1)
    if ([string]::IsNullOrEmpty($branch)) {
        $branch = (& git -C $gitDirectory --no-optional-locks rev-parse --short HEAD 2>$null | Select-Object -First 1)
    }
}

# The reset arrives as epoch seconds or milliseconds, or as an ISO string pwsh 7 has already parsed to DateTime.
function ConvertTo-ResetMoment($rawResetValue) {
    if ($null -eq $rawResetValue) {
        return $null
    }
    if ($rawResetValue -is [datetime]) {
        return [System.DateTimeOffset]$rawResetValue
    }
    if ($rawResetValue -is [System.DateTimeOffset]) {
        return $rawResetValue
    }
    $numericValue = 0.0
    if ([double]::TryParse([string]$rawResetValue, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$numericValue)) {
        $epochSeconds = [long][math]::Floor($numericValue)
        if ($epochSeconds -gt 99999999999) {
            $epochSeconds = [long][math]::Floor($epochSeconds / 1000)
        }
        try {
            return [System.DateTimeOffset]::FromUnixTimeSeconds($epochSeconds).ToLocalTime()
        } catch {
            return $null
        }
    }
    try {
        return [System.DateTimeOffset]::Parse([string]$rawResetValue, [System.Globalization.CultureInfo]::InvariantCulture)
    } catch {
        return $null
    }
}

$escape = [char]27
$branchGlyph = [char]0x2387
$separator = " $escape[38;2;128;128;128m|$escape[0m "
$segments = @()

if (-not [string]::IsNullOrEmpty($branch)) {
    $segments += "$escape[38;2;0;128;128m$branchGlyph $branch$escape[0m"
}

function Format-ModelEffortSuffix($modelName, $effortName) {
    $parts = @()
    if (-not [string]::IsNullOrEmpty([string]$modelName)) {
        $parts += [string]$modelName
    }
    if (-not [string]::IsNullOrEmpty([string]$effortName)) {
        $parts += [string]$effortName
    }
    if ($parts.Count -eq 0) {
        return ''
    }
    return " ($($parts -join ', '))"
}

if ($null -ne $usedPercentage -and "$usedPercentage" -ne '') {
    $roundedContext = [math]::Round([double]$usedPercentage)
    $claudeModelSuffix = Format-ModelEffortSuffix $modelDisplayName $effortLevel
    if ($claudeModelSuffix -ne '') {
        $segments += "$escape[38;2;150;40;150mcontext$claudeModelSuffix`: $roundedContext%$escape[0m"
    } else {
        $segments += "$escape[38;2;150;40;150mcontext $roundedContext%$escape[0m"
    }
}

$currentMoment = [System.DateTimeOffset]::Now
$rateLimitText = ''

function Format-RemainingTime([double]$secondsUntilReset) {
    if ($secondsUntilReset -le 0) {
        return $null
    }
    if ($secondsUntilReset -ge 3600) {
        $wholeHours = [math]::Floor($secondsUntilReset / 3600)
        $leftoverSeconds = $secondsUntilReset - ($wholeHours * 3600)
        if ($leftoverSeconds -gt 0) {
            return "$wholeHours+ h"
        }
        return "$wholeHours h"
    }
    $wholeMinutes = [math]::Floor(($secondsUntilReset + 59) / 60)
    return "$wholeMinutes m"
}

function Format-ResetSuffix($resetMoment, $referenceMoment) {
    if ($null -eq $resetMoment) {
        return ''
    }
    $secondsUntilReset = ($resetMoment - $referenceMoment).TotalSeconds
    if ($secondsUntilReset -ge 86400) {
        $localResetMoment = $resetMoment.ToLocalTime()
        return " (on $($localResetMoment.Day)/$($localResetMoment.Month))"
    }
    $remainingText = Format-RemainingTime $secondsUntilReset
    if ($null -ne $remainingText) {
        return " (in $remainingText)"
    }
    return ''
}

# Codex appends rate_limits events to ~/.codex/sessions/**/rollout-*.jsonl; the last match in a file is the newest.
function Get-CodexUsageFromRollout {
    try {
        $sessionsDirectory = Join-Path $HOME '.codex/sessions'
        if (-not (Test-Path $sessionsDirectory)) {
            return $null
        }
        $recentRollouts = @(Get-ChildItem -Path $sessionsDirectory -Recurse -Filter 'rollout-*.jsonl' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 30)
        if ($recentRollouts.Count -eq 0) {
            return $null
        }
        $newestRollout = $recentRollouts[0]

        $cacheKey = "$($newestRollout.FullName)|$($newestRollout.LastWriteTimeUtc.Ticks)|$($newestRollout.Length)"
        $cachePath = Join-Path $HOME '.codex/statusline-rollout-cache.json'

        $cachedResult = $null
        if (Test-Path $cachePath) {
            try {
                $cachedResult = Get-Content -Path $cachePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
            } catch {
                $cachedResult = $null
            }
        }

        $usedPercent = $null
        $windowMinutes = $null
        $resetAtEpoch = $null
        $secondaryUsedPercent = $null
        $secondaryWindowMinutes = $null
        $secondaryResetAtEpoch = $null
        $codexModel = $null
        $codexEffort = $null

        if ($null -ne $cachedResult -and $cachedResult.cacheKey -eq $cacheKey) {
            $usedPercent = $cachedResult.usedPercent
            $windowMinutes = Get-Field $cachedResult 'windowMinutes'
            $resetAtEpoch = $cachedResult.resetAt
            $secondaryUsedPercent = Get-Field $cachedResult 'secondaryUsedPercent'
            $secondaryWindowMinutes = Get-Field $cachedResult 'secondaryWindowMinutes'
            $secondaryResetAtEpoch = Get-Field $cachedResult 'secondaryResetAt'
            $codexModel = Get-Field $cachedResult 'model'
            $codexEffort = Get-Field $cachedResult 'effort'
        } else {
            $tailText = $null
            $headText = $null
            $primaryPattern = '"primary":\{"used_percent":(\d+(?:\.\d+)?),"window_minutes":(\d+),"resets_at":(\d+)\}'
            $rateLimitMatches = $null
            # A session rejected at the limit logs only "primary":null: walk back to the newest real window.
            foreach ($candidateRollout in $recentRollouts) {
                $candidateTailText = $null
                $candidateHeadText = $null
                try {
                    # Codex keeps the active rollout open for writing; without ReadWrite sharing the open fails.
                    $fileStream = [System.IO.File]::Open($candidateRollout.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete)
                    try {
                        $maxTailBytes = 200KB
                        if ($fileStream.Length -gt $maxTailBytes) {
                            # turn_context (model, effort) is written at turn start: a long turn has it in the head.
                            $headBuffer = New-Object byte[] $maxTailBytes
                            $headBytesRead = $fileStream.Read($headBuffer, 0, $maxTailBytes)
                            $candidateHeadText = [System.Text.Encoding]::UTF8.GetString($headBuffer, 0, $headBytesRead)
                            [void]$fileStream.Seek(-$maxTailBytes, [System.IO.SeekOrigin]::End)
                        }
                        $streamReader = New-Object System.IO.StreamReader($fileStream, [System.Text.Encoding]::UTF8)
                        $candidateTailText = $streamReader.ReadToEnd()
                        $streamReader.Dispose()
                    } finally {
                        $fileStream.Dispose()
                    }
                } catch {
                    continue
                }

                if ([string]::IsNullOrEmpty($candidateTailText)) {
                    continue
                }
                $candidateMatches = [regex]::Matches($candidateTailText, $primaryPattern)
                if ($candidateMatches.Count -gt 0) {
                    $rateLimitMatches = $candidateMatches
                    $tailText = $candidateTailText
                    $headText = $candidateHeadText
                    break
                }
            }

            if ($null -eq $rateLimitMatches) {
                return $null
            }

            # In a rate_limits event "primary" is the 5-hour window and "secondary" the weekly one.
            $lastMatch = $rateLimitMatches[$rateLimitMatches.Count - 1]
            $usedPercent = [double]$lastMatch.Groups[1].Value
            $windowMinutes = [double]$lastMatch.Groups[2].Value
            $resetAtEpoch = [double]$lastMatch.Groups[3].Value

            $secondaryPattern = '"secondary":\{"used_percent":(\d+(?:\.\d+)?),"window_minutes":(\d+),"resets_at":(\d+)\}'
            $secondaryMatches = [regex]::Matches($tailText, $secondaryPattern)
            if ($secondaryMatches.Count -gt 0) {
                $lastSecondaryMatch = $secondaryMatches[$secondaryMatches.Count - 1]
                $secondaryUsedPercent = [double]$lastSecondaryMatch.Groups[1].Value
                $secondaryWindowMinutes = [double]$lastSecondaryMatch.Groups[2].Value
                $secondaryResetAtEpoch = [double]$lastSecondaryMatch.Groups[3].Value
            }

            # The quote before "effort" keeps the pattern from matching the nested "reasoning_effort" key.
            $turnContextPattern = '"type":"turn_context".*?"model":"([^"]+)".*?"effort":"([^"]+)"'
            foreach ($searchText in @($tailText, $headText)) {
                if ([string]::IsNullOrEmpty($searchText)) {
                    continue
                }
                $turnContextMatches = [regex]::Matches($searchText, $turnContextPattern)
                if ($turnContextMatches.Count -gt 0) {
                    $lastTurnContext = $turnContextMatches[$turnContextMatches.Count - 1]
                    $codexModel = $lastTurnContext.Groups[1].Value
                    $codexEffort = $lastTurnContext.Groups[2].Value
                    break
                }
            }

            try {
                [PSCustomObject]@{
                    cacheKey               = $cacheKey
                    usedPercent            = $usedPercent
                    windowMinutes          = $windowMinutes
                    resetAt                = $resetAtEpoch
                    secondaryUsedPercent   = $secondaryUsedPercent
                    secondaryWindowMinutes = $secondaryWindowMinutes
                    secondaryResetAt       = $secondaryResetAtEpoch
                    model                  = $codexModel
                    effort                 = $codexEffort
                } | ConvertTo-Json -Compress | Set-Content -Path $cachePath -Encoding UTF8 -ErrorAction Stop
            } catch {
                # The cache only saves a re-read; a failed write must not cost the status line.
            }
        }

        if ($null -eq $usedPercent) {
            return $null
        }

        return [PSCustomObject]@{
            usedPercent            = $usedPercent
            windowMinutes          = $windowMinutes
            resetAt                = $resetAtEpoch
            secondaryUsedPercent   = $secondaryUsedPercent
            secondaryWindowMinutes = $secondaryWindowMinutes
            secondaryResetAt       = $secondaryResetAtEpoch
            model                  = $codexModel
            effort                 = $codexEffort
            observedAt             = ([System.DateTimeOffset]$newestRollout.LastWriteTimeUtc).ToUnixTimeSeconds()
        }
    } catch {
        return $null
    }
}

# Codex's debug-log sqlite has no ordering across pages, so this scrape can return an old snapshot: last resort.
function Get-CodexUsageFromSqliteScrape {
    try {
        $codexDirectory = Join-Path $HOME '.codex'
        if (-not (Test-Path $codexDirectory)) {
            return $null
        }
        $logFiles = Get-ChildItem -Path $codexDirectory -Filter 'logs_*.sqlite*' -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^logs_\d+\.sqlite(-wal)?$' }
        if (-not $logFiles -or $logFiles.Count -eq 0) {
            return $null
        }

        $cacheKey = (($logFiles | Sort-Object FullName | ForEach-Object {
            "$($_.FullName)|$($_.LastWriteTimeUtc.Ticks)|$($_.Length)"
        }) -join ';')
        $cachePath = Join-Path $codexDirectory 'statusline-sqlite-cache.json'

        $cachedResult = $null
        if (Test-Path $cachePath) {
            try {
                $cachedResult = Get-Content -Path $cachePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
            } catch {
                $cachedResult = $null
            }
        }

        $usedPercent = $null
        $windowMinutes = $null
        $resetAtEpoch = $null
        $observedAtEpoch = $null

        if ($null -ne $cachedResult -and $cachedResult.cacheKey -eq $cacheKey) {
            $usedPercent = $cachedResult.usedPercent
            $windowMinutes = Get-Field $cachedResult 'windowMinutes'
            $resetAtEpoch = $cachedResult.resetAt
            $observedAtEpoch = Get-Field $cachedResult 'observedAt'
        } else {
            $bestObservedAt = $null
            $primaryPattern = '"primary":\{"used_percent":(\d+(?:\.\d+)?),"window_minutes":(\d+),"reset_after_seconds":(\d+(?:\.\d+)?),"reset_at":(\d+)\}'

            foreach ($logFile in $logFiles) {
                $fileText = $null
                try {
                    # Codex keeps these sqlite files open for writing; ReadAllText throws a sharing violation.
                    $fileStream = [System.IO.File]::Open($logFile.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete)
                    try {
                        $streamReader = New-Object System.IO.StreamReader($fileStream, [System.Text.Encoding]::GetEncoding('ISO-8859-1'))
                        $fileText = $streamReader.ReadToEnd()
                        $streamReader.Dispose()
                    } finally {
                        $fileStream.Dispose()
                    }
                } catch {
                    continue
                }
                if ([string]::IsNullOrEmpty($fileText)) {
                    continue
                }
                $rateLimitMatches = [regex]::Matches($fileText, $primaryPattern)
                foreach ($rateLimitMatch in $rateLimitMatches) {
                    $matchUsedPercent = [double]$rateLimitMatch.Groups[1].Value
                    $matchResetAfterSeconds = [double]$rateLimitMatch.Groups[3].Value
                    $matchResetAt = [double]$rateLimitMatch.Groups[4].Value
                    $matchObservedAt = $matchResetAt - $matchResetAfterSeconds
                    if ($null -eq $bestObservedAt -or $matchObservedAt -gt $bestObservedAt) {
                        $bestObservedAt = $matchObservedAt
                        $usedPercent = $matchUsedPercent
                        $windowMinutes = [double]$rateLimitMatch.Groups[2].Value
                        $resetAtEpoch = $matchResetAt
                    }
                }
            }

            if ($null -eq $usedPercent) {
                return $null
            }

            $observedAtEpoch = $bestObservedAt

            try {
                [PSCustomObject]@{
                    cacheKey      = $cacheKey
                    usedPercent   = $usedPercent
                    windowMinutes = $windowMinutes
                    resetAt       = $resetAtEpoch
                    observedAt    = $observedAtEpoch
                } | ConvertTo-Json -Compress | Set-Content -Path $cachePath -Encoding UTF8 -ErrorAction Stop
            } catch {
                # The cache only saves a re-read; a failed write must not cost the status line.
            }
        }

        if ($null -eq $usedPercent) {
            return $null
        }

        return [PSCustomObject]@{
            usedPercent   = $usedPercent
            windowMinutes = $windowMinutes
            resetAt       = $resetAtEpoch
            observedAt    = $observedAtEpoch
        }
    } catch {
        return $null
    }
}

# Codex plans differ: most send a 5-hour primary and a weekly secondary, some one monthly (43200 min) primary.
function Get-CodexWindowLabel($windowMinutesValue, $defaultLabel) {
    if ($null -eq $windowMinutesValue -or "$windowMinutesValue" -eq '') {
        return $defaultLabel
    }
    $windowMinutesNumber = [double]$windowMinutesValue
    if ($windowMinutesNumber -le 360) {
        return 'daily'
    }
    if ($windowMinutesNumber -ge 40000) {
        return 'monthly'
    }
    return 'weekly'
}

# The last Codex event goes stale after a quiet window, so a passed reset is rolled forward by whole windows.
function Format-CodexResetSuffix($resetEpoch, $windowMinutesValue) {
    if ($null -eq $resetEpoch -or "$resetEpoch" -eq '') {
        return ''
    }
    try {
        $resetMoment = [System.DateTimeOffset]::FromUnixTimeSeconds([long][double]$resetEpoch).ToLocalTime()
        $referenceMoment = [System.DateTimeOffset]::Now
        $secondsUntilReset = ($resetMoment - $referenceMoment).TotalSeconds

        if ($secondsUntilReset -le 0 -and $null -ne $windowMinutesValue -and [double]$windowMinutesValue -gt 0) {
            $windowSeconds = [double]$windowMinutesValue * 60
            $periodsElapsed = [math]::Ceiling((-$secondsUntilReset) / $windowSeconds)
            $resetMoment = $resetMoment.AddSeconds($periodsElapsed * $windowSeconds)
        }

        return Format-ResetSuffix $resetMoment $referenceMoment
    } catch {
        # A reset that cannot be formatted is left out; the percentage is still shown.
        return ''
    }
}

# Only top-level keys count: a [profile] section further down does not change the default codex runs with.
function Get-CodexConfigModel {
    try {
        $configPath = Join-Path $HOME '.codex/config.toml'
        if (-not (Test-Path $configPath)) {
            return $null
        }
        $configText = Get-Content -Path $configPath -Raw -ErrorAction Stop
        $topLevelText = $configText
        $firstSectionHeader = [regex]::Match($configText, '(?m)^\s*\[')
        if ($firstSectionHeader.Success) {
            $topLevelText = $configText.Substring(0, $firstSectionHeader.Index)
        }
        $modelMatch = [regex]::Match($topLevelText, '(?m)^\s*model\s*=\s*"([^"]+)"')
        if (-not $modelMatch.Success) {
            return $null
        }
        $effortMatch = [regex]::Match($topLevelText, '(?m)^\s*model_reasoning_effort\s*=\s*"([^"]+)"')
        $effortValue = $null
        if ($effortMatch.Success) {
            $effortValue = $effortMatch.Groups[1].Value
        }
        return [PSCustomObject]@{
            model  = $modelMatch.Groups[1].Value
            effort = $effortValue
        }
    } catch {
        return $null
    }
}

function Get-CodexUsageSegment {
    $usage = Get-CodexUsageFromRollout
    if ($null -eq $usage) {
        $usage = Get-CodexUsageFromSqliteScrape
    }
    if ($null -eq $usage) {
        return $null
    }

    $primaryUsedPercentValue = Get-Field $usage 'usedPercent'
    $secondaryUsedPercentValue = Get-Field $usage 'secondaryUsedPercent'
    $primaryResetEpoch = Get-Field $usage 'resetAt'
    $secondaryResetEpoch = Get-Field $usage 'secondaryResetAt'
    $nowEpoch = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    # A window whose reset moment has passed has rolled over since the last Codex event, so its usage is 0 again.
    if ($null -ne $primaryResetEpoch -and "$primaryResetEpoch" -ne '' -and [double]$primaryResetEpoch -le $nowEpoch) {
        $primaryUsedPercentValue = 0
    }
    if ($null -ne $secondaryResetEpoch -and "$secondaryResetEpoch" -ne '' -and [double]$secondaryResetEpoch -le $nowEpoch) {
        $secondaryUsedPercentValue = 0
    }
    $hasPrimary = ($null -ne $primaryUsedPercentValue -and "$primaryUsedPercentValue" -ne '')
    $hasSecondary = ($null -ne $secondaryUsedPercentValue -and "$secondaryUsedPercentValue" -ne '')
    if (-not $hasPrimary -and -not $hasSecondary) {
        return $null
    }

    # config.toml wins over the rollout, which may come from a run pinned to another model with -m.
    $codexConfigModel = Get-CodexConfigModel
    $codexModelName = Get-Field $codexConfigModel 'model'
    $codexEffortName = Get-Field $codexConfigModel 'effort'
    if ([string]::IsNullOrEmpty([string]$codexModelName)) {
        $codexModelName = Get-Field $usage 'model'
        $codexEffortName = Get-Field $usage 'effort'
    }

    if (-not [string]::IsNullOrEmpty([string]$codexModelName)) {
        $versionPrefixMatch = [regex]::Match([string]$codexModelName, '^[a-z]+(?:-[a-z]+)*-\d+(?:\.\d+)?')
        if ($versionPrefixMatch.Success) {
            $codexModelName = $versionPrefixMatch.Value
        }
    }
    $codexModelSuffix = Format-ModelEffortSuffix $codexModelName $codexEffortName

    $codexUsageText = "codex$codexModelSuffix$escape[0m$escape[38;2;184;134;11m"
    if ($hasPrimary) {
        $primaryWindowMinutes = Get-Field $usage 'windowMinutes'
        $codexUsageText += " $(Get-CodexWindowLabel $primaryWindowMinutes 'daily'): $([math]::Round([double]$primaryUsedPercentValue))%"
        $codexUsageText += Format-CodexResetSuffix $primaryResetEpoch $primaryWindowMinutes
    }
    if ($hasSecondary) {
        $secondaryWindowMinutes = Get-Field $usage 'secondaryWindowMinutes'
        $codexUsageText += " $(Get-CodexWindowLabel $secondaryWindowMinutes 'weekly'): $([math]::Round([double]$secondaryUsedPercentValue))%"
        $codexUsageText += Format-CodexResetSuffix $secondaryResetEpoch $secondaryWindowMinutes
    }

    return $codexUsageText
}

if ($null -ne $fiveHourUsage -and "$fiveHourUsage" -ne '') {
    $rateLimitText = "daily: $([math]::Round([double]$fiveHourUsage))%"
    $fiveHourResetMoment = ConvertTo-ResetMoment $fiveHourReset
    if ($null -ne $fiveHourResetMoment) {
        $rateLimitText += Format-ResetSuffix $fiveHourResetMoment $currentMoment
    }
}

if ($null -ne $sevenDayUsage -and "$sevenDayUsage" -ne '') {
    $weeklyText = "weekly: $([math]::Round([double]$sevenDayUsage))%"
    $sevenDayResetMoment = ConvertTo-ResetMoment $sevenDayReset
    if ($null -ne $sevenDayResetMoment) {
        $weeklyText += Format-ResetSuffix $sevenDayResetMoment $currentMoment
    }
    if ($rateLimitText -ne '') {
        $rateLimitText = "$rateLimitText $weeklyText"
    } else {
        $rateLimitText = $weeklyText
    }
}

if ($rateLimitText -ne '') {
    $segments += "$escape[38;2;184;134;11m$rateLimitText$escape[0m"
}

$codexUsageText = Get-CodexUsageSegment
if (-not [string]::IsNullOrEmpty($codexUsageText)) {
    $segments += "$escape[38;2;150;40;150m$codexUsageText$escape[0m"
}

if (-not [string]::IsNullOrEmpty([string]$claudeVersion)) {
    $segments += "$escape[38;2;128;128;128mv$claudeVersion$escape[0m"
}

$output = $segments -join $separator

# Claude Code exports COLUMNS and adds four columns of spacing itself: padding to the full width cuts the line off.
$visibleOutput = [regex]::Replace($output, "$escape\[[0-9;]*m", '')
$terminalWidth = 0
if (-not [int]::TryParse([string]$env:COLUMNS, [ref]$terminalWidth)) {
    $terminalWidth = 0
}
$availableWidth = $terminalWidth - 4
if ($availableWidth -gt $visibleOutput.Length) {
    $output = (' ' * ($availableWidth - $visibleOutput.Length)) + $output
}

[Console]::Out.Write($output.Replace("`n", '').Replace("`r", ''))
