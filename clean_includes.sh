#!/usr/bin/env bash
# usage:
#   ./clean_includes.sh [dir] [--dry-run]   remove unneeded "libft.h" includes
#   ./clean_includes.sh [dir] --fix-blanks  only collapse consecutive blank lines
dir="."; dry=0; fix=0
for a in "$@"; do
    case "$a" in
        --dry-run)    dry=1 ;;
        --fix-blanks) fix=1 ;;
        *)            dir="$a" ;;
    esac
done

cc="${CC:-cc}"
flags=(-Wall -Wextra -Werror -fsyntax-only -I"$dir")
re='^[[:space:]]*#[[:space:]]*include[[:space:]]+"libft\.h"[[:space:]]*$'
tmp="$(mktemp --suffix=.c)"
trap 'rm -f "$tmp"' EXIT

# Norm: never two consecutive empty lines (whitespace-only lines count as empty)
squeeze() { awk 'NF { print; blank = 0; next } !blank { print ""; blank = 1 }'; }

while IFS= read -r -d '' f; do
    if [[ $fix -eq 1 ]]; then
        squeeze < "$f" > "$tmp"
        if ! cmp -s "$f" "$tmp"; then
            echo "FIXED  $f"
            [[ $dry -eq 0 ]] && cp "$tmp" "$f"
        fi
        continue
    fi

    grep -Eq "$re" "$f" || continue

    if ! "$cc" "${flags[@]}" "$f" 2>/dev/null; then
        echo "SKIP   $f (doesn't compile even with the header)"
        continue
    fi

    grep -Ev "$re" "$f" | squeeze > "$tmp"

    if "$cc" "${flags[@]}" "$tmp" 2>/dev/null; then
        echo "REMOVE $f"
        [[ $dry -eq 0 ]] && cp "$tmp" "$f"
    else
        echo "KEEP   $f"
    fi
done < <(find "$dir" -maxdepth 1 -name '*.c' -print0 | sort -z)
