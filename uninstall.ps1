# uninstall.ps1 - remove clip2claude

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. Remove startup shortcut
$startupDir = [Environment]::GetFolderPath("Startup")
$lnkPath = "$startupDir\clip2claude.lnk"
if (Test-Path $lnkPath) {
    [System.IO.File]::Delete($lnkPath)
    Write-Host "[OK] Startup shortcut removed" -ForegroundColor Green
}

# 2. Kill AHK process
Get-Process "AutoHotkey64" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host "[OK] AHK process stopped" -ForegroundColor Green

# 3. Optional: remove AHK portable
$ahkDir = "$HOME\ahk"
if (Test-Path $ahkDir) {
    $reply = Read-Host "Remove AutoHotkey portable from $ahkDir? (y/N)"
    if ($reply -eq "y") {
        [System.IO.Directory]::Delete($ahkDir, $true)
        Write-Host "[OK] AHK removed" -ForegroundColor Green
    }
}

Write-Host "[OK] clip2claude uninstalled" -ForegroundColor Green
