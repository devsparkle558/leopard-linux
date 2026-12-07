# Leopard Linux

A Debian 12 Bookworm + XFCE desktop configuration inspired by Mac OS X 10.5 Leopard.

This repository is deliberately split into **source assets**, **staging**, and **image building**. It does not overwrite the host system. The scripts stage files under `work/` and require an explicit `sudo` step only when installing packages or producing a privileged chroot.

## Current status

- Debian 12.9.0 amd64 netinst download and SHA-512 verification: implemented.
- Production profiles: `classic` and `lite`, each selectable for `amd64` or `arm64`.
- Light OS X Leopard GTK theme: fetched and staged.
- Dark OS X Leopard GTK theme: fetched and staged as an optional theme; it is primarily KDE-targeted upstream.
- macOS-like Plymouth theme: fetched and staged.
- Cairo-Dock Sierra-style theme: fetched and staged.
- Full XFCE skin integration: implemented for GTK defaults, Xfwm4 compositor/window layout, LightDM greeter defaults, global-menu environment variables, Cairo-Dock autostart, Plymouth activation, and first-login setup.
- ISO build: reproducible profile/architecture-aware `live-build` path plus a manual ARM64 EFI wrapper for this legacy builder environment. The rebuilt Classic Full and Lite ARM64 images have passed AAVMF/QEMU kernel and live-boot smoke tests.
- Multilingual locale generation, Noto font coverage, safe startup sound fallback, and GitHub Actions release workflow: implemented.
- Actual host installation: not performed from this sandbox. `debian-installer-launcher` is present as a launcher, but a complete installer flow is not bundled or validated end-to-end yet.
- Everyday applications: Firefox ESR, Synaptic/PackageKit software management, AppStream metadata, and manual Debian crash reporting tools.
- Optional full profile: QEMU/KVM, libvirt, virt-manager, UEFI firmware, Wine/Winetricks on amd64, and gaming/Vulkan tools with ARM64-safe alternatives.

## Quick start

```bash
cd ~/leopard-linux
./scripts/fetch-sources.sh
./scripts/stage-assets.sh
TARGET_ARCH=amd64 FLAVOR=classic ./scripts/check-builder.sh
```

To download the requested Debian installer and verify it:

```bash
./scripts/fetch-debian-netinst.sh
```

To build a live ISO on a Debian/Ubuntu build machine:

```bash
sudo TARGET_ARCH=amd64 FLAVOR=classic ./scripts/build-live-iso.sh
```

For a fuller install-ready image with virtualization, Wine on amd64, and gaming tools:

```bash
sudo TARGET_ARCH=amd64 FLAVOR=classic EXTRAS=full ./scripts/build-live-iso.sh
```

`EXTRAS=full` is architecture-aware: the amd64 build includes Wine/Winetricks, while the arm64 build omits packages that Debian does not provide there and keeps Vulkan/GameMode support where available. The live ISO boots directly; GUI tools are available after login so normal users do not need a shell for routine application installation.

The build script installs no packages silently. It stops with the exact packages needed if `live-build`, `xorriso`, or related tooling is missing.

The generated Classic image is intended to boot into a Leopard-like XFCE session: Aqua GTK styling, top-panel menu integration where applications support it, a bottom Cairo-Dock, left-side window controls, a dark/light first-login choice, multilingual locales, and a macOS-inspired Plymouth screen. The Lite image uses Openbox/LXPanel/PCManFM instead of Cairo-Dock to remain usable on low-memory hardware. These are Debian desktop skins, not modified Apple operating systems.

The normal builder remains native-architecture-only. `ALLOW_FOREIGN_QEMU=1` is an explicit experimental escape hatch for attempting an amd64 build from ARM64; it is not a release guarantee and requires a separate native or system-emulated validation before publication. The current sandbox attempt reached Debian bootstrap but hit a qemu-user SIGSEGV while configuring `passwd`, so no amd64 ISO is published.

## Important limitations

The supplied netinst image is an installer, not a live-image customization base. The reproducible ISO path therefore uses Debian `live-build` and the Bookworm package repositories. The netinst is retained in `base-iso/` for VM installation testing and reference.

A true global menu is not universal across applications. GTK applications are the best case; Electron, Qt, Flatpak, and sandboxed applications may not export menus correctly. The theme layer also cannot legally redistribute Apple artwork, fonts, or proprietary sounds. Add only assets for which you have permission.

Crash and bug reporting is manual and consent-based. `reportbug` can prepare a Debian report with logs when the user launches it; the system does not silently upload personal data or promise instant fixes by Debian maintainers. `leopard-security-audit` is available for local diagnostics.

## Layout

```text
base-iso/       Debian installer and checksums
boot/           Plymouth and systemd assets
hardware/       firmware, driver, and udev notes
desktop/        GTK/Xfwm, icons, dock, and panel assets
sound/          user-supplied audio assets
oobe/           first-login setup wizard
config/         package list, live-build hook, system defaults, and image includes
scripts/        fetch, stage, build, and test helpers
work/           generated downloads and staging; ignored by git
```
