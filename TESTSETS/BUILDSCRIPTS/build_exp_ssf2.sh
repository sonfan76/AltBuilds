#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

V="${1:-399}"
TARGET_MB="${2:-127.94}"
EXTRA_WAV="${3:-}"
VASM="/opt/BIN/vasmm68k_mot"

PATCH_FLAGS=(
  --use-wopn
  --tfi-patches patches/gmpatches/gm.wopn
                patches/gmpatches/gs-by-papiezak-and-sneakernets.wopn
                patches/gmpatches/Doom32x-fixx.wopn
                patches/gmpatches/gems-fmlib-gmize.wopn
                patches/gmpatches/FMTowns.wopn
                patches/gmpatches/Tomsoft.wopn
                patches/gmpatches/Nineko.wopn
                patches/tfi_patches_clean.zip
)

echo "=== [1/2] BYTE-FOR-BYTE PARITY CHECK: v398 vs v${V} (6.94 & 31.94 MiB) ==="
if [ -f "generate_12_tone_torus-v398-cc0.py" ]; then
    for MB in 6.94 31.94; do
        MAX_W=$([ "$MB" = "6.94" ] && echo "3520" || echo "29000")
        A398="/tmp/parity_v398_${MB}.asm"
        ANEW="/tmp/parity_v${V}_${MB}.asm"
        B398="/tmp/parity_v398_${MB}.bin"
        BNEW="/tmp/parity_v${V}_${MB}.bin"
        python3 "generate_12_tone_torus-v398-cc0.py" --no-album --max-rom-mb "$MB" --pad-to-max-rom \
            "${PATCH_FLAGS[@]}" --pcm-waves AKWF.zip ${EXTRA_WAV} --max-pcm-waves "$MAX_W" \
            --genesis-asm "$A398" >/dev/null
        python3 "generate_12_tone_torus-v${V}-cc0.py" --no-album --max-rom-mb "$MB" --pad-to-max-rom \
            "${PATCH_FLAGS[@]}" --pcm-waves AKWF.zip ${EXTRA_WAV} --max-pcm-waves "$MAX_W" \
            --genesis-asm "$ANEW" >/dev/null
        "$VASM" -Fbin -o "$B398" "$A398" >/dev/null
        "$VASM" -Fbin -o "$BNEW" "$ANEW" >/dev/null
        S398=$(sha256sum "$B398" | awk '{print $1}')
        SNEW=$(sha256sum "$BNEW" | awk '{print $1}')
        if [ "$S398" != "$SNEW" ]; then
            echo "FAIL: Parity mismatch at ${MB} MiB ($S398 != $SNEW)"
            exit 1
        fi
        python3 verify_rom.py "$BNEW"
        echo "PARITY OK [${MB} MiB]: v398 == v${V} ($SNEW)"
        rm -f "$A398" "$ANEW" "$B398" "$BNEW"
    done
fi

echo ""
echo "=== [2/2] EXPERIMENTAL 8-BIT SSF2 BUILD (${TARGET_MB} MiB) ==="
TAG="${TARGET_MB/./_}"
ASM_OUT="12_tone_torus_v${V}_exp_${TAG}mb.asm"
BIN_OUT="12_tone_torus_v${V}_exp_${TAG}mb.bin"

python3 "generate_12_tone_torus-v${V}-cc0.py" --no-album \
  --max-rom-mb "${TARGET_MB}" --pad-to-max-rom \
  "${PATCH_FLAGS[@]}" \
  --pcm-waves AKWF.zip ${EXTRA_WAV} --max-pcm-waves 127488 \
  --genesis-asm "${ASM_OUT}"

"$VASM" -Fbin -o "${BIN_OUT}" "${ASM_OUT}"
python3 verify_rom.py "${BIN_OUT}"
