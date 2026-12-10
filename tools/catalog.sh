#!/usr/bin/env bash
# catalog.sh — static recon of a DK2-era game directory: PE machine types,
# export tables, imports, and LibOVR/Oculus version markers. Output = markdown
# catalog (clean-room: factual interface data only — no binaries committed).
#
# Usage: ./tools/catalog.sh <game-dir> [out-markdown]
set -uo pipefail
DIR="${1:?usage: $0 <game-dir> [out.md]}"
OUT="${2:-${DIR%/}-catalog.md}"
command -v objdump >/dev/null || { echo "objdump missing (binutils)" >&2; exit 1; }

pe_machine() { objdump -f "$1" 2>/dev/null | grep -m1 architecture | sed 's/architecture: //;s/,.*//'; }
pe_arch()    { objdump -f "$1" 2>/dev/null | grep -m1 architecture | grep -qi i386 && echo 32 || echo 64; }

{
    echo "# Catalog: $(basename "$DIR")"
    echo "_generated $(date -Is) by tools/catalog.sh (static facts only)_"
    echo
    echo "## Executables"
    while IFS= read -r f; do
        echo "### ${f#$DIR/}"
        echo "- machine: $(pe_machine "$f") (${f##*.}, $(pe_arch "$f")-bit)"
        echo "- imports:"
        objdump -p "$f" 2>/dev/null | grep "DLL Name" | sed 's/.*DLL Name:/  - /' | sort -u
        echo
    done < <(find "$DIR" -maxdepth 3 -iname "*.exe" | sort)

    echo "## VR-related DLLs (shim targets)"
    while IFS= read -r f; do
        echo "### ${f#$DIR/}"
        echo "- machine: $(pe_machine "$f") ($(pe_arch "$f")-bit)"
        echo "- imports:"
        objdump -p "$f" 2>/dev/null | grep "DLL Name" | sed 's/.*DLL Name:/  - /' | sort -u
        echo "- LibOVR version markers:"
        strings "$f" 2>/dev/null | grep -oiE "libOVR:[0-9.]+|OVR_[A-Za-z]+|ovrHmd_[A-Za-z]+|ovr_[A-Za-z]+" | sort -u | sed 's/^/  - /' | head -40
        echo "- export-name candidates (strings heuristic):"
        strings "$f" 2>/dev/null | grep -E "^(OVR|ovr)[A-Za-z0-9_]{2,}$" | sort -u | sed 's/^/  - /' | head -60
        echo
    done < <(find "$DIR" -maxdepth 4 -iname "*.dll" | grep -iE "oculus|ovr|libovr" | sort)

    echo "## Mode markers (direct/extended evidence)"
    while IFS= read -r f; do
        m=$(strings "$f" 2>/dev/null | grep -i -E "Hmd_AttachToWindow|DirectToRift|DirectMode|ExtendDesktop" | sort -u | head -5)
        [[ -n "$m" ]] && { echo "### ${f#$DIR/}"; echo "$m" | sed 's/^/  - /'; echo; }
    done < <(find "$DIR" -maxdepth 4 -iname "*.dll" -o -maxdepth 3 -iname "*.exe" | sort)
} > "$OUT"
echo "catalog written: $OUT"
grep -c "^### " "$OUT" | xargs -I{} echo "sections: {}"
