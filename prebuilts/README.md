# prebuilts (not included — extract from your own stock images)

The device tree expects three prebuilt files in this directory. They are
vendor binaries and are **not** stored in git (see `.gitignore`).

| File | Bytes | Extracted from | Expected SHA-256 (HC600S stock Android 11) |
|---|---:|---|---|
| `kernel` | 10,961,200 | `boot_a.img` (`kernel_size`) | `275d9ef33f17821ff6a342949c693ada28d77b4bca7e623dd34b9788983e6a20` |
| `dtb.img` | 108,253 | `boot_a.img` (FDT appended after ramdisk) | `d5eecc76fc3ee4464a51883741aa44d7c6394b7161450670194bc4c1866fafea` |
| `dtbo.img` | 8,388,608 | `dtbo_a.img` (copied as-is) | `3d5dd15f48d4e65c848d0281bf382a21d3eb164d4a440b0e4199efc5319e2aa4` |

## Extract

```bash
cd device/hc/hc600s
python3 extract-prebuilts.py --boot /path/to/stock/boot_a.img --dtbo /path/to/stock/dtbo_a.img
```

You can get `boot_a.img` / `dtbo_a.img` from your own stock device dump or
stock firmware package. The script checks the boot header (v2, pagesize
2048), the FDT total size and the DTBO magic, and prints whether the hashes
match the known stock values.

Build parameters that depend on these images (already set in
`BoardConfig.mk`): boot header v2, base `0x40078000`, pagesize 2048,
kernel/ramdisk/dtb/dtbo offsets, `TARGET_FORCE_PREBUILT_KERNEL := true`.

## Why not ship them here?

The kernel/dtb/dtbo are GPL-2.0 vendor binaries and this project does not
redistribute them. No public location of the exact corresponding source
was found (see `hc600s-docs/kernel-research/README.md`); owners of the
vendor firmware can ask their supplier for it (template in
`hc600s-docs/kernel-research/gpl-request-template.txt`). Extract them
from your own copy of the firmware instead. This is a statement about
what this repository contains, not a legal opinion about third parties.
