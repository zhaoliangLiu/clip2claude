; clip2claude.ahk - Alt+V upload clipboard image to remote Claude
; Requires AutoHotkey v2 (downloaded automatically by setup.ps1)

!v::
{
    RunWait('powershell.exe -NoP -NonI -W Hidden -File "' A_ScriptDir '\clip2claude.ps1"', , "Hide")
    Send("^v")
}
