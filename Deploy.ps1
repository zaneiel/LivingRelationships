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
$payload = Join-Path $dist 'LivingRelationships.archive'
if ($release.sha256 -notmatch '^[0-9A-Fa-f]{64}$' -or
    !(Test-Path -LiteralPath $payload -PathType Leaf) -or
    (Get-Sha256 $payload) -ne $release.sha256) {
    throw 'The release archive is missing or its hash is invalid.'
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
    $target = Get-CheckedGamePath $game.Root $archivePath
    if ((Test-Path -LiteralPath $receiptPath) -or (Test-Path -LiteralPath $target)) {
        throw 'A deployment receipt or archive already exists. Review or roll back before deploying.'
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
    [IO.Directory]::CreateDirectory((Split-Path -Parent $target)) | Out-Null
    $stage = "$target.$([guid]::NewGuid()).tmp"
    try {
        [IO.File]::Copy($payload, $stage, $false)
        if ((Get-Sha256 $stage) -ne $release.sha256) { throw 'Staged archive hash mismatch.' }
        $receipt = [ordered]@{ root = $game.Root; sha256 = $release.sha256; backup = $backup }
        $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptPath -Encoding UTF8
        Assert-GameClosed
        [IO.File]::Move($stage, $target)
    } finally {
        if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage }
    }
    Write-Output "Deployed $target"
    Write-Output "Verified save backup $backup"
} finally {
    $lock.Dispose()
}
