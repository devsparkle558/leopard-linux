#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
BUILD="$ROOT/build"
CHROOT="$BUILD/chroot"
FLAVOR=${FLAVOR:-classic}
EXTRAS=${EXTRAS:-none}
OUT="$ROOT/base-iso/leopard-linux-bookworm-${FLAVOR}-arm64"
[ "$EXTRAS" = none ] || OUT="${OUT}-${EXTRAS}"
OUT="${OUT}.iso"
STAGE="$BUILD/manual-iso"
EFI_IMG="$BUILD/arm64-efi.img"
EFI_BIN="$BUILD/BOOTAA64.EFI"

[[ -d "$CHROOT" ]] || { echo "Missing completed build chroot: $CHROOT" >&2; exit 1; }
if [[ "$(id -u)" -ne 0 ]]; then
  sudo chown "$(id -u):$(id -g)" "$BUILD"
fi
command -v grub-mkstandalone >/dev/null || { echo 'grub-mkstandalone is required.' >&2; exit 1; }
command -v mcopy >/dev/null || { echo 'mtools/mcopy is required.' >&2; exit 1; }
command -v xorriso >/dev/null || { echo 'xorriso is required.' >&2; exit 1; }

sudo rm -rf "$STAGE" "$EFI_IMG" "$EFI_BIN"
mkdir -p "$STAGE/live" "$STAGE/boot/grub" "$STAGE/EFI/BOOT" "$ROOT/base-iso"

# The kernel and initrd stay outside the squashfs, as required by live-boot.
cp "$CHROOT/boot/vmlinuz-"* "$STAGE/live/vmlinuz"
cp "$CHROOT/boot/initrd.img-"* "$STAGE/live/initrd.img"

cat > "$STAGE/boot/grub/grub.cfg" <<'EOF'
insmod iso9660
insmod search
insmod search_label
insmod serial
serial --unit=0 --speed=115200
terminal_input console serial
terminal_output console serial
search --no-floppy --label LEOPARD_ARM64 --set=root
set timeout=5
set default=0
menuentry 'Leopard Linux ARM64 (VM test)' {
    linux /live/vmlinuz boot=live components username=leopard locales=en_US.UTF-8 keyboard-layouts=us console=ttyAMA0,115200
    initrd /live/initrd.img
}
EOF

# Exclude runtime pseudo-filesystems and the kernel files duplicated outside.
sudo mksquashfs "$CHROOT" "$STAGE/live/filesystem.squashfs" -comp zstd -e boot dev proc sys run tmp -noappend

# Build a standalone ARM64 UEFI executable containing the GRUB configuration.
sudo grub-mkstandalone -O arm64-efi -o "$EFI_BIN" --locales='' --fonts='' \
  --modules='iso9660 search search_label serial' \
  "boot/grub/grub.cfg=$STAGE/boot/grub/grub.cfg"

# Put the EFI executable in a small FAT image.
sudo dd if=/dev/zero of="$EFI_IMG" bs=1M count=16 status=none
sudo mkfs.vfat -F 16 -n EFI "$EFI_IMG" >/dev/null
sudo mmd -i "$EFI_IMG" ::/EFI ::/EFI/BOOT
sudo mcopy -i "$EFI_IMG" "$EFI_BIN" ::/EFI/BOOT/BOOTAA64.EFI
sudo cp "$EFI_IMG" "$STAGE/efi.img"

# Create an EFI-bootable ISO. Use UEFI firmware in the ARM64 VM.
sudo xorriso -as mkisofs -iso-level 3 -volid LEOPARD_ARM64 \
  -eltorito-platform efi -eltorito-boot efi.img -no-emul-boot \
  -append_partition 2 0xef "$EFI_IMG" -appended_part_as_gpt \
  -output "$OUT" "$STAGE" >/dev/null
if [[ "$(id -u)" -ne 0 ]]; then
  sudo chown "$(id -u):$(id -g)" "$OUT"
  sudo rm -f "$OUT.sha256"
fi
sha256sum "$OUT" > "$OUT.sha256"
cat "$OUT.sha256"
if [[ "$(id -u)" -ne 0 ]]; then
  sudo chown -R "$(id -u):$(id -g)" "$STAGE" "$EFI_IMG" "$EFI_BIN" "$OUT.sha256"
fi
printf 'ISO written to %s\n' "$OUT"
