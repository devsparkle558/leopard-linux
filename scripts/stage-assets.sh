#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SRC="$ROOT/work/sources"
STAGE="$ROOT/work/staged"
mkdir -p "$STAGE/desktop/themes" "$STAGE/boot/plymouth" "$STAGE/desktop/dock"
[[ -d "$SRC/os-x-leopard" ]] || { echo 'Run fetch-sources.sh first.' >&2; exit 1; }
rm -rf "$STAGE/desktop/themes/OS-X-Leopard" "$STAGE/desktop/themes/OS-X-Leopard-Dark" "$STAGE/boot/plymouth/mac" "$STAGE/desktop/dock/Cairo-Dock-macOS-Sierra-Style"
cp -a "$SRC/os-x-leopard" "$STAGE/desktop/themes/OS-X-Leopard"
cp -a "$SRC/os-x-leopard-dark" "$STAGE/desktop/themes/OS-X-Leopard-Dark"
cp -a "$SRC/mac-plymouth/mac" "$STAGE/boot/plymouth/mac"
cp -a "$SRC/cairo-dock-macos-sierra" "$STAGE/desktop/dock/Cairo-Dock-macOS-Sierra-Style"
for dir in "$STAGE/desktop/themes" "$STAGE/boot/plymouth" "$STAGE/desktop/dock"; do
  find "$dir" -maxdepth 2 -type d -name .git -prune -exec rm -rf {} +
done
{
  echo "staged_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  for d in "$SRC"/*; do [[ -d "$d/.git" ]] && printf '%s=%s\n' "$(basename "$d")" "$(git -C "$d" rev-parse HEAD)"; done
} > "$STAGE/MANIFEST"
printf 'Assets staged under %s\n' "$STAGE"
