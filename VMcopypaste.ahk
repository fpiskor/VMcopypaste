
#Requires AutoHotkey v2.0
#SingleInstance Force

MsgBox(
    "UPUTE ZA KORIŠTENJE:`n`n"
    "1. Pritisnite F6 nakon kopiranja teksta i kliknite unutar VM konzole kada se to zatraži.`n"
    "VAŽNO: Prije pritiska na F6, aktivni prozor NE SMIJE biti VM konzola (VMware Workstation, VCSA vSphere ili VirtualBox)!`n`n"
    "2. Za prekid/zaustavljanje skripte pritisnite F7.`n"
    "(Nakon prekida skriptu morate ponovno ručno pokrenuti dvostrukim klikom !!!)",
    "Upute za korištenje skripte",
    "Iconi"
)

delay := 60

F6::{
    text := A_Clipboard

    if (text = "") {
        MsgBox "Clipboard is empty!"
        return
    }

    ToolTip "Click inside the VMware/Vbox Console! Pasting in 5s..."
    Sleep 5000
    ToolTip

    hkl := DllCall("GetKeyboardLayout", "UInt", 0, "Ptr")

    for char in StrSplit(text) {

        if (char = "`r")
            continue

        if (char = "`n") {
            SendEvent "{Enter}"
            Sleep delay
            continue
        }

        if (char = "`t") {
            SendEvent "{Tab}"
            Sleep delay
            continue
        }

        ; convert character to virtual key with HR layout
        info := DllCall("VkKeyScanExW",
            "UShort", Ord(char),
            "Ptr", hkl,
            "Short")

        if (info = -1) {
            ToolTip "Nepodržan char: " char
            Sleep 500
            continue
        }

        vk := info & 0xFF
        mods := (info >> 8) & 0xFF

        ; convert virtual key to physical scan code
        sc := DllCall("MapVirtualKeyExW",
            "UInt", vk,
            "UInt", 0,
            "Ptr", hkl,
            "UInt")

        if (!sc)
            continue

        if (mods & 2)
            SendEvent "{Ctrl down}"

        if (mods & 4)
            SendEvent "{Alt down}"

        if (mods & 1)
            SendEvent "{Shift down}"

        SendEvent "{sc" Format("{:03X}", sc) "}"

        if (mods & 1)
            SendEvent "{Shift up}"

        if (mods & 4)
            SendEvent "{Alt up}"

        if (mods & 2)
            SendEvent "{Ctrl up}"

        Sleep delay
    }

    ToolTip "Paste complete!"
    Sleep 1500
    ToolTip
}

F7::ExitApp

; made by FPiskor
