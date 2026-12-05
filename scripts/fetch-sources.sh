#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SRC="$ROOT/work/sources"
mkdir -p "$SRC"

clone_or_update() {
  local url=$1 name=$2
  if [[ -d "$SRC/$name/.git" ]]; then
    git -C "$SRC/$name" fetch --depth=1 origin
    git -C "$SRC/$name" reset --hard origin/HEAD 2>/dev/null || git -C "$SRC/$name" reset --hard FETCH_HEAD
  else
    git clone --depth=1 "$url" "$SRC/$name"
  fi
}

clone_or_update https://github.com/B00merang-Project/OS-X-Leopard.git os-x-leopard
clone_or_update https://github.com/JoseskVolpe/OS-X-Leopard-Dark.git os-x-leopard-dark
clone_or_update https://github.com/fathyar/mac-plymouth.git mac-plymouth
clone_or_update https://github.com/btd1337/Cairo-Dock-macOS-Sierra-Style.git cairo-dock-macos-sierra

printf 'Sources available under %s\n' "$SRC"
