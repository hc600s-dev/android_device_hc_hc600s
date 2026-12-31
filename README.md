# HC600S LineageOS 18.1 device tree (unofficial)

Device tree for **HC600S** — also listed by Sunpn (讯鹏科技) as
**SP-HC600S** — MediaTek MT6762V/WB (`k62v1_64_bsp`,
`ro.board.platform=mt6765`), Android 11 / SDK 30, A/B + Virtual A/B,
dynamic partitions (`super` 4 GiB). See
[`DEVICE-IDENTITY.md`](https://github.com/hc600s-dev/hc600s-docs/blob/main/DEVICE-IDENTITY.md)
for the naming sources, the limits of what is known about the vendors,
and the verified hardware specifications.

This tree builds LineageOS 18.1 `boot` (recovery-as-boot) + `system` +
`product` + `system_ext` while **keeping the stock `vendor_a` partition
untouched**.

> Independent community project. It is not an official LineageOS, Google,
> MediaTek, Sunpn or Xlioniote product and is not affiliated with or
> endorsed by them. Names are used only to identify the hardware and
> compatible software.

## Links

- Organization: <https://github.com/hc600s-dev>
- Documentation: <https://github.com/hc600s-dev/hc600s-docs>
- Tools, scanner patch, release checker: <https://github.com/hc600s-dev/hc600s-tools>
- Release v1.0.1 (source archive + SHA256SUMS): <https://github.com/hc600s-dev/android_device_hc_hc600s/releases/tag/v1.0.1>
- 123pan mirror (open-source snapshot + docs, no binaries): <https://1644411.share.123pan.cn/123pan/7bLA-ljDa3>

## Status (tested build `18.1-20261231-UNOFFICIAL-hc600s`, `super_new6`)

- LineageOS 18.1 boots on the tested unit (`sys.boot_completed=1`,
  SELinux Enforcing), stock kernel/dtb/dtbo and `vendor_a` are kept.
- Working: display, touch, physical keys, barcode-scanner trigger keys
  (keycodes 289–292 → `HCKeyboardHelper` broadcasts), Wi-Fi, Bluetooth,
  audio, rear camera, accelerometer, vibrator, encryption, NFC NCI stack,
  FAT32/vfat TF card.
- Partial / not verified: NFC physical card tap, GNSS outdoors, SIM
  registration and calls/SMS/data/IMS-VoLTE, front camera, on-screen
  scanner text injection. exFAT is not supported by the stock kernel.
- **OTA is not supported.** No OTA server/updater; test-keys, AVB/verity
  disabled via `vbmeta` flags 3, extra `system_ext_a`, and slot `b` is not
  bootable. Update only by rebuilding and reflashing with bootloader
  fastboot (`fastboot flash super ...`), not from Lineage recovery.
- Full per-subsystem results and open items:
  [`TEST-MATRIX.md`](https://github.com/hc600s-dev/hc600s-docs/blob/main/TEST-MATRIX.md).
- **No prebuilt ROM/firmware images are distributed.**

## No proprietary binaries are included

This repository contains no OEM binaries. To build you must extract the
following from **your own device / official firmware**:

| Missing file (git-ignored) | Source | Extracted by |
|---|---|---|
| `prebuilts/kernel`, `prebuilts/dtb.img` | stock `boot_a.img` | `extract-prebuilts.py` |
| `prebuilts/dtbo.img` | stock `dtbo_a.img` | `extract-prebuilts.py` |
| `prebuilt/HCKeyboardHelper/HCKeyboardHelper.apk` | stock `com.hc.hckeyboardhelper` APK (`/system/preload/app/keyboard.apk`) | `extract-files.sh` |
| `prebuilt/NlscanLibs/libNlscanHostDecodeJni.so`, `libNlscanCamera.so`, `libNlscanCameraJava.so` | stock `/system/lib64/` (or `/product/lib64/` on the extracted tree) | `extract-files.sh` |

```bash
# from the device tree root
python3 extract-prebuilts.py --boot /path/to/boot_a.img --dtbo /path/to/dtbo_a.img
./extract-files.sh --adb                      # stock device connected via adb
# or: ./extract-files.sh --from-stock-tree /path/to/extracted-stock-tree
```

Expected SHA-256 of the stock prebuilts (HC600S Android 11, security patch
2021-08-05 in the build config / 2023-02-01 in the stock ROM) are listed in
[`prebuilts/README.md`](prebuilts/README.md).

Notes:

- `extract-files.sh --adb` must target a **stock** device. On an already
  ported LineageOS install the helper APK is a differently signed build.
- The stock helper APK runs as-is, but its default preferences need the
  seeding step from `hc600s-tools/seed-hckeyboard-prefs.sh` on a fresh `/data`.
  A modified/re-signed helper is not distributed here.
- The stock kernel/dtb/dtbo are GPL-2.0 vendor binaries with no public
  corresponding-source location found; that is why they are not hosted here.
  Device owners can request the source from their supplier (template in
  `hc600s-docs/kernel-research/gpl-request-template.txt`).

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
NOTICE, LICENSE                              Apache-2.0 (scope: see NOTICE + PROVENANCE.md)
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

This tree is for an already unlocked bootloader (slot `a` only) and edits
`boot_a`, `super` (adds `system_ext_a`) and `vbmeta_a` / `vbmeta_system_a`
(disabled verification) only. Read `FLASHING.md` first and keep a full
stock backup. Data is wiped on the first install. There is no OTA and no
warranty; you flash at your own risk.

## Contributing / checking before commit

Run `python3 /path/to/hc600s-tools/check-release.py --kind device .`
before committing or pushing (CI runs the same check). Never commit OEM
binaries, extracted files, logs or device identifiers; see
[`CONTRIBUTING.md`](CONTRIBUTING.md).

## License and provenance

- Original code in this repository is **Apache-2.0** (see `LICENSE`).
- Files derived from LineageOS/AOSP templates retain their Apache-2.0
  terms; see `NOTICE`.
- Some functional configuration files (`rootdir/etc/*`, `manifest.xml`,
  `*.prop`, `mtk-kpd.kl` stock key additions, `proprietary-files.txt`) are
  derived from stock firmware for interoperability and are **excluded**
  from the Apache-2.0 grant; copyright remains with their respective
  owners. `PROVENANCE.md` lists each path and its status.
- No OEM binaries are licensed or distributed here.
