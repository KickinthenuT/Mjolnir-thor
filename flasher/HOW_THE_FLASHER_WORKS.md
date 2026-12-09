# How the Mjölnir Flasher works (what each button does)

The flasher is a small PowerShell/WinForms GUI (`Mjolnir-Flasher.ps1`). It does **not**
contain any exploit and it never touches the bootloader — it only runs standard `adb`
commands for the steps you'd otherwise type by hand. You can read the whole script; it is
plain text.

## Setup
Put these in the **same folder** as the script (or use **Browse for files**):
- `Mjolnir-1.0-thor.zip` — the ROM
- `MindTheGapps-16.0.0-arm-*.zip` — Google apps (separate from the ROM)
- `Magisk.zip` — optional, for root
- `platform-tools\` — optional; if absent, `adb`/`fastboot` must be on your PATH

On launch it auto-detects those files and finds `adb`, and prints what it found in the
status strip at the top.

## The buttons
| Button | Exact command it runs | Why |
|--------|----------------------|-----|
| **1. Detect device** | `adb devices` | Confirms the tablet is connected and authorized. |
| **2. Reboot to TWRP** | `adb reboot recovery` | Boots into TWRP so you can wipe and sideload. |
| **Reboot to System** | `adb reboot` | Normal reboot after flashing. |
| **3. Sideload ROM** | `adb sideload Mjolnir-1.0-thor.zip` | Installs the ROM. Put TWRP in **Advanced → ADB Sideload** first. |
| **4. Sideload GApps** | `adb sideload MindTheGapps-...zip` | Installs Google apps, right after the ROM. Re-enter ADB Sideload in TWRP before each sideload. |
| **5. Sideload Magisk** | `adb sideload Magisk.zip` | Optional root, after ROM + GApps. |
| **Open logcat** | `adb logcat -b all -d -t 400` | Dumps the last 400 log lines for troubleshooting. |
| **Unlock guide (web)** | opens the XDA unlock thread in your browser | The bootloader-unlock step you do manually — not automated here. |
| **Browse for files** | file picker | Manually point at the ROM / GApps / Magisk if auto-detect missed them. |

Everything the tool does is echoed into the log box with timestamps and the tool's own
output, so you can see exactly what happened.

## Normal order
**Detect device → Reboot to TWRP → (Factory Reset inside TWRP) → Advanced → ADB Sideload →
Sideload ROM → Sideload GApps → (Sideload Magisk) → Reboot to System.**

> Note: TWRP leaves ADB Sideload mode after each successful sideload, so re-enter
> **Advanced → ADB Sideload** in TWRP before pressing the next Sideload button.
