#!/usr/bin/env bash

set -euo pipefail

usage() {
	printf 'usage: %s <path> [path ...]\n' "${0##*/}" >&2
	exit 1
}

error() {
	printf 'error: %s\n' "$*" >&2
	exit 1
}

if [ "$#" -lt 1 ]; then
	usage
fi

combined_hash=$(
	{
		for input_path in "$@"; do
			[ -e "$PWD/$input_path" ] || error "path not found: $input_path"

			if [ -d "$PWD/$input_path" ]; then
				find "$PWD/$input_path" -type f | LC_ALL=C sort | while IFS= read -r file; do
					rel_path=${file#"$PWD/"}
					printf '%s\n' "$rel_path"
					if command -v sha256sum >/dev/null 2>&1; then
						sha256sum "$file" | awk '{print $1}'
					else
						shasum -a 256 "$file" | awk '{print $1}'
					fi
				done
			else
				printf '%s\n' "$input_path"
				if command -v sha256sum >/dev/null 2>&1; then
					sha256sum "$PWD/$input_path" | awk '{print $1}'
				else
					shasum -a 256 "$PWD/$input_path" | awk '{print $1}'
				fi
			fi
		done
	} | if command -v sha256sum >/dev/null 2>&1; then sha256sum; else shasum -a 256; fi | awk '{print substr($1, 1, 8)}'
)

echo "$combined_hash"
