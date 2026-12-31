# Changelog

## v1.0.0 — 2026-12-31

Initial public release (sanitized, zero proprietary binaries).

- LineageOS 18.1 device tree for HC600S (`device/hc/hc600s`).
- Stock `vendor_a` kept; builds `boot` (recovery-as-boot), `system`,
  `product`, `system_ext`; dynamic partition super repacked with `lpmake`.
- Barcode-scanner trigger keys (keycodes 289–292), `mtk-kpd.kl`,
  `iodev_device` sepolicy, NFC (`NfcNci`).
- Local extraction helpers: `extract-files.sh` (OEM helper APK/libs from
  your own stock device or stock tree) and `extract-prebuilts.py`
  (kernel/dtb/dtbo from your own `boot_a.img` / `dtbo_a.img`).
- Removed all OEM binaries from version control; added LICENSE/NOTICE/
  PROVENANCE; added issue template warning not to paste identifiers.
