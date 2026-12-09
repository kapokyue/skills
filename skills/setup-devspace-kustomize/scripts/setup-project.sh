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
nginx_ingress_target=""

while IFS= read -r source_file; do
    relative_path=${source_file#"$templates_dir/"}
    target_file="$target_dir/$relative_path"

    mkdir -p "$(dirname "$target_file")"
    if [ -e "$target_file" ] && [ "$force" != true ]; then
        printf 'keep: %s\n' "$relative_path"
        continue
    fi

    cp "$source_file" "$target_file"
    if [ "$relative_path" = "deploy/bases/ngingress/helm.k" ]; then
        nginx_ingress_target="$target_file"
    fi
    printf 'create: %s\n' "$relative_path"
done < <(find "$templates_dir" -type f | LC_ALL=C sort)

for script in "$target_dir"/bin/*; do
    [ -f "$script" ] && chmod 0755 "$script"
done

cd "$target_dir"
mise use -- devspace@latest kcl@latest kubectl@latest kustomize@latest helm@latest

if [ -n "$nginx_ingress_target" ]; then
    chart_name=$(awk -F'"' '/^[[:space:]]*name[[:space:]]*=/{print $2; exit}' "$nginx_ingress_target")
    chart_repo=$(awk -F'"' '/^[[:space:]]*repo[[:space:]]*=/{print $2; exit}' "$nginx_ingress_target")

    if [ -z "$chart_name" ] || [ -z "$chart_repo" ]; then
        echo "Unable to read the nginx-ingress chart name or repository from $nginx_ingress_target" >&2
        exit 1
    fi

    chart_ref="${chart_repo%/}/$chart_name"
    chart_output=$(mise exec -- helm show chart "$chart_ref") || {
        echo "Unable to resolve the latest nginx-ingress chart version from $chart_ref" >&2
        exit 1
    }
    latest_version=$(printf '%s\n' "$chart_output" |
        awk '/^version:[[:space:]]*/ {
            sub(/^version:[[:space:]]*/, "")
            gsub(/[[:space:]]+$/, "")
            print
            exit
        }')

    if [ -z "$latest_version" ]; then
        echo "Unable to determine the latest nginx-ingress chart version from $chart_ref" >&2
        exit 1
    fi

    updated_file=$(mktemp)
    if ! awk -v version="$latest_version" '
        /^[[:space:]]*version[[:space:]]*=/ {
            if (!updated) {
                match($0, /^[[:space:]]*version[[:space:]]*=/)
                print substr($0, RSTART, RLENGTH) " \"" version "\""
                updated = 1
                next
            }
        }
        { print }
        END { if (!updated) exit 1 }
    ' "$nginx_ingress_target" > "$updated_file"; then
        rm -f "$updated_file"
        echo "Unable to update the nginx-ingress chart version in $nginx_ingress_target" >&2
        exit 1
    fi

    cat "$updated_file" > "$nginx_ingress_target"
    rm -f "$updated_file"
    printf 'update: deploy/bases/ngingress/helm.k (nginx-ingress %s)\n' "$latest_version"
fi

if [ ! -f kcl.mod ]; then
    mise exec -- kcl mod init
fi
