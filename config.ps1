# clip2claude config - edit this file before running setup.ps1

# SSH host alias (from ~/.ssh/config or user@host)
$SSH_HOST    = "my-proxy"

# Remote directory on server for uploaded images
$REMOTE_DIR  = "/tmp/claude-images"

# Prompt text pasted before the image path.
# Set to "" (empty) to paste just the path, e.g. "/tmp/claude-images/clip-xxx.png"
# Examples:
#   ""                         = just the path
#   "请分析这张图："          = Chinese prompt + path
#   "Please analyze this: "    = English prompt + path
$PROMPT_TEXT = ""

# Hotkey (AHK notation: ! = Alt, + = Shift, ^ = Ctrl, # = Win)
# Default is "^!v" (Ctrl+Alt+V) — leave Alt+V free for local Claude Code.
# Options:
#   "!v"    = Alt+V            (conflicts with local Claude Code)
#   "!+v"   = Alt+Shift+V
#   "^!v"   = Ctrl+Alt+V       (default — no conflicts)
#   "^+v"   = Ctrl+Shift+V
$HOTKEY      = "^!v"
