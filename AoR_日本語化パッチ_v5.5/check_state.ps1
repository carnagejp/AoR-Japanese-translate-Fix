# Tells install.bat / uninstall.bat which file is currently in the game folder.
# Exit codes:
#   10 = current file is the unmodified original this patch supports
#   11 = current file was installed by this patch (a verified backup exists)
#   12 = current file was installed by this patch, but the backup is missing or wrong
#   2  = anything else (other game version, old patch, other mod)
#   3  = patch data broken, 4 = io error
param(
    [Parameter(Mandatory=$true)][string]$DataDir,
    [Parameter(Mandatory=$true)][string]$PatchDir,
    [switch]$WriteMark
)
$ErrorActionPreference = 'Stop'
try {
    $lines = @(Get-Content -LiteralPath (Join-Path $PatchDir 'patch_ops.txt') -TotalCount 3)
    if ($lines[0] -ne 'AORPATCH 1') { Write-Host '[ERROR] patch_ops.txt format'; exit 3 }
    $srcHash = $lines[1].Split(' ')[2]
    $tgtHash = $lines[2].Split(' ')[2]
    $file = Join-Path $DataDir 'resources.assets'
    $bak  = Join-Path $DataDir 'resources.assets.bak'
    $mark = Join-Path $DataDir 'resources.assets.jpmark'

    $cur = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
    if ($WriteMark) {
        if ($cur -ne $tgtHash) { Write-Host '[ERROR] installed file does not match'; exit 4 }
        [System.IO.File]::WriteAllText($mark, $cur)
        exit 0
    }
    if ($cur -eq $srcHash) { exit 10 }

    # The mark holds the hash of the file written by the last install.
    # If the game was updated afterwards, the hash no longer matches.
    $ours = ($cur -eq $tgtHash)
    if ((-not $ours) -and (Test-Path -LiteralPath $mark)) {
        $ours = ([System.IO.File]::ReadAllText($mark).Trim() -eq $cur)
    }
    if (-not $ours) { exit 2 }
    if (-not (Test-Path -LiteralPath $bak)) { exit 12 }
    if ((Get-FileHash -LiteralPath $bak -Algorithm SHA256).Hash -ne $srcHash) { exit 12 }
    exit 11
} catch {
    Write-Host ('[ERROR] ' + $_.Exception.Message)
    exit 4
}
