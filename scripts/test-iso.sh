#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ISO="${1:-$ROOT/base-iso/leopard-linux-bookworm-classic-arm64-full.iso}"
TIMEOUT_SECONDS=${TIMEOUT_SECONDS:-90}
[[ -f "$ISO" ]] || { echo "ISO not found: $ISO" >&2; exit 1; }

case "$ISO" in
  *arm64*)
    QEMU=${QEMU_AARCH64:-qemu-system-aarch64}
    command -v "$QEMU" >/dev/null || { echo "$QEMU is required for an ARM64 smoke test." >&2; exit 1; }
    QEMU_ARGS=(-M virt -cpu max -m 2048 -smp 2 -cdrom "$ISO" -boot d)
    for firmware in /usr/share/AAVMF/AAVMF_CODE.fd /usr/share/qemu-efi-aarch64/QEMU_EFI.fd /usr/share/edk2/aarch64/QEMU_EFI.fd; do
      if [[ -r "$firmware" ]]; then
        QEMU_ARGS+=(-bios "$firmware")
        break
      fi
    done
    ;;
  *amd64*)
    QEMU=${QEMU_X86_64:-qemu-system-x86_64}
    command -v "$QEMU" >/dev/null || { echo "$QEMU is required for an amd64 smoke test." >&2; exit 1; }
    QEMU_ARGS=(-m 4096 -smp 2 -cdrom "$ISO" -boot d)
    ;;
  *)
    echo 'ISO filename must identify its architecture with arm64 or amd64.' >&2
    exit 2
    ;;
esac

if [[ -e /dev/kvm ]]; then
  QEMU_ARGS=(-enable-kvm "${QEMU_ARGS[@]}")
else
  echo 'No /dev/kvm; running QEMU with software emulation.' >&2
fi

exec timeout --foreground "${TIMEOUT_SECONDS}s" "$QEMU" "${QEMU_ARGS[@]}"
