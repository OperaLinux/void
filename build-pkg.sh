#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="${REPO_DIR}/packages"
INDEX_FILE="${REPO_DIR}/index.json"

need() {
    command -v "$1" >/dev/null 2>&1 || {
        printf 'Missing required command: %s\n' "$1" >&2
        exit 1
    }
}

need jq
need tar
need zstd
need sha256sum

package_dirs=()
if [[ "$#" -gt 0 ]]; then
    for name in "$@"; do
        [[ -f "${PACKAGES_DIR}/${name}/metadata.json" ]] || {
            printf 'No package metadata for %s\n' "$name" >&2
            exit 1
        }
        package_dirs+=("${PACKAGES_DIR}/${name}")
    done
else
    while IFS= read -r dir; do
        package_dirs+=("$dir")
    done < <(find "$PACKAGES_DIR" -mindepth 1 -maxdepth 1 -type d | sort)
fi

entries_file="$(mktemp)"
trap 'rm -f "$entries_file"' EXIT

for dir in "${package_dirs[@]}"; do
    metadata="${dir}/metadata.json"
    name="$(jq -r '.name' "$metadata")"
    version="$(jq -r '.version' "$metadata")"
    archive="${dir}/${name}-${version}.tar.zst"
    tmp="$(mktemp -d)"

    cp "$metadata" "$tmp/metadata.json"
    [[ -d "${dir}/files" ]] && cp -a "${dir}/files" "$tmp/files"
    [[ -f "${dir}/install.sh" ]] && cp "${dir}/install.sh" "$tmp/install.sh"
    [[ -f "${dir}/remove.sh" ]] && cp "${dir}/remove.sh" "$tmp/remove.sh"
    chmod +x "$tmp/install.sh" "$tmp/remove.sh" 2>/dev/null || true

    rm -f "${dir}"/*.tar.zst
    tar --zstd -C "$tmp" -cpf "$archive" .
    rm -rf "$tmp"

    printf 'Built %s\n' "$archive"
done

all_package_dirs=()
while IFS= read -r dir; do
    all_package_dirs+=("$dir")
done < <(find "$PACKAGES_DIR" -mindepth 1 -maxdepth 1 -type d | sort)

: > "$entries_file"
for dir in "${all_package_dirs[@]}"; do
    metadata="${dir}/metadata.json"
    name="$(jq -r '.name' "$metadata")"
    version="$(jq -r '.version' "$metadata")"
    archive="${dir}/${name}-${version}.tar.zst"
    [[ -f "$archive" ]] || {
        printf 'Missing archive for %s; run ./build-pkg.sh first.\n' "$name" >&2
        exit 1
    }
    sha="$(sha256sum "$archive" | awk '{print $1}')"
    url="packages/${name}/${name}-${version}.tar.zst"
    jq -c --arg sha "$sha" --arg url "$url" \
        '. + {sha256: $sha, url: $url}' "$metadata" >> "$entries_file"
done

jq -s --arg generated_at "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" \
    '{name:"OperaLinux Violin Repository", generated_at:$generated_at, packages:.}' \
    "$entries_file" > "$INDEX_FILE"

printf 'Wrote %s\n' "$INDEX_FILE"
