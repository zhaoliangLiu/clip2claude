# clip2claude.ps1 - upload clipboard image to remote Claude
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. "$PSScriptRoot\config.ps1"

$img = [System.Windows.Forms.Clipboard]::GetImage()
if (-not $img) { exit 1 }

$name = "clip-$(Get-Date -Format 'yyyyMMdd-HHmmss').png"
$localDir = Join-Path $env:TEMP "claude-images"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$localPath = Join-Path $localDir $name
$img.Save($localPath, [System.Drawing.Imaging.ImageFormat]::Png)

scp "$localPath" "${SSH_HOST}:${REMOTE_DIR}/${name}" 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }

Set-Clipboard ($PROMPT_TEXT + $REMOTE_DIR + "/" + $name)
