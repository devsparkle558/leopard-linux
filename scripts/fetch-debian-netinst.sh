#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
OUT="$ROOT/base-iso"
BASE='https://cdimage.debian.org/mirror/cdimage/archive/12.9.0/amd64'
ISO='debian-12.9.0-amd64-netinst.iso'
mkdir -p "$OUT"
curl --fail --location --continue-at - "$BASE/iso-cd/$ISO" -o "$OUT/$ISO"
curl --fail --location "$BASE/iso-cd/SHA512SUMS" -o "$OUT/SHA512SUMS"
(
  cd "$OUT"
  grep " $ISO$" SHA512SUMS | sha512sum -c -
)
printf 'Verified %s\n' "$OUT/$ISO"
