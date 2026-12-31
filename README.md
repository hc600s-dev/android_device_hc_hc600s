# HC600S LineageOS 18.1 device tree (unofficial)

Device tree for **HC600S** — MediaTek MT6762V/WB (`k62v1_64_bsp`,
`ro.board.platform=mt6765`), Android 11 / SDK 30, A/B + Virtual A/B,
dynamic partitions (`super` 4 GiB).

This tree builds LineageOS 18.1 `boot` (recovery-as-boot) + `system` +
`product` + `system_ext` while **keeping the stock `vendor_a` partition
untouched**.

> **Unofficial project.** Not affiliated with or endorsed by the LineageOS
> Foundation, Google, MediaTek, or 深圳市信联智能识别技术有限公司 (the HC600S vendor).
> LineageOS is a trademark of its respective owner; the name is used only to
> describe compatibility.

## Links

- Documentation: <https://github.com/hc600s-dev/hc600s-docs>
- Tools and framework patch: <https://github.com/hc600s-dev/hc600s-tools>
- Release v1.0.0 (source archive + SHA256SUMS): <https://github.com/hc600s-dev/android_device_hc_hc600s/releases/tag/v1.0.0>
- 123pan mirror (plain open-source snapshot + docs): <https://1644411.share.123pan.cn/123pan/7bLA-ljDa3>

## Status

- LineageOS 18.1 boots on hardware (`sys.boot_completed=1`, SELinux Enforcing).
- Working: display, touch, physical keys, barcode-scanner trigger keys
  (keycodes 289–292 → broadcasts), WiFi, Bluetooth, audio, camera, sensors,
  vibrator, NFC service (NCI stack; physical card tap unverified), TF card
  (FAT32/vfat only — stock kernel has no exFAT).
- Not verified / open: GNSS outdoors, SIM registration / calls / SMS / data /
  IMS, NFC antenna location, Lineage recovery's fastbootd (use bootloader
  fastboot instead, see docs).
- Details, logs and sanitized notes live in the companion repo **`hc600s-docs`**.

## No proprietary binaries are included

This repository contains **zero** OEM binaries. To build you must extract
the following from **your own device / official firmware**:

| Missing file (git-ignored) | Source | Extracted by |
|---|---|---|
| `prebuilts/kernel`, `prebuilts/dtb.img` | stock `boot_a.img` | `extract-prebuilts.py` |
| `prebuilts/dtbo.img` | stock `dtbo_a.img` | `extract-prebuilts.py` |
| `prebuilt/HCKeyboardHelper/HCKeyboardHelper.apk` | stock `com.hc.hckeyboardhelper` APK (`/system/preload/app/keyboard.apk`) | `extract-files.sh` |
| `prebuilt/NlscanLibs/libNlscanHostDecodeJni.so`, `libNlscanCamera.so`, `libNlscanCameraJava.so` | stock `/system/lib64/` | `extract-files.sh` |

```bash
# from the device tree root
python3 extract-prebuilts.py --boot /path/to/boot_a.img --dtbo /path/to/dtbo_a.img
./extract-files.sh --adb                      # stock device connected via adb
# or: ./extract-files.sh --from-stock-tree /path/to/extracted-stock-tree
```

Expected SHA-256 of the stock prebuilts (HC600S Android 11, security patch
2021-08-05) are listed in [`prebuilts/README.md`](prebuilts/README.md).

Notes:

- `extract-files.sh --adb` must target a **stock** device. On an already
  ported LineageOS install the helper APK is a differently signed build.
- The stock helper APK runs as-is, but its default preferences may need the
  seeding step from `hc600s-tools/seed-hckeyboard-prefs.sh` on a fresh `/data`.
  A modified/re-signed helper is **not** distributed here.
- The stock kernel/dtb/dtbo are GPL-2.0 vendor binaries without public
  corresponding source; that is why they are not hosted in this repository.

## Layout

```
Android.bp, Android.mk, AndroidProducts.mk   LineageOS/Soong entry points
BoardConfig.mk, device.mk                    Board / product configuration
lineage_hc600s.mk                            Product definition (lineage_hc600s)
manifest.xml                                 VINTF device manifest (stock vendor)
product.prop, system.prop, system_ext.prop   Props
rootdir/etc/fstab.mt6762, fstab.mt6765       First-stage / recovery fstab (identical content)
rootdir/etc/init.recovery.mt6762.rc, ...     Recovery-as-boot init fragments
rootdir/usr/keylayout/mtk-kpd.kl             Key layout (scanner trigger keys 250–253 → SCAN/PTT/SCAN_1/SCAN_2)
sepolicy/hc600s.te, file_contexts            /dev/iodev type + untrusted_app access (system_ext private policy)
prebuilt/HCKeyboardHelper/Android.bp         Module definition only; APK is git-ignored
prebuilt/NlscanLibs/                         Empty directory; .so files are git-ignored
prebuilts/README.md                          Expected kernel/dtb/dtbo + hashes; binaries git-ignored
proprietary-files.txt                        Stock blob path list for reference (not built by default)
extract-files.sh, extract-prebuilts.py       Local extraction helpers
PROVENANCE.md                                Per-file origin/licence notes
NOTICE, LICENSE                              Apache-2.0
```

## Building (summary)

Place this repository at `device/hc/hc600s` inside a LineageOS 18.1 tree,
extract the files above, apply the scanner-keycode patch from
`hc600s-tools`, then:

```bash
source build/envsetup.sh
lunch lineage_hc600s-userdebug
mka -j"$(nproc)" bootimage systemimage productimage systemextimage
```

Full instructions (toolchain, packaging `super`, flashing, rollback) are in
**`hc600s-docs/BUILDING.md`** and **`hc600s-docs/FLASHING.md`**.

## Flashing is risky

This tree is for an already unlocked bootloader and edits `boot`, `super`
and `vbmeta*` partitions only. Read `FLASHING.md` first and keep a full
stock backup. No warranty; you brick your device at your own risk.

## License and provenance

- Original code (configuration, sepolicy, scripts, documentation): Apache-2.0.
- Files derived from LineageOS/AOSP templates retain their Apache-2.0 headers.
- A few functional configuration files (`rootdir/etc/*`, `manifest.xml`,
  props) and `proprietary-files.txt` are derived from the stock firmware
  configuration for interoperability; copyright remains with their owners.
  See [`PROVENANCE.md`](PROVENANCE.md).
- No OEM binaries are licensed or distributed here.
