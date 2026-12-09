#Requires AutoHotkey v2.0
#SingleInstance Force

; aos i aoos skripta za vm fpiskor

MsgBox(
    "UPUTE ZA KORIŠTENJE:`n`n"
    "1. Kopirajte željeni tekst, pritisnite F6 i kada se to zatraži unutar 5 sekundi kliknite u VM konzolu.`n"
    "VAŽNO: Prije pritiska na F6, aktivni prozor NE SMIJE biti VM konzola (VMware Workstation, VCSA vSphere ili VirtualBox)!`n`n"
    "2. Za prekid/zaustavljanje skripte pritisnite F7.`n"
    "(Nakon prekida skriptu morate ponovno ručno pokrenuti dvostrukim klikom !!!)`n"
    "Dok ne prekinete skriptu, bit će aktivna u system trayu !",
    "Upute za korištenje skripte",
    "Iconi"
)

OnExit(izlaz)

delay := 60
SetKeyDelay 10, 25

F6::{
    text := A_Clipboard

    if (text = "") {
        MsgBox "Prazan Clipboard, molim kopirajte neki tekst!"
        return
    }

    ToolTip "Kliknite unutar VMware/Vbox Console! Ljepljenje za 5s..."
    Sleep 5000
    ToolTip

    hkl := DllCall("LoadKeyboardLayoutW", "Str", "0000041A", "UInt", 1, "Ptr")
    if (!hkl)
        hkl := DllCall("GetKeyboardLayout", "UInt", 0, "Ptr")

    chars := StrSplit(text)
    for i, char in chars {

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

        info := DllCall("VkKeyScanExW",
            "UShort", Ord(char),
            "Ptr", hkl,
            "Short")

        if (info = -1) {
            ToolTip "Nepodržan znak: " char
            Sleep 500
            continue
        }

        vk := info & 0xFF
        mods := (info >> 8) & 0xFF

        sc := DllCall("MapVirtualKeyExW",
            "UInt", vk,
            "UInt", 0,
            "Ptr", hkl,
            "UInt")

        if (!sc)
            continue

        if ((mods & 6) = 6) {
            SendEvent "{vkA5 down}"
        } else {
            if (mods & 2)
                SendEvent "{Ctrl down}"
            if (mods & 4)
                SendEvent "{Alt down}"
        }

        if (mods & 1)
            SendEvent "{Shift down}"

        SendEvent "{sc" Format("{:03X}", sc) "}"

        if (mods & 1)
            SendEvent "{Shift up}"

        if ((mods & 6) = 6) {
            SendEvent "{vkA5 up}"
        } else {
            if (mods & 4)
                SendEvent "{Alt up}"
            if (mods & 2)
                SendEvent "{Ctrl up}"
        }

if (char = "^" || char = "~") {
    Sleep 20
    SendEvent "{Space}"
}
else if (char = "``") {
    nextChar := (i < chars.Length) ? chars[i + 1] : ""
    if (nextChar != "`n" && nextChar != "`r") {
        Sleep 20
        SendEvent "{Space}"
    }
}


        Sleep delay
    }

    ToolTip "Ljepljenje završeno!"
    Sleep 1500
    ToolTip
}

F7::ExitApp

izlaz(ExitReason, ExitCode) {
TrayTip "Skripta prekinuta", "VMcopypaste", "Iconi"
Sleep 1500
}
