#!/usr/bin/env bash
# usage: ./clean_includes.sh [libft_dir] [--dry-run]
dir="${1:-.}"
dry=0; [[ "$2" == "--dry-run" || "$1" == "--dry-run" ]] && dry=1
[[ "$1" == "--dry-run" ]] && dir="."

cc="${CC:-cc}"
flags=(-Wall -Wextra -Werror -fsyntax-only -I"$dir")
re='^[[:space:]]*#[[:space:]]*include[[:space:]]+"libft\.h"[[:space:]]*$'
tmp="$(mktemp --suffix=.c)"
trap 'rm -f "$tmp"' EXIT

find "$dir" -maxdepth 1 -name '*.c' | sort | while read -r f; do
    grep -Eq "$re" "$f" || continue

    # skip files that don't compile as-is (unrelated errors)
    if ! "$cc" "${flags[@]}" "$f" 2>/dev/null; then
        echo "SKIP   $f (doesn't compile even with the header)"
        continue
    fi

    grep -Ev "$re" "$f" > "$tmp"

    if "$cc" "${flags[@]}" "$tmp" 2>/dev/null; then
        echo "REMOVE $f"
        [[ $dry -eq 0 ]] && cp "$tmp" "$f"
    else
        echo "KEEP   $f"
    fi
done
