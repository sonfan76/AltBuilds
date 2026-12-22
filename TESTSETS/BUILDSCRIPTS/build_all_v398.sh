#!/usr/bin/env bash
set -e

GEN="python3 generate_12_tone_torus-v398-cc0.py"
VASM="/opt/BIN/vasmm68k_mot -Fbin"

echo "=== [1/9] 256k_pocket (0.25 MiB CC0 Linear) ==="
$GEN --no-album --max-rom-mb 0.25 --genesis-asm 12_tone_torus_v398_256k_pocket.asm
$VASM -o "12_tone_torus_v398_256k_pocket.bin" "12_tone_torus_v398_256k_pocket.asm"

echo "=== [2/9] 512k_cc0 (0.50 MiB CC0 Linear) ==="
$GEN --no-album --max-rom-mb 0.5 --pad-to-max-rom --genesis-asm 12_tone_torus_v398_512k_cc0.asm
$VASM -o "12_tone_torus_v398_512k_cc0.bin" "12_tone_torus_v398_512k_cc0.asm"

echo "=== [3/9] 1m_wopn (1.00 MiB WOPN Linear) ==="
$GEN --no-album --wopn-bank xg.wopn --max-rom-mb 1 --genesis-asm 12_tone_torus_v398_1m_wopn.asm
$VASM -o "12_tone_torus_v398_1m_wopn.bin" "12_tone_torus_v398_1m_wopn.asm"

echo "=== [4/9] 2m_superwopn (2.00 MiB SuperWOPN + TFI Linear) ==="
$GEN --no-album --wopn-bank xg.wopn --tfi-patches tfi_packs --max-rom-mb 2 --genesis-asm 12_tone_torus_v398_2m_superwopn.asm
$VASM -o "12_tone_torus_v398_2m_superwopn.bin" "12_tone_torus_v398_2m_superwopn.asm"

echo "=== [5/9] 4m_mega (4.00 MiB SuperWOPN + TFI + 2,048 AKWF Linear) ==="
$GEN --no-album --wopn-bank xg.wopn --tfi-patches tfi_packs --pcm-waves AKWF.zip --max-rom-mb 4 --genesis-asm 12_tone_torus_v398_4m_mega.asm
$VASM -o "12_tone_torus_v398_4m_mega.bin" "12_tone_torus_v398_4m_mega.asm"

echo "=== [6/9] 7m_ssf2_x3 (6.94 MiB Mega EverDrive X3 Safe SSF2) ==="
$GEN --wopn-bank xg.wopn --tfi-patches tfi_packs --pcm-waves AKWF.zip --max-pcm-waves 4352 --max-rom-mb 6.94 --genesis-asm 12_tone_torus_v398_7m_ssf2_x3.asm
$VASM -o "12_tone_torus_v398_7m_ssf2_x3.bin" "12_tone_torus_v398_7m_ssf2_x3.asm"

echo "=== [7/9] 8m_ssf2_full (Full Unfiltered AKWF + SuperWOPN + Album SSF2) ==="
$GEN --wopn-bank xg.wopn --tfi-patches tfi_packs --pcm-waves AKWF.zip --max-pcm-waves 29000 --max-rom-mb 31.94 --genesis-asm 12_tone_torus_v398_8m_ssf2_full.asm
$VASM -o "12_tone_torus_v398_8m_ssf2_full.bin" "12_tone_torus_v398_8m_ssf2_full.asm"

echo "=== [8/9] 7m_ssf2_x3_pad (Exact 6.94 MiB Padded Boundary Test) ==="
$GEN --wopn-bank xg.wopn --tfi-patches tfi_packs --pcm-waves AKWF.zip --max-pcm-waves 4352 --max-rom-mb 6.94 --pad-to-max-rom --genesis-asm 12_tone_torus_v398_7m_ssf2_x3_pad.asm
$VASM -o "12_tone_torus_v398_7m_ssf2_x3_pad.bin" "12_tone_torus_v398_7m_ssf2_x3_pad.asm"

echo "=== [9/9] 32m_ssf2_pro_pad (Exact 31.94 MiB Pro Boundary Test) ==="
$GEN --wopn-bank xg.wopn --tfi-patches tfi_packs --pcm-waves AKWF.zip --max-pcm-waves 29000 --max-rom-mb 31.94 --pad-to-max-rom --genesis-asm 12_tone_torus_v398_32m_ssf2_pro_pad.asm
$VASM -o "12_tone_torus_v398_32m_ssf2_pro_pad.bin" "12_tone_torus_v398_32m_ssf2_pro_pad.asm"

echo "=== VERIFYING ALL 9 v398 ROM BINARIES ==="
ls -lh 12_tone_torus_v398_*.bin
python3 verify_rom.py 12_tone_torus_v398_*.bin
