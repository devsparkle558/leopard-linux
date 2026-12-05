# Source and compatibility notes

## Verified upstream assets

- **OS X Leopard GTK** — [B00merang-Project/OS-X-Leopard](https://github.com/B00merang-Project/OS-X-Leopard). The repository contains GTK 2, GTK 3, GTK 3.20, GTK 4, and desktop-specific directories. Its README says to extract the release archive into `~/.themes`. License shown by GitHub: GPL-3.0.
- **OS X Leopard Dark** — [JoseskVolpe/OS-X-Leopard-Dark](https://github.com/JoseskVolpe/OS-X-Leopard-Dark). The README says it was made for KDE Plasma and may work elsewhere, and calls out GTK 3.20+ plus Murrine/Pixmap engines. Treat it as optional on XFCE.
- **Plymouth** — [fathyar/mac-plymouth](https://github.com/fathyar/mac-plymouth). Its install instructions copy the `mac/` theme into `/usr/share/plymouth/themes`, select it with `update-alternatives`, then rebuild the initramfs.
- **Cairo-Dock** — [btd1337/Cairo-Dock-macOS-Sierra-Style](https://github.com/btd1337/Cairo-Dock-macOS-Sierra-Style). It expects Cairo-Dock and recommends a compatible icon pack. The project includes theme configuration, launchers, indicators, images, and sounds.

## Debian image

The requested [Debian 12.9.0 amd64 archive](https://cdimage.debian.org/mirror/cdimage/archive/12.9.0/amd64/iso-cd/) lists `debian-12.9.0-amd64-netinst.iso` at approximately 632 MiB and provides SHA-512 checksum files. A netinst image is an installer with a small core package set; it is not itself a customized live desktop image. The project therefore keeps it for installation/VM testing and uses `live-build` for the reproducible customized ISO.

## Design decisions

1. Keep third-party themes under project-controlled source and staging directories. Do not copy them into `/usr/share` during development.
2. Install the light Leopard theme as the default candidate. Keep the dark theme selectable, not default, because the upstream compatibility warning is real.
3. Use Plymouth's standard alternative mechanism and rebuild initramfs only inside the target image or installed system.
4. Keep Apple logos, fonts, wallpapers, and sounds out of the repository unless the user has redistribution rights. The project can reference user-supplied assets under `sound/` and `desktop/wallpapers/`.
5. Treat global menu as best-effort. GTK applications should be tested individually; non-GTK applications may require application-specific support.
