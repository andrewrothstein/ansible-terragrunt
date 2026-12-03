#!/usr/bin/env sh
set -e
MIRROR=https://github.com/gruntwork-io/terragrunt/releases/download
APP=terragrunt
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local lchecksums="$2"
    local os="$3"
    local arch="$4"
    local suffix="${5:-}"
    local platform="${os}_${arch}"
    local file="${APP}_${platform}${suffix}"
    local url="$MIRROR/$ver/$file"
    local sum
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f { print $1 }' "$lchecksums")
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for $file in $MIRROR/$ver/SHA256SUMS" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver="$1"
    local lchecksums="$DIR/${APP}_${ver}_checksums.txt"
    local rchecksums="$MIRROR/$ver/SHA256SUMS"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$rchecksums"
    printf "  # %s\n" "$rchecksums"
    printf "  %s:\n" "$ver"

    dl "$ver" "$lchecksums" darwin amd64
    dl "$ver" "$lchecksums" darwin arm64
    dl "$ver" "$lchecksums" linux 386
    dl "$ver" "$lchecksums" linux amd64
    dl "$ver" "$lchecksums" linux arm64
    dl "$ver" "$lchecksums" windows 386 .exe
    dl "$ver" "$lchecksums" windows amd64 .exe
}

for v in "${@:-v1.2.3}"; do
    dl_ver "$v"
done
