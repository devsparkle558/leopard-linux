#!/usr/bin/env bash
set -Eeuo pipefail
missing=()
target_arch=${TARGET_ARCH:-amd64}
host_arch=$(dpkg --print-architecture 2>/dev/null || uname -m)
for cmd in git curl live-build lb xorriso; do
  command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if [[ ! -r /usr/share/keyrings/debian-archive-keyring.gpg ]]; then
  missing+=("debian-archive-keyring")
fi
if ((${#missing[@]})); then
  echo 'Missing builder commands:' >&2
  printf '  %s\n' "${missing[@]}" >&2
  echo >&2
  echo 'On Debian/Ubuntu, install the build prerequisites with:' >&2
  echo '  sudo apt update && sudo apt install live-build xorriso debootstrap squashfs-tools dosfstools mtools grub-pc-bin grub-efi-amd64-bin git curl ca-certificates debian-archive-keyring' >&2
  exit 1
fi
if [[ "$host_arch" != "$target_arch" ]]; then
  echo "This build targets $target_arch but the builder is $host_arch." >&2
  echo 'This live-build version skips foreign-architecture bootstrap; use a native amd64 Debian/Ubuntu builder for the requested ISO.' >&2
  echo 'Set TARGET_ARCH only when you intentionally want a matching native architecture build.' >&2
  exit 2
fi
echo 'Builder prerequisites are present.'
