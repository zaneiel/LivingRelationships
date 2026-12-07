Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$payloadPaths = [ordered]@{
    'LivingRelationships.archive' = 'archive\pc\mod\LivingRelationships.archive'
    'LivingRelationships.reds' = 'r6\scripts\LivingRelationships\LivingRelationships.reds'
}
$statePath = Join-Path $PSScriptRoot '.deploy'
$receiptPath = Join-Path $statePath 'receipt.json'

function Find-Game {
    $matchesOnDrive = @(Get-ChildItem -LiteralPath 'D:\' -Directory | ForEach-Object {
        $manifest = Join-Path $_.FullName 'steamapps\appmanifest_1091500.acf'
        if (!(Test-Path -LiteralPath $manifest -PathType Leaf)) { return }
        $acf = Get-Content -LiteralPath $manifest -Raw
        if ($acf -notmatch '"appid"\s+"1091500"' -or
            $acf -notmatch '"installdir"\s+"([^"\\/:]+)"') { return }
        $installName = $Matches[1]
        if ($installName -in '.', '..') { return }
        $root = Join-Path $_.FullName "steamapps\common\$installName"
        $exe = Join-Path $root 'bin\x64\Cyberpunk2077.exe'
        if (!(Test-Path -LiteralPath $exe -PathType Leaf)) { return }
        if ($acf -notmatch '"buildid"\s+"(\d+)"') { return }
        [pscustomobject]@{
            Root = (Resolve-Path -LiteralPath $root).Path
            Build = $Matches[1]
            Version = (Get-Item -LiteralPath $exe).VersionInfo.FileVersion
        }
    })
    if ($matchesOnDrive.Count -ne 1) {
        throw 'Expected one verified Cyberpunk 2077 Steam installation in a library on D:.'
    }
    $matchesOnDrive[0]
}

function Assert-GameClosed {
    if (Get-Process -Name Cyberpunk2077 -ErrorAction SilentlyContinue) {
        throw 'Close Cyberpunk 2077 before deployment or rollback.'
    }
}

function Get-CheckedGamePath($Root, $Relative) {
    if ($Relative -notmatch '^[a-zA-Z0-9_. -]+(\\[a-zA-Z0-9_. -]+)+$') {
        throw "Invalid game-relative path $Relative"
    }
    $path = $Root
    foreach ($part in $Relative.Split('\')) {
        if ($part -in '.', '..' -or $part.TrimEnd(' ', '.') -ne $part) {
            throw "Invalid path component $part"
        }
        $path = Join-Path $path $part
        if (Test-Path -LiteralPath $path) {
            $item = Get-Item -LiteralPath $path -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Refusing to write through a reparse point at $path"
            }
        }
    }
    $path
}

function Get-Sha256($Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Open-DeploymentLock {
    [IO.Directory]::CreateDirectory($statePath) | Out-Null
    [IO.File]::Open((Join-Path $statePath 'lock'), 'OpenOrCreate', 'ReadWrite', 'None')
}
