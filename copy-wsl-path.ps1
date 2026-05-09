# Author: Yufei
# Created: 2026-05-05
# Purpose: Convert a Windows Explorer path to a WSL Linux path and copy it.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,

    [switch]$PassThru
)

$ErrorActionPreference = "Stop"

# Explorer normally passes an unquoted path. This keeps manual calls tolerant.
$inputPath = $Path.Trim()
if ($inputPath.StartsWith('"') -and $inputPath.EndsWith('"')) {
    $inputPath = $inputPath.Substring(1, $inputPath.Length - 2)
}

$linuxPath = $inputPath

# WSL UNC paths: \\wsl.localhost\Ubuntu-22.04\home\... or \\wsl$\Ubuntu-22.04\home\...
if ($inputPath -match '^\\\\wsl(?:\.localhost|\$)\\([^\\]+)(\\.*)?$') {
    $tailPath = $Matches[2]

    if ([string]::IsNullOrEmpty($tailPath)) {
        $linuxPath = "/"
    }
    else {
        $linuxPath = $tailPath -replace '\\', '/'
    }
}
# Windows drive paths: C:\Users\... -> /mnt/c/Users/...
elseif ($inputPath -match '^([A-Za-z]):\\?(.*)$') {
    $driveLetter = $Matches[1].ToLowerInvariant()
    $tailPath = $Matches[2] -replace '\\', '/'

    if ([string]::IsNullOrEmpty($tailPath)) {
        $linuxPath = "/mnt/$driveLetter"
    }
    else {
        $linuxPath = "/mnt/$driveLetter/$tailPath"
    }
}

if ($PassThru) {
    Write-Output $linuxPath
}
else {
    Set-Clipboard -Value $linuxPath
}
