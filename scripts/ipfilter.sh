#!/usr/bin/env bash
#
# ipfilter.sh — git clean/smudge filter that hides real IP addresses.
#
#   clean  (runs on `git add`):          100.00.000.000      -> __IP_JOHN_DESKTOP__
#   smudge (runs on checkout / pull):    __IP_JOHN_DESKTOP__ -> 100.00.000.000
#
# The real IPs live in .ipmap (gitignored), one pair per line:

set -euo pipefail

mode="${1:-}"
map_file="$(git rev-parse --show-toplevel)/.ipmap"

if [[ "$mode" != "clean" && "$mode" != "smudge" ]]; then
    echo "usage: $0 clean|smudge" >&2
    exit 1
fi

# No map file (e.g. a fresh clone on another machine)?
# Pass the file through unchanged.
if [[ ! -f "$map_file" ]]; then
    cat
    exit 0
fi

# Turn each line of .ipmap into a sed find-and-replace rule.
sed_rules=()

while IFS='=' read -r real_ip placeholder; do

    # Skip blank lines and comments
    if [[ -z "$real_ip" || "$real_ip" == \#* ]]; then
        continue
    fi

    # Escape the dots
    escaped_ip="${real_ip//./\\.}"

    if [[ "$mode" == "clean" ]]; then
        # IP -> placeholder.
        # \b is a word boundary, so 10.0.0.1 won't match inside 110.0.0.12
        sed_rules+=(-e "s/\b${escaped_ip}\b/${placeholder}/g")
    else
        # Placeholder -> real IP
        sed_rules+=(-e "s/${placeholder}/${real_ip}/g")
    fi

done < "$map_file"

# The map file had no usable lines: pass the file through unchanged
if [[ ${#sed_rules[@]} -eq 0 ]]; then
    cat
    exit 0
fi

# Apply all the rules in one pass over stdin
sed "${sed_rules[@]}"
