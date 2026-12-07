
#Requires AutoHotkey v2.0
#SingleInstance Force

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

delay := 60

F6::{
    text := A_Clipboard

    if (text = "") {
        MsgBox "Prazan Clipboard, molim kopirajte neki tekst!"
        return
    }

    ToolTip "Kliknite unutar VMware/Vbox Console! Ljepljenje za 5s..."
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
            ToolTip "Nepodržan znak: " char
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

    ToolTip "Ljepljenje završeno!"
    Sleep 1500
    ToolTip
}

F7::ExitApp

; FPiskor
