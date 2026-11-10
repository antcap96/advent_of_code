#!/usr/bin/env bash
# Times `roc build` and then times running the built executable over a range of
# 1..N numbers (blank line terminates stdin), for several values of N.
set -euo pipefail

cd "$(dirname "$0")"

FILES=(map_with_index.roc map_with_index_iter.roc)
# Element counts to benchmark; override by passing them as args, e.g. `./bench.sh 5 50`.
SIZES=("${@:-10 100 1000 10000}")
# shellcheck disable=SC2206
SIZES=(${SIZES[@]})

# Input for N elements: the range 1..N, one per line, then a blank line.
make_input() { seq 1 "$1"; echo; }

# Elapsed wall time in milliseconds for the given command (stdin from $1).
timed() {
	local stdin_data="$1"; shift
	local start end
	start=$(date +%s.%N)
	printf '%s' "$stdin_data" | "$@" >/dev/null
	end=$(date +%s.%N)
	awk -v s="$start" -v e="$end" 'BEGIN { printf "%.1f", (e - s) * 1000 }'
}

for src in "${FILES[@]}"; do
	exe="${src%.roc}"
	echo "=== $src ==="

	printf '  build : %s ms\n' "$(timed '' roc build --no-cache "$src")"

	for n in "${SIZES[@]}"; do
		input="$(make_input "$n")"
		printf '  run n=%-6s: %s ms\n' "$n" "$(timed "$input" "./$exe")"
	done
	echo
done
