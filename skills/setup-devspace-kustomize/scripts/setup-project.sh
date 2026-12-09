#!/usr/bin/env bash

set -euo pipefail

usage() {
    printf 'usage: %s [--force]\n' "${0##*/}" >&2
    exit "${1:-1}"
}

force=false

while [ "$#" -gt 0 ]; do
    case "$1" in
        --force)
            force=true
            shift
            ;;
        -h|--help)
            usage 0
            ;;
        -*|*)
            usage
            ;;
    esac
done

if ! command -v mise >/dev/null 2>&1; then
    echo "mise is required to install devspace, kcl, kubectl, kustomize, and helm" >&2
    exit 1
fi

target_dir=$PWD
skill_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
templates_dir="$skill_dir/templates"

while IFS= read -r source_file; do
    relative_path=${source_file#"$templates_dir/"}
    target_file="$target_dir/$relative_path"

    mkdir -p "$(dirname "$target_file")"
    if [ -e "$target_file" ] && [ "$force" != true ]; then
        printf 'keep: %s\n' "$relative_path"
        continue
    fi

    cp "$source_file" "$target_file"
    printf 'create: %s\n' "$relative_path"
done < <(find "$templates_dir" -type f | LC_ALL=C sort)

for script in "$target_dir"/bin/*; do
    [ -f "$script" ] && chmod 0755 "$script"
done

cd "$target_dir"
mise use -- devspace@latest kcl@latest kubectl@latest kustomize@latest helm@latest

if [ ! -f kcl.mod ]; then
    mise exec -- kcl mod init
fi
