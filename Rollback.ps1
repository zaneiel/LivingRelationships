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
    if ($receipt.root -ne $game.Root -or $receipt.sha256 -notmatch '^[0-9A-Fa-f]{64}$') {
        throw 'Invalid receipt or Steam installation changed.'
    }
    $target = Get-CheckedGamePath $game.Root $archivePath
    if (Test-Path -LiteralPath $target) {
        if (!(Test-Path -LiteralPath $target -PathType Leaf) -or
            (Get-Sha256 $target) -ne $receipt.sha256) {
            throw "The installed file differs from the receipt. Review $target before removal."
        }
        Assert-GameClosed
        Remove-Item -LiteralPath $target
        Write-Output "Removed $target"
    }
    Remove-Item -LiteralPath $receiptPath
    Write-Output "Save backup retained at $($receipt.backup)"
} finally {
    $lock.Dispose()
}
