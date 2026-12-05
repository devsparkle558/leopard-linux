# Production plan

## Flavors

**Classic** is the full Leopard-like XFCE edition with Cairo-Dock and the global menu. Use it with at least 2 GB RAM; 4 GB is the sane daily-driver target.

**Lite** uses Openbox, LXPanel, and PCManFM. It keeps the GTK/Aqua styling and lightweight Leopard-inspired layout while removing Cairo-Dock and most desktop effects. It is intended for 512 MB-class machines. A machine with only 467 MB can boot a carefully configured Lite image, but modern browsers and large applications will still need more RAM. No desktop distribution can honestly promise a comfortable modern workflow at 467 MB.

Each flavor is built separately for `amd64` and `arm64`. There is no universal ISO that boots both CPU architectures.

## Updates

The image uses Debian Bookworm repositories and includes `apt`, NetworkManager, certificates, firmware packages, and normal Debian package metadata. After installation:

```bash
sudo apt update
sudo apt full-upgrade
```

The generated image deliberately does not pin users to a frozen local package mirror. It should receive ordinary Debian updates after installation.

## Languages

The image enables locale generation for English, Hebrew, Arabic, German, French, Spanish, Italian, Portuguese, Russian, Ukrainian, Polish, Turkish, Hindi, Japanese, Korean, and Simplified/Traditional Chinese. Fonts include Noto Latin, CJK, and emoji coverage. Translation completeness still depends on each Debian application; “all languages” is not something a desktop theme can guarantee.

## Installation

The Live image includes `debian-installer-launcher` where available. A production release should also be tested with the Debian netinst installer, because the legacy live-build version used in this project has architecture-specific bootloader limitations. Installation must be tested on real UEFI hardware and in QEMU before public release.

## Sound

Startup playback is optional and failure-safe. Add licensed files under `sound/` with names such as `startup.ogg` or `alert.ogg`; the runtime helper falls back to the freedesktop sound theme and never blocks login. Apple proprietary sounds are not included.

## Security baseline

The production profiles include UFW/nftables, AppArmor, unattended security updates, `needrestart`, audit tooling, conservative sysctl settings, earlyoom, Debian security metadata, and ClamAV tools. ClamAV is not a magic desktop antivirus and a full daemon scan can hurt low-RAM systems, so the image ships a safe `leopard-security-audit` command and does not launch a boot-time full-disk scan.

Security is layered: keep the system updated, use least privilege, do not run random installers as root, and treat antivirus results as one signal. No package can guarantee immunity from malware.

## Windows apps and games

The optional `EXTRAS=gaming` build adds Wine, Winetricks, GameMode, MangoHud, Vulkan tools, and Mesa drivers. It is intentionally not in the default Lite image. Wine compatibility is strongest on amd64; ARM64 requires a compatible translation/emulation stack and many Windows games will not work. Steam is not bundled because it is proprietary, large, and architecture/hardware dependent. Install it only from a supported source after checking the target architecture and GPU driver.

## GitHub releases

After enabling the GitHub connector, create a repository, push the source tree, and tag releases such as `v0.1.0`. GitHub Actions validates shell/configuration and builds Classic/Lite artifacts for both architectures on tag pushes. The release workflow attaches the generated ISO files.

This is a production path, not a promise of zero defects. Every release needs VM smoke tests, hardware tests, installer tests, suspend/audio/network tests, and a rollback plan.
