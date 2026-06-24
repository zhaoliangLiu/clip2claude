<div align="center">

# clip2claude 🎯

**一键将 Windows 剪贴板截图传入远程服务器上的 Claude / One-key paste screenshots into remote Claude over SSH**

<p align="center">
  <kbd>Win+Shift+S</kbd> → <kbd>Alt+V</kbd> → Claude reads your image ✨
</p>

[English](#english) · [中文](#中文)

</div>

---

<a id="中文"></a>

# 中文文档

## 这是什么？

一个 Windows 小工具，按 **Alt+V** 就能把你剪贴板里的图片自动上传到远程服务器，并把路径粘贴到 Claude Code 的输入框。

适合场景：
- 你在本地 Windows 上用 `ssh` 连到一台 Linux 服务器
- 服务器上运行着 **Claude Code**
- 你想把本地截图直接发给 Claude 分析
- 不想手动 scp、不想拖文件、不想输路径

**按一下 Alt+V，搞定。**

---

## 快速开始

### 环境要求

- Windows 10 / 11
- SSH 能连到一台 Linux 服务器（服务器上装了 Claude Code）
- PowerShell 5.1+（Windows 自带）

### 三步安装

**① 下载 & 配置**

```powershell
git clone https://github.com/zhaoliangLiu/clip2claude.git
cd clip2claude
notepad config.ps1
```

把 `$SSH_HOST` 改成你的 SSH 地址（比如 `user@192.168.1.100` 或 `~/.ssh/config` 里的别名）。

**② 一键安装**

```powershell
.\setup.ps1
```

它会自动完成：

| 步骤 | 说明 |
|------|------|
| 1 | 从 GitHub 下载 AutoHotkey v2 便携版（无需管理员权限）|
| 2 | 测试 SSH 连通性 |
| 3 | 在服务器上创建 `/tmp/claude-images/` 目录 |
| 4 | 添加到 Windows 开机启动 |
| 5 | 启动 Alt+V 热键监听 |

**③ 使用**

```
① Win+Shift+S 截图 → 图片自动进剪贴板
② 打开终端 → ssh 你的服务器 → 运行 claude
③ 光标放到 Claude 输入框
④ 按 Alt+V
```

---

## 自定义配置

编辑 `config.ps1`：

```powershell
$SSH_HOST    = "my-proxy"           # SSH 主机（必改！）
$REMOTE_DIR  = "/tmp/claude-images"  # 远程存放目录
$PROMPT_TEXT = "请分析这张图："       # 粘贴到 Claude 的提示词前缀
```

提示词可以改成你习惯的语言：

| 语言 | 设置 |
|------|------|
| 简体中文 | `请分析这张图：` |
| English | `Please analyze this image: ` |
| 日本語 | `この画像を分析してください：` |

---

## 卸载

```powershell
.\uninstall.ps1
```

---

## 文件说明

```
clip2claude/
├── config.ps1        # ⚡ 配置文件（你只需改这个）
├── clip2claude.ps1   # 核心脚本：剪贴板 → SCP → 设剪贴板
├── clip2claude.ahk   # AHK 热键脚本（Alt+V）
├── setup.ps1         # 一键安装器
├── uninstall.ps1     # 卸载脚本
├── README.md         # 说明文档
└── LICENSE           # MIT 协议
```

---

## 工作原理

```
你按 Alt+V
    │
    ▼
AutoHotkey 捕获快捷键
    │
    ├─▶ 启动 PowerShell（隐藏窗口，无闪烁）
    │       │
    │       ├─ 读取 Windows 剪贴板图片
    │       ├─ 保存为临时 PNG
    │       ├─ SCP 上传到服务器
    │       └─ 把 "请分析这张图：/tmp/.../xxx.png" 写入剪贴板
    │
    └─▶ 自动 Ctrl+V 粘贴到当前终端
            │
            └─ 路径进入 SSH 会话 → Claude 读取图片 ✅
```

---

## 踩坑记录

### PowerShell 编码（必须用 UTF-8 BOM）

中文 Windows 上 PowerShell 5.1 默认用 **GBK** 读 `.ps1` 文件。如果用 UTF-8 **无 BOM** 保存，中文会乱码。

**解决：** 用 UTF-8 with BOM 保存：
```powershell
$utf8Bom = New-Object System.Text.UTF8Encoding $true
[System.IO.File]::WriteAllText("file.ps1", $content, $utf8Bom)
```

### AHK 弹窗问题

即使加了 `powershell.exe -WindowStyle Hidden`，控制台窗口还是会闪一下。

**解决：** RunWait 第三个参数传 `"Hide"`：
```autohotkey
RunWait('powershell.exe -NoP -NonI -W Hidden -File "script.ps1"', , "Hide")
```

### AHK 安装包不能用 /S

`ahk-v2.exe /S` 报 "Invalid arg /S" — 不支持静默安装。

**解决：** 用 GitHub 便携版 ZIP：
```powershell
Invoke-WebRequest -Uri "..." -OutFile ahk.zip
Expand-Archive -Path ahk.zip -DestinationPath "$HOME\ahk" -Force
```

### AHK 字符串引号

AHK v2 中双引号嵌套容易出错：
```autohotkey
RunWait("powershell.exe -File ""C:\path\script.ps1""")  ; 易错
```

**解决：** 用单引号：
```autohotkey
RunWait('powershell.exe -File "C:\path\script.ps1"')  ; 清晰
```

### 端口转发警告无害

```
Warning: remote port forwarding failed for listen port 10808
```

这是 SSH 服务端的配置提示，不影响 clip2claude 功能。

---

## 常见问题

### 按 Alt+V 没反应？

检查 AHK 是否在运行 — 看系统托盘有没有绿色 **H** 图标。没有的话重新跑 `.\setup.ps1`。

### 粘贴出来的文字乱码？

`config.ps1` 编码有问题。用 **记事本** 打开它重新保存即可。

### "ssh: command not found"？

Windows 没装 OpenSSH：
```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

### 不用 AHK 能用吗？

可以，手动两步：
```powershell
powershell -ExecutionPolicy Bypass -File clip2claude.ps1
# 然后手动 Ctrl+V 粘贴
```

### 图片越堆越多怎么办？

在服务器上加个定时清理：
```bash
find /tmp/claude-images -name "*.png" -mtime +1 -delete
```

---

<a id="english"></a>

# English

## What is this?

A Windows utility that uploads clipboard images to a remote Linux server and pastes the path into **Claude Code** — all with a single **Alt+V** hotkey.

**The workflow:**
1. Screenshot with `Win+Shift+S`
2. Switch to your terminal where Claude Code is running (over SSH)
3. Press **Alt+V**

The image is automatically SCP'd to the server and the path is pasted into Claude's input.

---

## Quick Start

### Prerequisites

- Windows 10 / 11
- SSH access to a Linux server with Claude Code installed
- PowerShell 5.1+ (ships with Windows)

### Install

```powershell
git clone https://github.com/zhaoliangLiu/clip2claude.git
cd clip2claude

# Edit config — change SSH_HOST to your server
notepad config.ps1

# One-click setup
.\setup.ps1
```

Setup will:
1. Download AutoHotkey v2 portable (no admin required)
2. Test SSH connectivity
3. Create `/tmp/claude-images/` on your server
4. Add to Windows startup
5. Launch the Alt+V listener

### Usage

```
① Win+Shift+S → screenshot copied to clipboard
② SSH into your server → run claude
③ Click into Claude's input
④ Press Alt+V 🪄
```

---

## Configuration

Edit `config.ps1`:

| Variable | Default | Description |
|----------|---------|-------------|
| `$SSH_HOST` | `my-proxy` | SSH host alias or `user@ip` |
| `$REMOTE_DIR` | `/tmp/claude-images` | Remote storage path |
| `$PROMPT_TEXT` | `请分析这张图：` | Prompt prefix |

---

## How It Works

```
Alt+V pressed
    │
    ▼
AutoHotkey captures the hotkey
    │
    ├─▶ PowerShell (hidden, no flash)
    │       │
    │       ├─ Read clipboard image
    │       ├─ Save as temporary PNG
    │       ├─ SCP to remote server
    │       └─ Set clipboard to prompt + path
    │
    └─▶ Auto Ctrl+V into current terminal
            │
            └─ Path lands in SSH session → Claude reads it ✅
```

---

## Uninstall

```powershell
.\uninstall.ps1
```

---

## Why clip2claude instead of...

### ...imgx?

| | clip2claude | imgx |
|---|---------|------|
| Trigger | **Alt+V hotkey** | CLI commands |
| Window | **No window** | Terminal-based |
| Vision model | Your Claude (any backend) | API-based (qwen-vl, GPT-4o) |
| Scope | Paste into Claude Code | Standalone image analysis |

clip2claude fits the "I'm already in Claude Code terminal" workflow.

### ...manual SCP?

| | clip2claude | Manual SCP |
|---|---------|------------|
| Keystrokes | **1** (Alt+V) | ~15 (save, scp, type path) |
| Screen clutter | None | Terminal windows, file dialogs |

---

## Pitfalls (for contributors)

See the [Chinese section](#踩坑记录) above for lessons learned during development — PowerShell encoding, AHK window suppression, and more.

---

## License

MIT

---

<div align="center">
  Made for developers who live in the terminal.  
  <kbd>Alt+V</kbd> and ship.
</div>
