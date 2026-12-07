. "$PSScriptRoot\Deployment.Common.ps1"

Assert-GameClosed
if (!(Test-Path -LiteralPath $receiptPath -PathType Leaf)) {
    Write-Output 'No deployment receipt was found.'
    return
}
$lock = Open-DeploymentLock
try {
    if (!(Test-Path -LiteralPath $receiptPath -PathType Leaf)) { return }
    $game = Find-Game
    $receipt = Get-Content -LiteralPath $receiptPath -Raw | ConvertFrom-Json
    if ($receipt.root -ne $game.Root) { throw 'Steam installation changed.' }
    $targets = foreach ($file in $receipt.files) {
        if ($file.Relative -notin $payloadPaths.Values -or $file.Sha256 -notmatch '^[0-9A-Fa-f]{64}$') {
            throw 'Invalid deployment receipt.'
        }
        $target = Get-CheckedGamePath $game.Root $file.Relative
        if (Test-Path -LiteralPath $target) {
            if (!(Test-Path -LiteralPath $target -PathType Leaf) -or (Get-Sha256 $target) -ne $file.Sha256) {
                throw "The installed file differs from the receipt. Review $target before removal."
            }
            $target
        }
    }
    Assert-GameClosed
    foreach ($target in $targets) {
        Remove-Item -LiteralPath $target
        Write-Output "Removed $target"
    }
    Remove-Item -LiteralPath $receiptPath
    Write-Output "Save backup retained at $($receipt.backup)"
} finally {
    $lock.Dispose()
}
