# Unlocking the bootloader & rooting (thor)

> **Scope / safety note.** Unlocking the HDX bootloader uses a community exploit tool that
> you run yourself on your own device. Those tools are **not** redistributed here — this
> guide links to the established community threads and credits their authors. Everything
> *after* a custom recovery exists (flashing the ROM, GApps, Magisk) is what the GUI
> flasher and the ROM handle.

## 1. Unlock the bootloader
Only for the **2013** Kindle Fire **HDX 7" (thor)** and **HDX 8.9" (apollo)**. The **2014**
HDX 8.9" (**saturn**) is NOT supported — do not flash thor files on it. If your boot logo
says "Fire" (not "Kindle Fire"), stop.

Follow the canonical XDA thread (read it fully first):
- **thor/apollo bootloader unlock:** https://forum.xda-developers.com/t/thor-apollo-unlocking-bootloader-with-any-firmware.3463982/

In short, the community tool: enable **Developer options → USB debugging**, generate the
unlock code (`get_code`), reboot to the bootloader (`adb reboot bootloader`), and run the
unlock step until you see **"unlock code is correct"**. Keep a backup of your `aboot.img`.

## 2. Install TWRP 3.5.0_9
- Tested recovery: `thor-twrp-3.5.0_9-0.img` (on the Releases page).
- Original thread / credit (ggow): https://forum.xda-developers.com/t/recovery-unlocked-bl-twrp-3-5-0_9-1.3322547/
- `fastboot flash recovery thor-twrp-3.5.0_9-0.img`

## 3. Root with Magisk (optional, after the ROM)
Root is **not** baked into Mjölnir. Two ways:

**A. Flash Magisk as a zip (easiest)**
1. Get the latest Magisk APK: https://github.com/topjohnwu/Magisk/releases
2. Rename `Magisk-vXX.X.apk` → `Magisk.zip`.
3. In TWRP, after flashing the ROM + GApps: **Install → Magisk.zip → swipe**, or
   **Advanced → ADB Sideload** → `adb sideload Magisk.zip`.

**B. Patch the boot image**
1. Install the Magisk APK inside Android.
2. In Magisk → **Install → Select and patch a file** → choose `boot_mjolnir.img`.
3. Flash the patched image to **Boot** in TWRP (or `fastboot flash boot <patched>.img`).

A convenience pre-rooted image, `boot_mjolnir_rooted.img`, may also be on the Releases page
— flash it to **Boot** instead of patching yourself.

## Credits
- **thor/apollo unlock** community authors (XDA 3463982).
- **ggow** — TWRP 3.5.0_9 for thor.
- **topjohnwu** — Magisk.
