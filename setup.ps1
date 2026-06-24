# setup.ps1 - one-click install for clip2claude

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. Load config
. "$projectDir\config.ps1"

# 2. Ensure AHK portable
$ahkExe = "$HOME\ahk\AutoHotkey64.exe"
if (-not (Test-Path $ahkExe)) {
    Write-Host "[...] Downloading AutoHotkey v2 portable..." -ForegroundColor Cyan
    $zipUrl = "https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.26/AutoHotkey_2.0.26.zip"
    $zipPath = "$env:TEMP\ahk.zip"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing
    Expand-Archive -Path $zipPath -DestinationPath "$HOME\ahk" -Force
    [System.IO.File]::Delete($zipPath)
    Write-Host "[OK] AutoHotkey installed to $HOME\ahk" -ForegroundColor Green
}

# 3. Check SSH connectivity
Write-Host "[...] Testing SSH connection to '$SSH_HOST'..." -ForegroundColor Cyan
ssh -o ConnectTimeout=5 $SSH_HOST "hostname" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[!] SSH connection failed. Check SSH_HOST in config.ps1" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] SSH connection works" -ForegroundColor Green

# 4. Create remote directory
ssh $SSH_HOST "mkdir -p $REMOTE_DIR" 2>$null
Write-Host "[OK] Remote directory '$REMOTE_DIR' ready" -ForegroundColor Green

# 5. Add to startup
$startupDir = [Environment]::GetFolderPath("Startup")
$ahkScript = "$projectDir\clip2claude.ahk"
$lnkPath = "$startupDir\clip2claude.lnk"
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($lnkPath)
$shortcut.TargetPath = $ahkExe
$shortcut.Arguments = "`"$ahkScript`""
$shortcut.Description = "clip2claude - Alt+V upload images to remote Claude"
$shortcut.WorkingDirectory = $projectDir
$shortcut.Save()
Write-Host "[OK] Startup shortcut created" -ForegroundColor Green

# 6. Launch AHK now
Write-Host "[...] Starting clip2claude hotkey listener..." -ForegroundColor Cyan
Get-Process "AutoHotkey64" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep 1
Start-Process -FilePath $ahkExe -ArgumentList "`"$ahkScript`""
Write-Host "[OK] clip2claude is running!" -ForegroundColor Green
Write-Host ""
Write-Host "  Usage:" -ForegroundColor Yellow
Write-Host "  1. Screenshot (Win+Shift+S) or copy an image"
Write-Host "  2. SSH to your server and start Claude"
Write-Host "  3. Place cursor in Claude input, press Alt+V"
Write-Host ""
