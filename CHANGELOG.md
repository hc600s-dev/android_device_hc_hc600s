# Changelog

## v1.0.1 — 2026-12-31

Documentation, licence and safety corrections after review. No functional
device-tree change; the tested build remains `18.1-20261231-UNOFFICIAL-hc600s`
(`super_new6`).

- README: unified HC600S / SP-HC600S naming with a link to the documented
  identity evidence; removed the unverified statement of which company is
  "the HC600S vendor"; added test-matrix and **OTA not supported** status.
- NOTICE / PROVENANCE / README: explicit licence scope (Apache-2.0 only
  for identified original files; stock-derived configuration excluded);
  removed absolute compliance/safety wording.
- CONTRIBUTING: release-checker step; `.gitignore` expanded; GitHub Actions
  `release-check` workflow added.
- prebuilts/README: neutral GPL wording, pointer to the source-request
  template.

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
