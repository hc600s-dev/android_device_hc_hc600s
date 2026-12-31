# Contributing

Thanks for helping with HC600S!

- By submitting a pull request you agree that your contribution is licensed
  under the repository license: **Apache-2.0** (docs live in the companion
  repository under CC-BY-4.0).
- Keep commits focused and descriptive. Sign off your commits:
  `git commit -s -m "hc600s: ..."`.
- **Never commit OEM binaries** (APK, SO, kernel, dtb/dtbo, firmware, ROM
  images), device serial numbers, IMEI, MAC addresses, personal Wi-Fi SSIDs,
  IP addresses, private logs, keystores or keys. `.gitignore` and the
  extraction scripts exist to make this easy; do not bypass them.
- New stock-derived configuration files must be listed in `PROVENANCE.md`.
- Do not add "official", "endorsed by", or LineageOS/Android logos/branding
  that implies affiliation.
- Before opening an issue, remove serial numbers and sensitive identifiers
  from any pasted output. Prefer short, manually trimmed snippets.

## Code style

- Shell: `bash`, `set -euo pipefail`, 4-space indent, quote all variables.
- Python: standard library only, Python 3.8+.
- Device tree: follow LineageOS conventions; keep `SPDX-License-Identifier`
  headers on new source files.
