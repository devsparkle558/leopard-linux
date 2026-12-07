#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
"$ROOT/scripts/check-builder.sh"
TARGET_ARCH=${TARGET_ARCH:-amd64}
FLAVOR=${FLAVOR:-classic}
EXTRAS=${EXTRAS:-none}
case "$FLAVOR" in classic|lite) ;; *) echo 'FLAVOR must be classic or lite' >&2; exit 2 ;; esac
case "$EXTRAS" in none|gaming|vm|full) ;; *) echo 'EXTRAS must be none, gaming, vm, or full' >&2; exit 2 ;; esac
[[ -d "$ROOT/work/staged" ]] || { echo 'Run fetch-sources.sh and stage-assets.sh first.' >&2; exit 1; }
rm -rf build
mkdir -p build/config/package-lists build/config/includes.chroot/usr/share/leopard-linux build/config/includes.chroot/etc/leopard-linux
sed "s/TARGET_ARCH/${TARGET_ARCH}/g" "config/package-manifest-${FLAVOR}.txt" > build/config/package-lists/leopard.list.chroot
cat config/package-manifest-security.txt >> build/config/package-lists/leopard.list.chroot
cat config/package-manifest-apps.txt >> build/config/package-lists/leopard.list.chroot
cat config/package-manifest-reporting.txt >> build/config/package-lists/leopard.list.chroot
if [ "$EXTRAS" = vm ] || [ "$EXTRAS" = full ]; then
  cat config/package-manifest-vm.txt >> build/config/package-lists/leopard.list.chroot
fi
if [ "$EXTRAS" = gaming ] || [ "$EXTRAS" = full ]; then
  if [ "$TARGET_ARCH" = amd64 ]; then
    cat config/package-manifest-windows-amd64.txt >> build/config/package-lists/leopard.list.chroot
    cat config/package-manifest-gaming-amd64.txt >> build/config/package-lists/leopard.list.chroot
  else
    cat config/package-manifest-gaming-arm64.txt >> build/config/package-lists/leopard.list.chroot
  fi
fi
printf '%s\n' "$FLAVOR" > build/config/includes.chroot/etc/leopard-linux/flavor
printf '%s\n' "$EXTRAS" > build/config/includes.chroot/etc/leopard-linux/extras
if [ "$TARGET_ARCH" = arm64 ]; then
  printf 'grub-efi-arm64-bin\n' >> build/config/package-lists/leopard.list.chroot
else
  printf 'grub-pc-bin\n' >> build/config/package-lists/leopard.list.chroot
fi
cp -a work/staged/. build/config/includes.chroot/usr/share/leopard-linux/
cp config/sources.list.bookworm build/config/includes.chroot/usr/share/leopard-linux/sources.list.bookworm
cp -a config/includes.chroot/. build/config/includes.chroot/
mkdir -p build/config/hooks/live
cp config/hooks/live/010-leopard-assets.hook.chroot build/config/hooks/live/
cd build
LB_BOOTSTRAP_ARGS=()
if [[ "$(dpkg --print-architecture)" != "$TARGET_ARCH" && "${ALLOW_FOREIGN_QEMU:-0}" = 1 ]]; then
  case "$TARGET_ARCH" in
    amd64)
      LB_BOOTSTRAP_ARGS=(--bootstrap-qemu-static /usr/bin/qemu-x86_64-static --bootstrap-qemu-arch amd64)
      ;;
    arm64)
      LB_BOOTSTRAP_ARGS=(--bootstrap-qemu-static /usr/bin/qemu-aarch64-static --bootstrap-qemu-arch arm64)
      ;;
  esac
fi
LB_CONFIG_ARGS=(
  --mode debian
  --distribution bookworm
  --architectures "$TARGET_ARCH"
  --mirror-bootstrap 'https://deb.debian.org/debian'
  --mirror-chroot 'https://deb.debian.org/debian'
  --mirror-chroot-security 'https://security.debian.org/debian-security'
  --mirror-binary 'https://deb.debian.org/debian'
  --mirror-binary-security 'https://security.debian.org/debian-security'
  --bootstrap-keyring debian-archive-keyring
  --keyring-packages debian-archive-keyring
  --archive-areas 'main contrib non-free non-free-firmware'
  --security false
  --linux-packages linux-image
  --linux-flavours "$TARGET_ARCH"
  --firmware-chroot false
  --binary-images "$([ "$TARGET_ARCH" = arm64 ] && printf tar || printf iso)"
  --bootloader "$([ "$TARGET_ARCH" = arm64 ] && printf grub || printf grub2)"
  --apt-indices false
  --memtest none
  --bootappend-live 'boot=live components username=leopard locales=en_US.UTF-8 keyboard-layouts=us'
  --iso-application 'Leopard Linux'
  --iso-volume 'LEOPARD_LINUX'
)
lb config "${LB_CONFIG_ARGS[@]}" "${LB_BOOTSTRAP_ARGS[@]}"
lb build
OUTPUT="$ROOT/base-iso/leopard-linux-bookworm-${FLAVOR}-${TARGET_ARCH}"
if [ "$EXTRAS" != none ]; then OUTPUT="${OUTPUT}-${EXTRAS}"; fi
if [ "$TARGET_ARCH" = arm64 ]; then
  cd "$ROOT"
  sudo env FLAVOR="$FLAVOR" EXTRAS="$EXTRAS" "$ROOT/scripts/wrap-arm64-iso.sh"
  printf 'ISO written to %s\n' "${OUTPUT}.iso"
  exit 0
fi
mv -f ./*.iso "${OUTPUT}.iso"
printf 'ISO written to %s\n' "${OUTPUT}.iso"
