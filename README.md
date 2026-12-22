# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

Images for my devices, built with [BlueBuild](https://blue-build.org).

| Device | Image | Installer |
|---|---|---|
| daredevil | `ghcr.io/abhayprabhakarannair/daredevil` | [Download](https://github.com/abhayprabhakarannair/os/releases/tag/daredevil-installer) |

daredevil is based on Fedora bootc and runs MangoWC with Quickshell, behind a greetd login with a Quickshell greeter. Everything under `$HOME` comes from the dotfiles. The image includes Wi-Fi, Bluetooth, PipeWire, hardware video drivers, Firefox, Flathub, and Distrobox. Firewalld is enabled; SSH is off by default.

The image is tuned for a ThinkPad E14 Gen 6 (Ryzen 7 7735U) and ships firmware only for its AMD and Realtek hardware. Booting shows Fedora's splash instead of console messages. Press Esc at the splash to see them, or press Esc right after power-on for the GRUB menu.

## Install

Write the device's ISO to a USB stick and boot it. The installer needs internet to download the exact OS image verified when the ISO was built. After install, signed updates track `latest` and are staged for the next reboot. Rebuild the ISO from Actions → iso → Run workflow.

On first login, a terminal helps you connect to Wi-Fi, applies the dotfiles, and then starts the desktop.

The installer does not enroll an encrypted disk for TPM2 unlock; run `ujust setup-luks-tpm-unlock` after the first boot.

To build an offline installer, run the following from this repository with `podman`, `skopeo`, and `cosign` available to root:

```bash
tools/offline-iso daredevil
```

The offline installer includes the verified image and needs no internet during installation.
The build caches verified images by digest in `/var/cache/os-offline-iso` (set `OFFLINE_ISO_CACHE` when running as root to change it). Remove old digest directories to reclaim space. Each build writes an ISO checksum and image provenance next to the ISO. The build stages temporary files in `/var/tmp` by default. To use a volume with more free space, run `sudo TMPDIR=/path/to/staging tools/offline-iso daredevil`.

To switch from another Fedora Atomic system, first verify the exact image using `skopeo` and `cosign`:

```bash
image=$(tools/verified-image ghcr.io/abhayprabhakarannair/daredevil:latest) &&
  sudo bootc switch "$image" &&
  systemctl reboot
```

After booting into daredevil, switch to the signed update channel:

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/daredevil:latest &&
  systemctl reboot
```

## Commands

| Command | What it does |
|---|---|
| `ujust update` | Updates the OS image, Flatpaks, and Distrobox containers. Reboot to use the new OS image. |
| `ujust setup-luks-tpm-unlock` | Unlocks the encrypted root disk with the TPM at boot, optionally with a PIN. The passphrase keeps working. |
| `ujust remove-luks-tpm-unlock` | Removes TPM2 unlock. |

## Verify

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/daredevil
```
