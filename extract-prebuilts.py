#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 The HC600S LineageOS Port Contributors
# SPDX-License-Identifier: Apache-2.0
"""Extract kernel / dtb / dtbo prebuilts from YOUR OWN stock boot_a.img / dtbo_a.img.

The extracted files are vendor binaries: they are git-ignored and must not be
committed or redistributed. Run this locally after cloning the device tree.

Usage:
    python3 extract-prebuilts.py --boot /path/to/boot_a.img --dtbo /path/to/dtbo_a.img
    python3 extract-prebuilts.py --boot boot_a.img --dtbo dtbo_a.img --out prebuilts

Background: HC600S boot is Android boot image header v2 (pagesize 2048):
    [ page 0: boot header + kernel cmdline ]
    [ kernel (kernel_size bytes, page-aligned start) ]
    [ ramdisk (ramdisk_size bytes, page-aligned start) ]
    [ dtb (page-aligned start: small DTBO-style header + FDT; size up to FDT totalsize) ]
The standalone dtbo_a.img is copied as-is after checking the DTBO magic.
"""

from __future__ import annotations

import argparse
import hashlib
import struct
import sys
from pathlib import Path

BOOT_MAGIC = b"ANDROID!"
FDT_MAGIC = bytes.fromhex("d00dfeed")      # big-endian 0xd00dfeed
DTBO_MAGIC = bytes.fromhex("d7b7ab1e")     # big-endian 0xd7b7ab1e

# Expected for HC600S stock Android 11 (security patch 2021-08-05). Informational only.
EXPECTED = {
    "kernel":  "275d9ef33f17821ff6a342949c693ada28d77b4bca7e623dd34b9788983e6a20",
    "dtb.img": "d5eecc76fc3ee4464a51883741aa44d7c6394b7161450670194bc4c1866fafea",
    "dtbo.img": "3d5dd15f48d4e65c848d0281bf382a21d3eb164d4a440b0e4199efc5319e2aa4",
}


def align_up(value: int, align: int) -> int:
    return (value + align - 1) // align * align


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def parse_boot(data: bytes) -> tuple[bytes, bytes, bytes]:
    if len(data) < 0x1000 or data[:8] != BOOT_MAGIC:
        raise SystemExit("boot image: bad ANDROID! magic")
    (kernel_size, _kernel_addr, ramdisk_size, _ramdisk_addr, second_size,
     _second_addr, _tags_addr, page_size, header_version, _os_version) = (
        struct.unpack_from("<10I", data, 8)
    )
    if page_size not in (2048, 4096):
        raise SystemExit(f"boot image: unexpected page_size {page_size}")
    if header_version < 2:
        print(f"warning: boot header v{header_version}; extracting as v2 layout anyway", file=sys.stderr)

    koff = page_size
    if koff + kernel_size > len(data):
        raise SystemExit("boot image: kernel_size exceeds file size")
    kernel = data[koff:koff + kernel_size]

    roff = align_up(koff + kernel_size, page_size)
    if roff + ramdisk_size > len(data):
        raise SystemExit("boot image: ramdisk_size exceeds file size")
    ramdisk = data[roff:roff + ramdisk_size]

    doff = align_up(roff + ramdisk_size, page_size)
    # second stage (unused on this device) sits before dtb per header v2 layout
    if second_size:
        doff = align_up(doff + second_size, page_size)
    fdt_off = doff
    if data[fdt_off:fdt_off + 4] != FDT_MAGIC:
        # On HC600S the page-aligned tail starts with a small DTBO-style
        # header and the FDT follows (observed +64 bytes). Keep the header:
        # the stock "dtb.img" includes it, and mkbootimg expects the same.
        found = data.find(FDT_MAGIC, doff, max(doff, len(data) - 8))
        if found < 0:
            raise SystemExit("boot image: no FDT (dtb) found after ramdisk")
        fdt_off = found
    totalsize = struct.unpack_from(">I", data, fdt_off + 4)[0]
    if totalsize < 40 or fdt_off + totalsize > len(data):
        raise SystemExit(f"boot image: bad FDT totalsize {totalsize}")
    dtb = data[doff:fdt_off + totalsize]
    return kernel, ramdisk, dtb


def main() -> int:
    here = Path(__file__).resolve().parent
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--boot", required=True, help="stock boot_a.img (33,554,432 B)")
    ap.add_argument("--dtbo", required=True, help="stock dtbo_a.img (8,388,608 B)")
    ap.add_argument("--out", default=str(here / "prebuilts"), help="output directory (default: ./prebuilts)")
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()

    boot_data = Path(args.boot).read_bytes()
    kernel, _ramdisk, dtb = parse_boot(boot_data)
    if kernel[:2] != b"\x1f\x8b" and kernel[0x38:0x3c] != b"ARM\x64":
        print("warning: kernel is neither gzip nor a raw ARM64 Image (unexpected boot_a.img?)", file=sys.stderr)

    dtbo_data = Path(args.dtbo).read_bytes()
    if dtbo_data[:4] != DTBO_MAGIC:
        raise SystemExit("dtbo image: bad DTBO magic (expected d7b7ab1e)")

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    files = {"kernel": kernel, "dtb.img": dtb, "dtbo.img": dtbo_data}
    for name, blob in files.items():
        dest = out / name
        dest.write_bytes(blob)
        digest = sha256(blob)
        status = "matches stock hash" if digest == EXPECTED[name] else "WARNING: differs from known stock hash"
        print(f"{name:9s} {len(blob):>10,d} B  sha256 {digest}  [{status}]")
    if not args.quiet:
        print("\nNote: these files are proprietary vendor binaries. They are git-ignored; do not commit or redistribute them.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
