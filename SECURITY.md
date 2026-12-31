# Security policy

## Reporting

Please report security or privacy issues **privately** via GitHub's
Security advisory feature on this repository
("Report a vulnerability"). Do not open a public issue containing device
serial numbers, IMEI, MAC addresses, keys, or full logs.

## Scope notes

- HC600S stock bootloader state (`unlocked`, `verifiedbootstate=orange`) and
  disabled vbmeta verification (`flags 3`) are required by design for this
  unofficial port. This is not a vulnerability.
- This repo does not distribute OEM firmware or tools that bypass device
  locks. It is intended for devices the builder owns.
- Do not flash partitions outside the set documented in
  `hc600s-docs/FLASHING.md` (`super`, `boot`, `vbmeta*`, `userdata` wipe).
