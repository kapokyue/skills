#!/usr/bin/env bash

set -euo pipefail

ROOT="$(pwd)"
while [ "$ROOT" != "/" ]; do
    if [ -d "$ROOT/deploy" ] || [ -f "$ROOT/kcl.mod" ]; then
        break
    fi
    ROOT="$(dirname "$ROOT")"
done

if [ "$ROOT" = "/" ]; then
    echo "Run this script from inside the target project." >&2
    exit 1
fi

cd "$ROOT"

run_tool() {
    if [ -f mise.toml ] && command -v mise >/dev/null 2>&1; then
        mise exec -- "$@"
    else
        "$@"
    fi
}

if ! run_tool kcl version >/dev/null 2>&1; then
    echo "Missing required tool: kcl" >&2
    exit 1
fi

if ! run_tool kustomize version >/dev/null 2>&1; then
    echo "Missing required tool: kustomize" >&2
    exit 1
fi

if ! run_tool kubectl version --client >/dev/null 2>&1; then
    echo "Missing required tool: kubectl" >&2
    exit 1
fi

while IFS= read -r input_file; do
    output_file="${input_file%.k}.yaml"
    echo "KCL compile: $input_file"
    run_tool kcl run "$input_file" --output "$output_file" --no_style
done < <(find deploy -type f -name 'kustomization.k' 2>/dev/null | sort)

if [ "$#" -eq 0 ]; then
    set -- deploy/overlays/local deploy/overlays/staging
fi

for overlay in "$@"; do
    [ -d "$overlay" ] || {
        echo "Missing overlay: $overlay" >&2
        exit 1
    }

    echo "Kustomize build: $overlay"
    run_tool kustomize build --enable-helm "$overlay" |
        run_tool kubectl create --dry-run=client --validate=false -f -
done
