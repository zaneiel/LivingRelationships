. "$PSScriptRoot\Deployment.Common.ps1"

Assert-GameClosed
$game = Find-Game
$dist = Join-Path $PSScriptRoot 'dist'
$manifestPath = Join-Path $dist 'release.json'
if (!(Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    throw 'No verified release manifest at dist\release.json. Deployment has stopped.'
}
$release = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
if ($release.steamBuild -ne $game.Build -or $release.fileVersion -ne $game.Version) {
    throw "Release does not target installed Steam build $($game.Build) ($($game.Version))."
}
$files = foreach ($name in $payloadPaths.Keys) {
    $payload = Join-Path $dist $name
    $hash = $release.hashes.PSObject.Properties[$name].Value
    if ($hash -notmatch '^[0-9A-Fa-f]{64}$' -or
        !(Test-Path -LiteralPath $payload -PathType Leaf) -or
        (Get-Sha256 $payload) -ne $hash) {
        throw "The release file $name is missing or its hash is invalid."
    }
    $relative = $payloadPaths[$name]
    [pscustomobject]@{
        Source = $payload
        Relative = $relative
        Target = Get-CheckedGamePath $game.Root $relative
        Sha256 = $hash
    }
}
foreach ($dependency in $release.dependencies) {
    $path = Get-CheckedGamePath $game.Root $dependency.path
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -or
        (Get-Sha256 $path) -ne $dependency.sha256) {
        throw "Missing or incompatible dependency $($dependency.path)"
    }
}

$lock = Open-DeploymentLock
try {
    if ((Test-Path -LiteralPath $receiptPath) -or @($files | Where-Object {
        Test-Path -LiteralPath $_.Target
    }).Count -gt 0) {
        throw 'A deployment receipt or target file already exists. Review or roll back before deploying.'
    }
    $saveRoot = Join-Path $env:USERPROFILE 'Saved Games\CD Projekt Red\Cyberpunk 2077'
    if (!(Test-Path -LiteralPath $saveRoot -PathType Container)) {
        throw "Save directory not found at $saveRoot"
    }
    $saveRoot = (Resolve-Path -LiteralPath $saveRoot).Path
    $backup = Join-Path $statePath ('saves-' + [guid]::NewGuid())
    $saves = @(Get-ChildItem -LiteralPath $saveRoot -File -Recurse -Force)
    if (!$saves.Count) { throw 'No save files were found to back up.' }
    foreach ($save in $saves) {
        $copy = Join-Path $backup $save.FullName.Substring($saveRoot.Length + 1)
        [IO.Directory]::CreateDirectory((Split-Path -Parent $copy)) | Out-Null
        [IO.File]::Copy($save.FullName, $copy, $false)
        if ((Get-Sha256 $save.FullName) -ne (Get-Sha256 $copy)) {
            throw "Save backup verification failed for $($save.FullName)"
        }
    }

    Assert-GameClosed
    $receipt = [ordered]@{
        root = $game.Root
        files = @($files | Select-Object Relative, Sha256)
        backup = $backup
    }
    $staged = @{}
    $moved = @()
    try {
        foreach ($file in $files) {
            [IO.Directory]::CreateDirectory((Split-Path -Parent $file.Target)) | Out-Null
            $stage = "$($file.Target).$([guid]::NewGuid()).tmp"
            $staged[$file.Target] = $stage
            [IO.File]::Copy($file.Source, $stage, $false)
            if ((Get-Sha256 $stage) -ne $file.Sha256) { throw 'Staged file hash mismatch.' }
        }
        Assert-GameClosed
        $receipt | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
        foreach ($file in $files) {
            [IO.File]::Move($staged[$file.Target], $file.Target)
            $moved += $file
        }
    } catch {
        foreach ($file in $moved) {
            if ((Get-Sha256 $file.Target) -eq $file.Sha256) {
                Remove-Item -LiteralPath $file.Target
            }
        }
        if (Test-Path -LiteralPath $receiptPath) { Remove-Item -LiteralPath $receiptPath }
        throw
    } finally {
        foreach ($stage in $staged.Values) {
            if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage }
        }
    }
    foreach ($file in $files) { Write-Output "Deployed $($file.Target)" }
    Write-Output "Verified save backup $backup"
} finally {
    $lock.Dispose()
}
