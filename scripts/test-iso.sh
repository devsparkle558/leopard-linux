#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ISO="${1:-$ROOT/base-iso/leopard-linux-bookworm-amd64.iso}"
command -v qemu-system-x86_64 >/dev/null || { echo 'qemu-system-x86_64 is required for this test.' >&2; exit 1; }
[[ -f "$ISO" ]] || { echo "ISO not found: $ISO" >&2; exit 1; }
exec qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 -cdrom "$ISO" -boot d
