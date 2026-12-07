# VMcopypaste
AutoHotkey script for copying and pasting between the host and the VM's without having VMWare Tools or VBox Guest Additions installed. Tested with Workstation Pro connected to the vSphere client without admin rights.

INSTRUCTIONS
=============

1. Launch the .exe file (Download it from: [Releases -> VMcopypaste -> VMcopypaste.exe](https://github.com/fpiskor/VMcopypaste/releases/tag/v1.1))
2. Copy the text you want to paste into the VM.
3. Press F6 and click inside the VM console when prompted. (IMPORTANT: For this step, the active window SHOULD NOT BE THE VM console window (VMWare Workstation (or VCSA vSphere) or VirtualBox) before pressing F6 !!!)
4. To interrupt/kill the pasting script press F7. The script will then have to be manually relaunched by double-clicking it.

The script will countinue running for the current user session, which is indicated by the system tray icon unless killed by pressing F7.
