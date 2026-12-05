#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

# Run this on native amd64 and arm64 builders (or in CI runners). The existing
# builder guard intentionally refuses cross-architecture live-build images.
"$ROOT/scripts/fetch-sources.sh"
"$ROOT/scripts/stage-assets.sh"

for arch in amd64 arm64; do
  for flavor in classic lite; do
    for extras in none full; do
      echo "== Building ${arch}/${flavor}/${extras} =="
      TARGET_ARCH="$arch" FLAVOR="$flavor" EXTRAS="$extras" \
        "$ROOT/scripts/build-live-iso.sh"
      iso="$ROOT/base-iso/leopard-linux-bookworm-${flavor}-${arch}"
      [ "$extras" = none ] || iso="${iso}-${extras}"
      sha256sum "${iso}.iso" > "${iso}.iso.sha256"
    done
  done
done
