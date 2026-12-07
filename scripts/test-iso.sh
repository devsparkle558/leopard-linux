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
    QEMU_ARGS=(-M virt -cpu max -m 2048 -smp 2 -cdrom "$ISO" -boot d -nographic)
    firmware=''
    for candidate in /usr/share/AAVMF/AAVMF_CODE.no-secboot.fd /usr/share/AAVMF/AAVMF_CODE.fd /usr/share/qemu-efi-aarch64/QEMU_EFI.fd /usr/share/edk2/aarch64/QEMU_EFI.fd; do
      if [[ -r "$candidate" ]]; then
        firmware="$candidate"
        break
      fi
    done
    [[ -n "$firmware" ]] || { echo 'ARM64 UEFI firmware is required for this smoke test.' >&2; exit 1; }
    QEMU_ARGS+=(-bios "$firmware")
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

LOG=$(mktemp)
trap 'rm -f "$LOG"' EXIT
set +e
timeout --foreground "${TIMEOUT_SECONDS}s" "$QEMU" "${QEMU_ARGS[@]}" 2>&1 | tee "$LOG"
status=${PIPESTATUS[0]}
set -e

if grep -Eiq "error: file .*(/live/)?(vmlinuz|initrd).*not found|Failed to boot both" "$LOG"; then
  echo 'ISO smoke test failed: GRUB could not load the live kernel/initramfs.' >&2
  exit 1
fi

if ! grep -Eiq 'Loading Linux|Linux version|live-boot|systemd\[' "$LOG"; then
  echo 'ISO smoke test failed: no kernel or live-system progress was observed.' >&2
  exit 1
fi

if [[ "$status" -eq 124 ]]; then
  echo "ISO smoke test passed: kernel/live boot reached the timeout (${TIMEOUT_SECONDS}s)."
  exit 0
fi
exit "$status"
