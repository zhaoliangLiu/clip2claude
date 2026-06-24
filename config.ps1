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
# Default is "!v" (Alt+V). Change if it conflicts with other apps.
# Options:
#   "!v"    = Alt+V           (default)
#   "!+v"   = Alt+Shift+V     (safe, no conflicts)
#   "^!v"   = Ctrl+Alt+V
#   "^+v"   = Ctrl+Shift+V
$HOTKEY      = "!v"
