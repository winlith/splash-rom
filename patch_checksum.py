#!/usr/bin/env python3
"""
patch_checksum.py - Patch an option ROM binary to have a valid checksum.

Usage: python3 patch_checksum.py <rom.bin> [size_kb]

The ROM must already be padded to the target size (a multiple of 512 bytes).
This script:
  1. Updates byte 2 (size field) to reflect len(rom) / 512
  2. Sets the last byte so that sum(all bytes) == 0x00 (mod 256)
"""

import sys
import os

def patch(path):
    with open(path, 'rb') as f:
        data = bytearray(f.read())

    size = len(data)
    if size == 0 or size % 512 != 0:
        print(f"ERROR: ROM size {size} is not a non-zero multiple of 512 bytes.", file=sys.stderr)
        sys.exit(1)

    # Verify magic
    if data[0] != 0x55 or data[1] != 0xAA:
        print("ERROR: ROM does not start with 0x55 0xAA signature.", file=sys.stderr)
        sys.exit(1)

    # Patch size field (byte 2): number of 512-byte blocks
    blocks = size // 512
    if blocks > 255:
        print(f"ERROR: ROM too large ({size} bytes); size field is only 1 byte.", file=sys.stderr)
        sys.exit(1)
    data[2] = blocks

    # Zero the checksum slot then compute the correct value
    data[-1] = 0
    checksum = (-sum(data)) & 0xFF
    data[-1] = checksum

    with open(path, 'wb') as f:
        f.write(data)

    print(f"Patched {path}: {size} bytes ({blocks} blocks), checksum=0x{checksum:02X}")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <rom.bin>", file=sys.stderr)
        sys.exit(1)
    patch(sys.argv[1])
