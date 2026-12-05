# Build the full Leopard Linux ISO

The requested output is an amd64 Debian Bookworm live ISO. Build it on a native amd64 Debian 12/Ubuntu amd64 machine. The current sandbox is ARM64; its `live-build` package refuses to bootstrap the foreign amd64 chroot even when QEMU user emulation is installed.

Install prerequisites on the amd64 builder:

```bash
sudo apt update
sudo apt install live-build xorriso debootstrap squashfs-tools dosfstools mtools \
  grub-pc-bin grub-efi-amd64-bin git curl ca-certificates
```

Copy this project to the builder, then run:

```bash
cd ~/leopard-linux
./scripts/fetch-sources.sh
./scripts/stage-assets.sh
./scripts/fetch-debian-netinst.sh
sudo ./scripts/build-live-iso.sh
```

The resulting ISO is written to:

```text
base-iso/leopard-linux-bookworm-amd64.iso
```

The generated system includes the light and dark Leopard GTK themes, Plymouth theme, Cairo-Dock theme, GTK/Qt menu environment, LightDM greeter defaults, XFCE/Xfwm4 defaults, dock autostart, and a first-login appearance wizard.

To test it on a machine with QEMU/KVM:

```bash
./scripts/test-iso.sh
```

This project does not include Apple proprietary fonts, wallpapers, logos, or sounds. If you own or are licensed to redistribute those assets, add them to the corresponding `desktop/` and `sound/` directories before staging. Otherwise the build uses neutral replacements and the open-source upstream theme assets.
