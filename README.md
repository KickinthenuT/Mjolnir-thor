# Mjölnir — LineageOS 23.2 / Android 16 for the Kindle Fire HDX 7" (thor)

**Mjölnir** is an unofficial **LineageOS 23.2 (Android 16)** build for the 2013
**Amazon Kindle Fire HDX 7"**, codename **thor** (Snapdragon 800 / MSM8974, 32-bit ARM).

> Maintained by **KickinthenuT**. Midnight-blue / black theme, full Android 16
> bring-up, and a HIDL→AIDL Health HAL port on top of the community thor trees.

---

## ⚠️ Read this first
- This is an **unofficial** community build for a discontinued 2013 tablet. Flashing
  replaces your OS and can go wrong. **You do this at your own risk.**
- Your **bootloader must be unlocked** and **TWRP 3.5.0_9** must be installed first
  (see *Prerequisites* below). A locked HDX will **not** boot a custom ROM.
- **GApps are separate** from the ROM (flash them right after the ROM, in the same
  TWRP session — see *Flashing*).
- **Root is optional and separate** (Magisk — see *Root*).

---

## Downloads
Everything is on the [**Releases**](../../releases) page:

| File | What it is |
|------|-----------|
| `Mjolnir-1.0-thor.zip` | The ROM (flash this in TWRP) |
| `boot_mjolnir.img` | The kernel/boot image (only needed for the manual img method) |
| `thor-twrp-3.5.0_9-0.img` | The exact TWRP recovery this ROM was tested with |
| `MindTheGapps-16.0.0-arm-*.zip` | Google apps (Android 16, arm) — flash separately |

**SHA-256**
```
Mjolnir-1.0-thor.zip   <see release notes>
boot_mjolnir.img       <see release notes>
```

GApps can also be obtained from the official source: **MindTheGapps**, Android **16.0.0**,
**arm** variant (the HDX is 32-bit). Match the Android version exactly.

---

## What works
- Boots to Android 16, Wi-Fi, Bluetooth, touchscreen, display/brightness, audio,
  camera, sensors, USB/ADB. (See the XDA thread for the current known-issues list.)

## What's new in Mjölnir
- Full **Android 16 / LineageOS 23.2** bring-up on the MSM8974 thor trees.
- **Health HAL** ported from legacy HIDL to **AIDL** for A16.
- SetupWizard / LineageParts corrected to read **"LineageOS"** (not the ROM name) on the
  anonymous-statistics opt-in.
- Midnight-blue / black Mjölnir theme and branding.

---

## Prerequisites (do these once, before flashing)

### 1. Unlock the bootloader
The 2013 HDX 7" (thor) bootloader is unlocked with the community tool. Follow the
established XDA guide — **this step is done by you with the community tool; it is not
part of this project:**
- **Unlock thread:** https://forum.xda-developers.com/t/thor-apollo-unlocking-bootloader-with-any-firmware.3463982/
- Verify you see **"unlock code is correct"** before continuing.
- ⚠️ Only for the **2013 HDX 7" (thor)** / **HDX 8.9" (apollo)**. The **2014** HDX 8.9"
  (saturn) is **not** compatible — do not flash thor files on it.

### 2. Install TWRP 3.5.0_9
- **Recovery (tested):** `thor-twrp-3.5.0_9-0.img` on the [Releases](../../releases) page.
- **Credit / original thread (ggow):** https://forum.xda-developers.com/t/recovery-unlocked-bl-twrp-3-5-0_9-1.3322547/
- Flash it from fastboot: `fastboot flash recovery thor-twrp-3.5.0_9-0.img`

---

## Flashing (recovery / TWRP — the normal method)
1. Copy `Mjolnir-1.0-thor.zip` and the MindTheGapps zip to the tablet (or use ADB sideload).
2. Boot into TWRP: `adb reboot recovery` (or Power + Vol-Up).
3. **Wipe → Factory Reset** (Dalvik, Cache, System, Data) — required when coming from a
   different Android major. Keep **Internal Storage**.
4. **Install** → `Mjolnir-1.0-thor.zip` → swipe to flash.
5. **Install** → the **MindTheGapps** zip → swipe to flash. *(Same session, right after the ROM.)*
6. *(optional)* Flash **Magisk** for root (see below).
7. **Reboot → System.** First boot is slow (5–10 min, Dalvik/ART). A long boot animation is normal.

> **ADB sideload alternative:** in TWRP go **Advanced → ADB Sideload**, then on the PC run
> `adb sideload Mjolnir-1.0-thor.zip` (repeat for GApps / Magisk).

See [`docs/INSTALL.md`](docs/INSTALL.md) for the detailed walkthrough and the manual
`system.img` + `boot_mjolnir.img` image-flash method.

---

## Root (optional, separate)
Root is **not** included in the ROM. To root:
1. Download the latest **Magisk** APK from https://github.com/topjohnwu/Magisk/releases
2. Rename it to `Magisk.zip` and flash it in TWRP **after** the ROM + GApps, or install
   the APK and let Magisk patch `boot_mjolnir.img`.

See [`docs/UNLOCK_AND_ROOT.md`](docs/UNLOCK_AND_ROOT.md).

A pre-rooted boot image (`boot_mjolnir_rooted.img`) may also be attached to the release
for convenience.

---

## One-click GUI flasher
Don't want to type ADB commands? The [`flasher/`](flasher) folder has a Windows GUI
(**Mjölnir Flasher**) with buttons for each step — detect device, reboot to recovery,
sideload the ROM, GApps and Magisk, and open a logcat. See
[`flasher/HOW_THE_FLASHER_WORKS.md`](flasher/HOW_THE_FLASHER_WORKS.md) for exactly what
each button does. *(It automates the flashing steps only — unlocking the bootloader is
still the manual community step above.)*

---

## Source
Built from these trees (branch `a16-port`):
- Device: https://github.com/KickinthenuT/device_amazon_thor
- Common: https://github.com/KickinthenuT/device_amazon_hdx-common
- Wi-Fi:  https://github.com/KickinthenuT/device_amazon_hdx-common_compat-wireless
- Kernel: https://github.com/KickinthenuT/kernel_amazon_hdx-common

## Credits & licenses
- **LineageOS** project and contributors (ROM base, Apache-2.0 / various).
- **cm14-hdx** and the original thor/hdx-common device & kernel maintainers whose trees
  this is built on — all upstream credit to them under their respective licenses.
- **ggow** — TWRP 3.5.0_9 for thor and the unlocked-bootloader work.
- The **thor/apollo bootloader-unlock** community authors (XDA thread 3463982).
- The **Linux kernel** authors (MSM8974, GPLv2) — the kernel source above is the complete
  corresponding source for this build.

If a credit is missing, open an issue and it will be fixed.
