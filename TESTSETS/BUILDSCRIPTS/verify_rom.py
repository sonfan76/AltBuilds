#!/usr/bin/env python3
import hashlib
import struct
import sys

for p in sys.argv[1:]:
    rom = open(p, "rb").read()
    sys_hdr = rom[0x100:0x110].decode("ascii", errors="replace")
    hdr_start, hdr_end = struct.unpack(">II", rom[0x1A3:0x1AB])
    z_off = rom.index(b"\xF3\x31\x00\x1F\x11\x00\x00\x3E\xFF\x32\x0E\x0F")
    w_off = rom.index(b"WAV 00: FAIRLIGHT CHOIR ")
    pcm_off = (w_off - 17 * 1024) & ~0x1FFF
    assert pcm_off % 0x2000 == 0, f"PCMWaveBank unaligned: ${pcm_off:X}"
    assert pcm_off + 17 * 1024 <= 0x8000, f"PCMWaveBank crossed Bank 0 ($008000): ${pcm_off:X}"
    z_sha = hashlib.sha256(rom[z_off:z_off + 185]).hexdigest()[:12]
    assert z_sha == "1807f3dfd530", f"Z80 SHA mismatch: {z_sha}"
    size_mb = len(rom) / (1024.0 * 1024.0)
    mode_tag = "EXP-8BIT-SSF2" if hdr_end > 0x01FFFFFF else ("STD-SSF2" if "SSF" in sys_hdr else "LINEAR")
    assert hdr_end + 1 == len(rom), f"Header end ${hdr_end:08X} != ROM size ${len(rom):08X}"
    fm32_tag = ""
    if "SSF" in sys_hdr and len(rom) > 0x380000:
        fm_pgs = sum(1 for off in range(0x380000, len(rom), 0x80000) if rom[off + 0x3DA12 : off + 0x3DA18] == b"00512:" or (off > 0x380000 and rom[off + 0x3DA17 : off + 0x3DA19] == b": "))
        if fm_pgs:
            fm32_tag = f" | FM32-Slot6-Pages={fm_pgs}"
    print(f"PASS [{p}]: {mode_tag} ({size_mb:.2f} MiB, end=${hdr_end:08X}) | Z80={z_sha} | PCMWaveBank=${pcm_off:06X}{fm32_tag}")
