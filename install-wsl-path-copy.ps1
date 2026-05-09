# Author: Yufei
# Created: 2026-05-05
# Purpose: Install a Windows Explorer context menu for copying WSL Linux paths.

[CmdletBinding()]
param(
    [string]$InstallRoot = "$env:LOCALAPPDATA\wsl-path-copy"
)

$ErrorActionPreference = "Stop"

$filesToInstall = @(
    "copy-wsl-path.ps1",
    "copy-wsl-path-hidden.vbs",
    "README.md"
)

New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null

foreach ($fileName in $filesToInstall) {
    $sourcePath = Join-Path $PSScriptRoot $fileName
    $targetPath = Join-Path $InstallRoot $fileName

    if (-not (Test-Path $sourcePath)) {
        throw "Required file not found: $sourcePath"
    }

    $sourceFullPath = [System.IO.Path]::GetFullPath($sourcePath)
    $targetFullPath = [System.IO.Path]::GetFullPath($targetPath)
    if ($sourceFullPath -ne $targetFullPath) {
        Copy-Item -Path $sourcePath -Destination $targetPath -Force
    }
}

$vbsPath = Join-Path $InstallRoot "copy-wsl-path-hidden.vbs"
$installReg = Join-Path $InstallRoot "install-wsl-path-copy.generated.reg"
$uninstallReg = Join-Path $InstallRoot "uninstall-wsl-path-copy.generated.reg"

function ConvertTo-RegString {
    param([string]$Value)
    return $Value.Replace("\", "\\").Replace('"', '\"')
}

$fileCommand = ConvertTo-RegString ('C:\Windows\System32\wscript.exe "' + $vbsPath + '" "%1"')
$backgroundCommand = ConvertTo-RegString ('C:\Windows\System32\wscript.exe "' + $vbsPath + '" "%V"')

$installRegContent = @"
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Classes\*\shell\CopyWSLLinuxPath]
@="Copy WSL Linux path"
"Icon"="C:\\Windows\\System32\\wsl.exe"
"Position"="Top"

[HKEY_CURRENT_USER\Software\Classes\*\shell\CopyWSLLinuxPath\command]
@="$fileCommand"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\CopyWSLLinuxPath]
@="Copy WSL Linux path"
"Icon"="C:\\Windows\\System32\\wsl.exe"
"Position"="Top"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\CopyWSLLinuxPath\command]
@="$fileCommand"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\CopyWSLLinuxPath]
@="Copy WSL Linux path"
"Icon"="C:\\Windows\\System32\\wsl.exe"
"Position"="Top"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\CopyWSLLinuxPath\command]
@="$backgroundCommand"

[HKEY_CURRENT_USER\Software\Classes\Drive\shell\CopyWSLLinuxPath]
@="Copy WSL Linux path"
"Icon"="C:\\Windows\\System32\\wsl.exe"
"Position"="Top"

[HKEY_CURRENT_USER\Software\Classes\Drive\shell\CopyWSLLinuxPath\command]
@="$fileCommand"
"@

$uninstallRegContent = @"
Windows Registry Editor Version 5.00

[-HKEY_CURRENT_USER\Software\Classes\*\shell\CopyWSLLinuxPath]

[-HKEY_CURRENT_USER\Software\Classes\Directory\shell\CopyWSLLinuxPath]

[-HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\CopyWSLLinuxPath]

[-HKEY_CURRENT_USER\Software\Classes\Drive\shell\CopyWSLLinuxPath]
"@

Set-Content -Path $installReg -Value $installRegContent -Encoding Unicode
Set-Content -Path $uninstallReg -Value $uninstallRegContent -Encoding Unicode

& reg.exe import $installReg

if ($LASTEXITCODE -ne 0) {
    throw "reg.exe import failed: $installReg"
}

Write-Host "Installed context menu: Copy WSL Linux path"
Write-Host "Install root: $InstallRoot"
Write-Host "On Windows 11, use Show more options if the item is not visible in the first menu."
