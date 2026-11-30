# AI-generated helper script. Review before use.
[CmdletBinding()]
param(
    [ValidateSet('status', 'push-all', 'push', 'restart', 'logs', 'watch', 'clear')]
    [string]$Action = 'status',
    [string[]]$Path = @(),
    [string]$Device = '',
    [string]$Package = 'org.mixxx',
    [string]$RemoteRoot = '',
    [string[]]$WatchPath = @('res/qml'),
    [int]$IntervalMs = 700,
    [int]$Lines = 200,
    [string]$Filter = '',
    [switch]$IncludeTranslations,
    [switch]$Clean,
    [switch]$NoRestart
)

$ErrorActionPreference = 'Stop'

$script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$script:ResDir = Join-Path $script:RepoRoot 'res'
$script:StageDir = Join-Path $script:RepoRoot 'build\android-live\dev-res'
$script:Device = $Device
$script:Package = $Package
if ($RemoteRoot) {
    $script:RemoteRoot = $RemoteRoot.TrimEnd('/')
} else {
    $script:RemoteRoot = "/sdcard/Android/data/$Package/files/dev-res"
}
$script:WatchPath = $WatchPath
$script:IntervalMs = $IntervalMs
$script:Lines = $Lines
$script:Filter = $Filter
$script:IncludeTranslations = $IncludeTranslations
$script:Clean = $Clean
$script:NoRestart = $NoRestart

function Invoke-Adb {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments,
        [switch]$AllowFailure,
        [switch]$Quiet
    )

    $adbArgs = @()
    if ($script:Device) {
        $adbArgs += @('-s', $script:Device)
    }
    $adbArgs += $Arguments

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $output = & adb @adbArgs 2>&1
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousErrorAction

    if ($exitCode -ne 0 -and -not $AllowFailure) {
        throw "adb $($Arguments -join ' ') failed with exit code ${exitCode}:`n$($output -join "`n")"
    }
    if (-not $Quiet) {
        $output | ForEach-Object { Write-Host $_ }
    }
    return $output
}

function Assert-Adb {
    if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
        throw 'adb was not found in PATH. Install Android platform-tools or add adb to PATH.'
    }

    $devices = & adb devices
    $deviceLines = @($devices | Select-Object -Skip 1 | Where-Object { $_ -match '\sdevice$' })
    if ($deviceLines.Count -eq 0) {
        throw 'No adb device is connected. Check wireless debugging and run "adb devices".'
    }
    if (-not $script:Device) {
        if ($deviceLines.Count -gt 1) {
            throw 'Multiple adb devices are connected. Pass -Device <serial>.'
        }
        $script:Device = ($deviceLines[0] -split '\s+')[0]
    }

    $state = (& adb -s $script:Device get-state 2>&1) -join ''
    if ($state -ne 'device') {
        throw "Device $($script:Device) is not ready: $state"
    }
}

function Test-RemoteFile {
    param([string]$RemoteFile)

    $output = Invoke-Adb -Arguments @('shell', 'ls', $RemoteFile) -Quiet -AllowFailure
    return -not (($output -join ' ') -match 'No such file|not found')
}

function Get-RelativeToRes {
    param([string]$FullPath)

    $resRoot = [System.IO.Path]::GetFullPath($script:ResDir).TrimEnd('\')
    $full = [System.IO.Path]::GetFullPath($FullPath)
    if (-not $full.StartsWith($resRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Path is not inside res/: $FullPath"
    }
    return ($full.Substring($resRoot.Length + 1) -replace '\\', '/')
}

function Get-TargetRelative {
    param([string]$RelativePath)

    return ($RelativePath -replace '(^|/)\+android/', '$1')
}

function Get-OverrideRelative {
    param([string]$TargetRelative)

    $slash = $TargetRelative.LastIndexOf('/')
    if ($slash -lt 0) {
        return "+android/$TargetRelative"
    }
    return $TargetRelative.Substring(0, $slash + 1) + '+android/' + $TargetRelative.Substring($slash + 1)
}

function Resolve-EffectiveSource {
    param([string]$TargetRelative)

    $overrideRel = Get-OverrideRelative $TargetRelative
    $overrideFull = Join-Path $script:ResDir ($overrideRel -replace '/', '\')
    if (Test-Path -LiteralPath $overrideFull -PathType Leaf) {
        return $overrideFull
    }
    $baseFull = Join-Path $script:ResDir ($TargetRelative -replace '/', '\')
    if (Test-Path -LiteralPath $baseFull -PathType Leaf) {
        return $baseFull
    }
    return $null
}

function Push-RemoteFile {
    param(
        [string]$TargetRelative,
        [string]$SourceFull
    )

    $lastSlash = $TargetRelative.LastIndexOf('/')
    if ($lastSlash -ge 0) {
        $remoteDir = "$($script:RemoteRoot)/" + $TargetRelative.Substring(0, $lastSlash)
        Invoke-Adb -Arguments @('shell', 'mkdir', '-p', $remoteDir) -Quiet | Out-Null
    }
    $remoteFile = "$($script:RemoteRoot)/$TargetRelative"
    Invoke-Adb -Arguments @('push', $SourceFull, $remoteFile) -Quiet | Out-Null
    Write-Host ("  {0}" -f $TargetRelative)
}

function Remove-RemoteFile {
    param([string]$TargetRelative)

    $remoteFile = "$($script:RemoteRoot)/$TargetRelative"
    Invoke-Adb -Arguments @('shell', 'rm', '-f', $remoteFile) -Quiet -AllowFailure | Out-Null
    Write-Host ("  removed {0}" -f $TargetRelative) -ForegroundColor DarkYellow
}

function Push-Targets {
    param([string[]]$Targets)

    $seen = @{}
    foreach ($target in $Targets) {
        if ($seen.ContainsKey($target)) {
            continue
        }
        $seen[$target] = $true
        $source = Resolve-EffectiveSource $target
        if ($source) {
            Push-RemoteFile -TargetRelative $target -SourceFull $source
        } else {
            Remove-RemoteFile -TargetRelative $target
        }
    }
}

function Get-TargetsFromPaths {
    param([string[]]$Paths)

    $targets = @()
    foreach ($p in $Paths) {
        $full = $p
        if (-not [System.IO.Path]::IsPathRooted($full)) {
            $full = Join-Path $script:RepoRoot $p
        }
        $full = [System.IO.Path]::GetFullPath($full)
        if (-not (Test-Path -LiteralPath $full)) {
            $rel = Get-RelativeToRes $full
            $targets += Get-TargetRelative $rel
            continue
        }
        $item = Get-Item -LiteralPath $full
        if ($item.PSIsContainer) {
            $files = Get-ChildItem -LiteralPath $full -Recurse -File -Force -ErrorAction SilentlyContinue
            foreach ($file in $files) {
                $rel = Get-RelativeToRes $file.FullName
                $targets += Get-TargetRelative $rel
            }
        } else {
            $rel = Get-RelativeToRes $full
            $targets += Get-TargetRelative $rel
        }
    }
    return $targets
}

function Get-EffectiveMap {
    param([string[]]$Roots)

    $map = @{}
    foreach ($root in $Roots) {
        $rootFull = $root
        if (-not [System.IO.Path]::IsPathRooted($rootFull)) {
            $rootFull = Join-Path $script:RepoRoot $rootFull
        }
        if (-not (Test-Path -LiteralPath $rootFull)) {
            continue
        }
        $files = Get-ChildItem -LiteralPath $rootFull -Recurse -File -Force -ErrorAction SilentlyContinue
        foreach ($file in $files) {
            $rel = Get-RelativeToRes $file.FullName
            $target = Get-TargetRelative $rel
            $source = Resolve-EffectiveSource $target
            if (-not $source) {
                continue
            }
            $info = Get-Item -LiteralPath $source -ErrorAction SilentlyContinue
            if (-not $info) {
                continue
            }
            $map[$target] = [pscustomobject]@{
                Source = $source
                Length = $info.Length
                Ticks  = $info.LastWriteTimeUtc.Ticks
            }
        }
    }
    return $map
}

function Sync-EffectiveMaps {
    param(
        $Previous,
        $Current
    )

    foreach ($target in $Current.Keys) {
        $c = $Current[$target]
        if (-not $Previous.ContainsKey($target)) {
            Push-RemoteFile -TargetRelative $target -SourceFull $c.Source
            continue
        }
        $p = $Previous[$target]
        if ($p.Source -ne $c.Source -or $p.Length -ne $c.Length -or $p.Ticks -ne $c.Ticks) {
            Push-RemoteFile -TargetRelative $target -SourceFull $c.Source
        }
    }
    foreach ($target in $Previous.Keys) {
        if (-not $Current.ContainsKey($target)) {
            Remove-RemoteFile -TargetRelative $target
        }
    }
}

function Invoke-Status {
    Assert-Adb

    $model = (Invoke-Adb -Arguments @('shell', 'getprop', 'ro.product.model') -Quiet) -join ''
    $release = (Invoke-Adb -Arguments @('shell', 'getprop', 'ro.build.version.release') -Quiet) -join ''
    Write-Host "Device: $model (Android $release) [$($script:Device)]"

    $packageInfo = Invoke-Adb -Arguments @('shell', 'dumpsys', 'package', $script:Package) -Quiet -AllowFailure
    $versionLine = $packageInfo | Select-String 'versionName='
    if ($versionLine) {
        Write-Host "Package: $($script:Package) $($versionLine.Line.Trim())"
    } else {
        Write-Host "Package: $($script:Package) (not installed?)"
    }

    $du = Invoke-Adb -Arguments @('shell', 'du', '-sh', $script:RemoteRoot) -Quiet -AllowFailure
    if ($du -and (($du -join ' ') -notmatch 'No such file|not found')) {
        Write-Host "Dev resources: $($du -join ' ')"
    } else {
        Write-Host "Dev resources: missing ($($script:RemoteRoot))"
    }

    $log = Invoke-Adb -Arguments @('logcat', '-d', '-v', 'brief') -Quiet -AllowFailure
    $resourceLine = $log | Select-String 'Loading resources from' | Select-Object -Last 1
    if ($resourceLine) {
        Write-Host "Last resource path: $($resourceLine.Line.Trim())"
    } else {
        Write-Host 'Last resource path: no log entry in the current buffer'
    }
}

function Invoke-PushAll {
    Assert-Adb
    if (-not (Get-Command robocopy -ErrorAction SilentlyContinue)) {
        throw 'robocopy was not found. This script must run on Windows.'
    }

    Write-Host 'Staging resources...'
    if (-not (Test-Path -LiteralPath $script:StageDir)) {
        New-Item -ItemType Directory -Path $script:StageDir -Force | Out-Null
    }

    $excludeNames = @('osx', 'linux')
    if (-not $script:IncludeTranslations) {
        $excludeNames += 'translations'
    }

    $robocopyArgs = @(
        $script:ResDir,
        $script:StageDir,
        '/MIR',
        '/NFL',
        '/NDL',
        '/NJH',
        '/NJS',
        '/NP',
        '/R:1',
        '/W:1'
    )
    foreach ($name in $excludeNames) {
        $robocopyArgs += '/XD'
        $robocopyArgs += (Join-Path $script:ResDir $name)
    }

    & robocopy @robocopyArgs | Out-Null
    $robocopyExitCode = $LASTEXITCODE
    if ($robocopyExitCode -ge 8) {
        throw "robocopy failed with exit code $robocopyExitCode"
    }
    foreach ($name in $excludeNames) {
        $excludedPath = Join-Path $script:StageDir $name
        if (Test-Path -LiteralPath $excludedPath) {
            Remove-Item -LiteralPath $excludedPath -Recurse -Force
        }
    }

    $overrides = @(Get-ChildItem -LiteralPath $script:StageDir -Recurse -File -Force |
            Where-Object { $_.FullName -match '\\\+android\\' })
    foreach ($file in $overrides) {
        $target = $file.FullName -replace '\\\+android\\', '\'
        $targetDir = [System.IO.Path]::GetDirectoryName($target)
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $file.FullName -Destination $target -Force
    }
    Get-ChildItem -LiteralPath $script:StageDir -Recurse -Directory -Force |
        Where-Object { $_.Name -eq '+android' } |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

    $totalBytes = (Get-ChildItem -LiteralPath $script:StageDir -Recurse -File -Force |
            Measure-Object -Property Length -Sum).Sum
    Write-Host ("Staged {0:N1} MB, applied {1} Android overrides." -f ($totalBytes / 1MB), $overrides.Count)

    if ($script:Clean) {
        Write-Host "Removing $($script:RemoteRoot) ..."
        Invoke-Adb -Arguments @('shell', 'rm', '-rf', $script:RemoteRoot) -Quiet -AllowFailure | Out-Null
    }
    Invoke-Adb -Arguments @('shell', 'mkdir', '-p', $script:RemoteRoot) -Quiet | Out-Null

    Write-Host "Pushing to $($script:RemoteRoot) ..."
    try {
        Invoke-Adb -Arguments @('push', '--sync', (Join-Path $script:StageDir '.'), ($script:RemoteRoot + '/')) -Quiet | Out-Null
    } catch {
        Write-Host 'adb push --sync failed, retrying without --sync...'
        Invoke-Adb -Arguments @('push', (Join-Path $script:StageDir '.'), ($script:RemoteRoot + '/')) -Quiet | Out-Null
    }
    Write-Host 'Done.'

    if (-not $script:NoRestart) {
        Invoke-Restart
    }
}

function Invoke-Push {
    Assert-Adb
    if (-not $script:Path -or $script:Path.Count -eq 0) {
        throw 'Pass one or more paths with -Path, for example: -Action push -Path res/qml/main.qml'
    }
    if (-not (Test-RemoteFile "$($script:RemoteRoot)/qml/main.qml")) {
        throw 'The remote resource tree is not ready. Run -Action push-all first.'
    }
    Write-Host 'Files with a +android override are pushed from the override.'
    $targets = Get-TargetsFromPaths -Paths $script:Path
    if ($targets.Count -eq 0) {
        Write-Host 'No files matched.'
        return
    }
    Write-Host ("Pushing {0} file(s)..." -f $targets.Count)
    Push-Targets -Targets $targets
}

function Invoke-Restart {
    Assert-Adb
    Write-Host "Restarting $($script:Package) ..."
    Invoke-Adb -Arguments @('shell', 'am', 'force-stop', $script:Package) -Quiet -AllowFailure | Out-Null
    Invoke-Adb -Arguments @('logcat', '-c') -Quiet -AllowFailure | Out-Null
    Invoke-Adb -Arguments @('shell', 'am', 'start', '-n', "$($script:Package)/.MainActivity") -Quiet | Out-Null
    Start-Sleep -Seconds 3

    $log = Invoke-Adb -Arguments @('logcat', '-d', '-v', 'time') -Quiet -AllowFailure
    $interesting = $log | Select-String -Pattern 'Loading resources from|qml_auto_reload|Failed to load QML|qml:|QQmlApplicationEngine'
    if ($interesting) {
        $interesting | Select-Object -Last 20 | ForEach-Object { Write-Host $_.Line }
    } else {
        Write-Host 'No resource/QML log lines yet. Run -Action logs.'
    }
}

function Invoke-Logs {
    Assert-Adb
    $appPid = (Invoke-Adb -Arguments @('shell', 'pidof', $script:Package) -Quiet -AllowFailure) -join ''
    if ($appPid -match '^\d+') {
        $log = Invoke-Adb -Arguments @('logcat', '-d', "--pid=$appPid", '-v', 'time') -Quiet -AllowFailure
    } else {
        Write-Host 'App is not running; showing the full log buffer.'
        $log = Invoke-Adb -Arguments @('logcat', '-d', '-v', 'time') -Quiet -AllowFailure
    }
    if ($script:Filter) {
        $log = $log | Select-String -Pattern $script:Filter | ForEach-Object { $_.Line }
    }
    $log | Select-Object -Last $script:Lines | ForEach-Object { Write-Host $_ }
}

function Invoke-Watch {
    Assert-Adb

    $roots = @()
    foreach ($p in $script:WatchPath) {
        if ([System.IO.Path]::IsPathRooted($p)) {
            $roots += $p
        } else {
            $roots += (Join-Path $script:RepoRoot $p)
        }
    }

    Write-Host 'Watching for changes. Press Ctrl+C to stop.'
    $previous = Get-EffectiveMap -Roots $roots
    Write-Host ("Tracking {0} target files." -f $previous.Count)

    while ($true) {
        Start-Sleep -Milliseconds $script:IntervalMs
        $current = Get-EffectiveMap -Roots $roots
        Sync-EffectiveMaps -Previous $previous -Current $current
        $previous = $current
    }
}

function Invoke-Clear {
    Assert-Adb
    Write-Host "Removing $($script:RemoteRoot) ..."
    Invoke-Adb -Arguments @('shell', 'rm', '-rf', $script:RemoteRoot) -Quiet | Out-Null
    Write-Host 'Done. The app uses assets:/ on the next start.'
    if (-not $script:NoRestart) {
        Invoke-Restart
    }
}

switch ($Action) {
    'status' { Invoke-Status }
    'push-all' { Invoke-PushAll }
    'push' { Invoke-Push }
    'restart' { Invoke-Restart }
    'logs' { Invoke-Logs }
    'watch' { Invoke-Watch }
    'clear' { Invoke-Clear }
}
# End of AI-generated helper script.
