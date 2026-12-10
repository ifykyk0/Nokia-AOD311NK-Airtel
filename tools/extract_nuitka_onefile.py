#!/usr/bin/env python3
"""
extract_nuitka_onefile.py - unpack the payload of a Nuitka --onefile executable.

Nuitka onefile builds carry an uncompressed table of contents (TOC) followed by
a Zstandard-compressed body. This tool locates the TOC, decompresses the body
and writes every embedded file to an output directory.

Tested with: aod311_unlock_version1.exe (Nuitka, Windows x64, Python 3.12,
zstd payload). No guarantee for other Nuitka versions - the TOC entry layout
changed across releases (checksum field / temp mode).

Usage:
    pip install zstandard
    python extract_nuitka_onefile.py <exe> <output-dir>
"""

import os
import struct
import sys

import zstandard

ZSTD_MAGIC = b"\x28\xb5\x2f\xfd"
HEADER_SIZE = 16          # u64 toc_size + u64 body_size
ENTRY_SIZE_TEMP = 12      # u32 flags + u64 size          (onefile temp mode)
ENTRY_SIZE_CACHED = 16    # u32 flags + u32 crc + u64 size (cached mode)


def parse_toc(data, header, entry_size):
    toc_size, body_size = struct.unpack_from("<QQ", data, header)
    if not (0 < toc_size < 256 * 1024 * 1024):
        return None
    end = header + HEADER_SIZE + toc_size
    if end + 4 > len(data) or data[end:end + 4] != ZSTD_MAGIC:
        return None

    entries = []
    off = header + HEADER_SIZE
    while off < end:
        if entry_size == ENTRY_SIZE_CACHED:
            if off + 16 > end:
                return None
            flags, _crc, size = struct.unpack_from("<IIQ", data, off)
            off += 16
        else:
            if off + 12 > end:
                return None
            flags, size = struct.unpack_from("<IQ", data, off)
            off += 12

        if flags & ~0x7:
            return None

        raw = bytearray()
        while True:
            if off + 2 > end:
                return None
            ch = data[off:off + 2]
            off += 2
            if ch == b"\x00\x00":
                break
            raw += ch
        try:
            name = raw.decode("utf-16le")
        except UnicodeDecodeError:
            return None
        if not name or len(name) > 4096:
            return None

        link = None
        if flags & 0x2:  # symlink
            raw = bytearray()
            while True:
                ch = data[off:off + 2]
                off += 2
                if ch == b"\x00\x00":
                    break
                raw += ch
            link = raw.decode("utf-16le")

        entries.append((name, size, flags, link))

        if flags & 0x4:  # last entry
            break

    if off != end:
        return None
    if not entries:
        return None
    if entries[-1][2] & 0x4 == 0:
        return None

    return {
        "toc_size": toc_size,
        "body_size": body_size,
        "body_start": end,
        "entries": entries,
    }


def find_payload(data):
    """Try every zstd frame start, walking back over possible TOC sizes."""
    pos = data.find(ZSTD_MAGIC)
    while pos != -1:
        # toc_size = pos - header - 16  =>  header = pos - 16 - toc_size
        # The TOC is small; scan a bounded window backwards.
        for back in range(16, min(pos, 4 * 1024 * 1024)):
            header = pos - 16 - back
            if header < 0:
                break
            toc_size = struct.unpack_from("<Q", data, header)[0]
            if toc_size != back:
                continue
            for entry_size in (ENTRY_SIZE_TEMP, ENTRY_SIZE_CACHED):
                info = parse_toc(data, header, entry_size)
                if info:
                    info["header"] = header
                    info["entry_size"] = entry_size
                    return info
        pos = data.find(ZSTD_MAGIC, pos + 1)
    return None


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 1
    exe, outdir = sys.argv[1], sys.argv[2]

    data = open(exe, "rb").read()
    info = find_payload(data)
    if not info:
        print("No Nuitka onefile payload found.")
        return 2

    entries = info["entries"]
    total = sum(e[1] for e in entries if not e[2] & 0x2)
    print("TOC at %#x (%d entries), body %d bytes, uncompressed %d bytes"
          % (info["header"], len(entries), info["body_size"], total))

    body = data[info["body_start"]:info["body_start"] + info["body_size"]]
    raw = zstandard.ZstdDecompressor().decompress(body, max_output_size=total)
    if len(raw) != total:
        print("Warning: decompressed %d bytes, TOC declares %d" % (len(raw), total))

    written = 0
    for name, size, flags, link in entries:
        if flags & 0x2:
            print("symlink %s -> %s (skipped)" % (name, link))
            continue
        path = os.path.join(outdir, *name.replace("\\", "/").split("/"))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(raw[written:written + size])
        written += size
        print("%10d  %s" % (size, name))
    print("Done:", written, "bytes written to", outdir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
