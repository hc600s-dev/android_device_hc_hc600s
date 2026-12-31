# Contributing

Thanks for helping with the HC600S (SP-HC600S) LineageOS 18.1 port!

- By submitting a pull request you agree that your original contribution
  is licensed under the repository licence: **Apache-2.0** (docs live in
  the companion repository under CC-BY-4.0; see `PROVENANCE.md` for files
  that are excluded from the Apache-2.0 grant).
- Keep commits focused and descriptive. Sign off your commits:
  `git commit -s -m "hc600s: ..."`.
- **Never commit OEM binaries** (APK, SO, kernel, dtb/dtbo, firmware, ROM
  images), device serial numbers, IMEI, MAC addresses, personal Wi-Fi SSIDs,
  IP addresses, private logs, keystores or keys. `.gitignore` and the
  extraction scripts exist to make this easy; do not bypass them.
- Run the release checker before committing or pushing:
  `python3 /path/to/hc600s-tools/check-release.py --kind device .`
  CI runs the same check on push and pull request. Also inspect
  `git status --ignored` yourself; the checker is a safety net, not a
  substitute for review.
- New stock-derived configuration files must be listed in `PROVENANCE.md`
  with their licence status.
- Do not add "official", "endorsed by", or LineageOS/Android logos/branding
  that implies affiliation.
- Before opening an issue, remove serial numbers and sensitive identifiers
  from any pasted output. Prefer short, manually trimmed snippets.

## Code style

- Shell: `bash`, `set -euo pipefail`, 4-space indent, quote all variables.
- Python: standard library only, Python 3.8+.
- Device tree: follow LineageOS conventions; keep `SPDX-License-Identifier`
  headers on new source files.
