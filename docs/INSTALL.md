# Mjölnir — detailed install guide (thor)

## Before you start
- Bootloader **unlocked** (see `UNLOCK_AND_ROOT.md`).
- **TWRP 3.5.0_9** installed (`thor-twrp-3.5.0_9-0.img` from Releases).
- `adb` + `fastboot` on your PC (Android platform-tools).
- Downloaded: `Mjolnir-1.0-thor.zip`, the `MindTheGapps-16.0.0-arm` zip, (optional) Magisk.
- Confirm the device shows up: `adb devices` should list one device.

---

## Method A — ADB sideload (recommended, nothing to copy to the tablet)
1. `adb reboot recovery`
2. In TWRP: **Wipe → Factory Reset** (swipe). Coming from a different Android major you
   should wipe **Dalvik / ART Cache, Cache, System, Data**. Keep **Internal Storage**.
3. **Advanced → ADB Sideload** → swipe to start.
4. On the PC: `adb sideload Mjolnir-1.0-thor.zip`
5. When it finishes, start sideload again and flash GApps:
   `adb sideload MindTheGapps-16.0.0-arm-*.zip`
6. *(optional root)* start sideload again: `adb sideload Magisk.zip`
7. **Reboot → System.** First boot takes 5–10+ minutes.

## Method B — copy to tablet, install in TWRP
1. Copy the ROM zip + GApps zip to the tablet's storage.
2. `adb reboot recovery` (or Power + Vol-Up).
3. **Wipe → Factory Reset** as above.
4. **Install** → `Mjolnir-1.0-thor.zip` → swipe.
5. **Install** → MindTheGapps zip → swipe.
6. *(optional)* **Install** → Magisk zip → swipe.
7. **Reboot → System.**

## Method C — manual image flash (advanced / recovery of a bad boot)
Files: `system.img` and `boot_mjolnir.img`.
1. **Install → Install Image** → `system.img` → partition **System** → swipe.
   *(You must tap "Install Image" — TWRP defaults to zip mode.)*
2. **Install → Install Image** → `boot_mjolnir.img` → partition **Boot** (not Recovery) → swipe.
3. **Reboot → System.**

> ⚠️ Use **`boot_mjolnir.img`**, not a plain `boot.img`. The plain boot stub has no kernel
> and will bootloop. Match partitions exactly: `system.img` → System, `boot_mjolnir.img` → Boot.

Fastboot fallback (bootloader unlocked):
```
fastboot flash system system.img
fastboot flash boot boot_mjolnir.img
fastboot reboot
```

---

## First-boot checks (optional, via adb)
- `adb shell getprop ro.build.version.release` → should read **16**.
- If it bootloops, capture a log: `adb logcat -b all > log.txt` (or pull `/proc/last_kmsg`
  from recovery) and post it in the XDA thread.

## Rollback
Keep a copy of your previous ROM zip. To go back: TWRP → Factory Reset → sideload/install
the old zip. There is no AVB/vbmeta to worry about on thor.
