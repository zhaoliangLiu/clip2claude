# clip2claude 🎯

> **Alt+V**: One-key paste screenshots from Windows clipboard into **remote Claude** over SSH.

No more dragging files, typing paths, or clicking upload. Screenshot → **Alt+V** → Claude sees it.

![demo](https://via.placeholder.com/800x400?text=clip2claude+demo)

---

## How it works

```
┌──────────────┐     ┌──────────────┐     ┌─────────────────┐
│ Win+Shift+S  │────▶│  Press       │────▶│  SCP to server  │
│ (screenshot)  │     │  Alt+V       │     │  + paste path   │
└──────────────┘     └──────────────┘     └────────┬────────┘
                                                   ▼
                                           ┌─────────────────┐
                                           │  Claude analyzes │
                                           │  the image       │
                                           └─────────────────┘
```

## Quick start

### Prerequisites

- Windows 10 / 11
- SSH access to a Linux server where `claude` is installed
- PowerShell 5.1+ (comes with Windows)

### Install in 3 steps

**Step 1: Clone and configure**

```powershell
git clone https://github.com/YOUR_USERNAME/clip2claude.git
cd clip2claude
notepad config.ps1
```

Change `$SSH_HOST` to your SSH host — either `user@ip` or an alias from `~/.ssh/config`.

**Step 2: Run setup**

```powershell
.\setup.ps1
```

That's one command. It will:

| Step | What happens |
|------|-------------|
| 1 | Download AutoHotkey v2 portable (no admin needed) |
| 2 | Test SSH connectivity to your server |
| 3 | Create `/tmp/claude-images/` on the server |
| 4 | Add clip2claude to Windows startup |
| 5 | Launch the Alt+V hotkey listener |

**Step 3: Use it**

```
① Screenshot (Win+Shift+S)  →  copies to clipboard automatically
② SSH into your server       →  ssh my-server
③ Start Claude               →  claude
④ Click into Claude's input  
⑤ Press Alt+V                →  🪄 image appears!
```

---

## Customize

Edit `config.ps1`:

```powershell
$SSH_HOST    = "my-proxy"          # Your SSH host or user@ip
$REMOTE_DIR  = "/tmp/claude-images" # Where images go on the server
$PROMPT_TEXT = "Please analyze this image: "  # Prompt before the path
```

Change `$PROMPT_TEXT` to your language:

| Language | Text |
|----------|------|
| 简体中文 | `请分析这张图：` |
| English  | `Please analyze this image: ` |
| 日本語   | `この画像を分析してください：` |

---

## Files

```
clip2claude/
├── config.ps1        # ⚡  Your settings (edit this!)
├── clip2claude.ps1   #     Core: clipboard → SCP → set clipboard
├── clip2claude.ahk   #     Hotkey: Alt+V trigger
├── setup.ps1         #     One-click installer
├── uninstall.ps1     #     Clean removal
├── README.md         #     This file
└── LICENSE           #     MIT
```

---

## Uninstall

```powershell
.\uninstall.ps1
```

---

## FAQ

### Nothing happens when I press Alt+V?

Check that AutoHotkey is running — look for the green `H` icon in the system tray (bottom-right). If it's not there, run `.\setup.ps1` again.

### The path pasted is wrong / contains garbage text?

Your `config.ps1` may have encoding issues. Open it in **Notepad** (Windows 10/11 default), verify the text, and save. Then re-run `.\setup.ps1`.

### "ssh: command not found" in setup.ps1?

Install OpenSSH client on Windows:

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

### Can I use this without AHK?

Yes — you can skip the auto-install and just run the PowerShell script manually each time:

```powershell
!powershell -ExecutionPolicy Bypass -File clip2claude.ps1
```

Then press Ctrl+V to paste.

### The port forwarding warning is annoying?

You see `Warning: remote port forwarding failed for listen port 10808` — this is harmless and comes from your SSH server config. It doesn't affect clip2claude.

### Images pile up on the server?

Clean them up manually or with a cron job:

```bash
# Delete images older than 1 day
find /tmp/claude-images -name "*.png" -mtime +1 -delete
```

---

## Pitfalls & lessons learned

Things that went wrong during development — so you don't repeat them.

### PowerShell file encoding (UTF-8 BOM is mandatory)

PowerShell 5.1 on Chinese Windows reads `.ps1` files as **GBK** by default. If you save the file as UTF-8 **without** BOM (Byte Order Mark), all Chinese characters like `请分析这张图：` will turn into garbled text.

**Fix:** Always save `.ps1` files as **UTF-8 with BOM**:
```powershell
$utf8Bom = New-Object System.Text.UTF8Encoding $true
[System.IO.File]::WriteAllText("file.ps1", $content, $utf8Bom)
```

### AHK `RunWait` window flashing

Even with `powershell.exe -WindowStyle Hidden`, the console window still flashes briefly.

**Fix:** Pass `"Hide"` as the third parameter to `RunWait`:
```autohotkey
RunWait('powershell.exe -NoP -NonI -W Hidden -File "script.ps1"', , "Hide")
```

This uses `CREATE_NO_WINDOW` at the Windows API level, preventing any console window.

### AHK installer doesn't support `/S`

Running `ahk-v2.exe /S` gives "Invalid arg /S" — the installer doesn't support silent mode.

**Fix:** Use the **portable ZIP** from GitHub Releases instead:
```powershell
Invoke-WebRequest -Uri "https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.26/AutoHotkey_2.0.26.zip" -OutFile ahk.zip
Expand-Archive -Path ahk.zip -DestinationPath "$HOME\ahk" -Force
```

### AHK string quoting (use single quotes in v2)

Double-quote escaping in AHK v2 gets confusing fast:
```autohotkey
RunWait("powershell.exe -File ""C:\path\script.ps1""")  ; error-prone
```

**Fix:** Use single-quote strings in AHK v2 — they're literal:
```autohotkey
RunWait('powershell.exe -File "C:\path\script.ps1"')  ; clean
```

### `ssh` vs SCP confusion

Don't confuse SSH's `-p` (port) with file transfer. Use `scp`:
```powershell
scp "$localPath" "${SSH_HOST}:${REMOTE_DIR}/${name}"
```

### Port forwarding warning is harmless

You might see:
```
Warning: remote port forwarding failed for listen port 10808
```

This comes from your SSH server's config. It doesn't affect clip2claude.

---

## How it's different from imgx

| | clip2claude | imgx |
|---|---|---|
| Trigger | **Alt+V** hotkey | CLI commands |
| Window | **No window** (hidden) | Terminal-based |
| Vision model | **Your Claude** (whatever model it uses) | API-based (qwen-vl, GPT-4o, etc.) |
| Scope | Paste directly into Claude Code | Standalone image analysis |

clip2claude sends the image **to Claude running on your server**, so it works with whatever backend Claude uses (DeepSeek, Sonnet, etc.). It's designed for the "I'm already in the Claude Code terminal" workflow.

---

## License

MIT
