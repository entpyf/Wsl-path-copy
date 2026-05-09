# Author: Yufei
# Created: 2026-05-05
# Purpose: Uninstall the Windows Explorer context menu.

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$uninstallReg = Join-Path $PSScriptRoot "uninstall-wsl-path-copy.generated.reg"

if (Test-Path $uninstallReg) {
    & reg.exe import $uninstallReg

    if ($LASTEXITCODE -ne 0) {
        throw "reg.exe import failed: $uninstallReg"
    }
}
else {
    $keys = @(
        "HKCU\Software\Classes\*\shell\CopyWSLLinuxPath",
        "HKCU\Software\Classes\Directory\shell\CopyWSLLinuxPath",
        "HKCU\Software\Classes\Directory\Background\shell\CopyWSLLinuxPath",
        "HKCU\Software\Classes\Drive\shell\CopyWSLLinuxPath"
    )

    foreach ($key in $keys) {
        & reg.exe delete $key /f 2>$null | Out-Null
    }
}

Write-Host "Uninstalled Copy WSL Linux path context menu."
