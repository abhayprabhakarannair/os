# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

| Device | Image | Installer |
|---|---|---|
| daredevil | `ghcr.io/abhayprabhakarannair/daredevil` | [Download](https://github.com/abhayprabhakarannair/os/releases/tag/daredevil-installer) |
| devil | `ghcr.io/abhayprabhakarannair/devil` | [Download](https://github.com/abhayprabhakarannair/os/releases/tag/devil-installer) |

daredevil is a Fedora bootc image built with [BlueBuild](https://blue-build.org). It runs MangoWC and Quickshell and ships firmware for the AMD and Realtek hardware in the ThinkPad E14 Gen 6 (Ryzen 7 7735U). Firewalld defaults to `public` with `ssh` removed and `41641/udp` added for direct Tailscale connections (keeping the zone's other defaults such as `dhcpv6-client` / `mdns`), while `tailscale0` is trusted for tailnet access. SSH is off by default. Press Esc during the splash for boot messages, or during the GRUB timeout for the boot menu.

devil is a couch gaming PC image based on Bazzite Deck (`ghcr.io/ublue-os/bazzite-deck:stable`) for AMD hardware. It boots into Steam Game Mode with Bazzite's default desktop as a fallback, layers `chezmoi` and `syncthing`, and enables Tailscale. Firewalld defaults to `public` with `ssh` removed and `41641/udp` added for direct Tailscale connections (keeping the zone's other defaults such as `dhcpv6-client` / `mdns`), while `tailscale0` is trusted for tailnet access. SSH is off by default. For always-running user services or Podman Quadlets that survive Game Mode ↔ Desktop switches, run `loginctl enable-linger "$USER"` once after first boot.

## Install

Boot from a USB stick written with the ISO. The online installer downloads the image digest verified when the ISO was built. After installation, signed updates track `latest` and take effect on reboot. Rebuild the online ISO from Actions → iso → Run workflow.

On `daredevil`, first login opens a terminal that helps you connect to Wi-Fi, applies the dotfiles, and then starts the desktop.

To enable TPM2 unlock for an encrypted root disk, run `ujust setup-luks-tpm-unlock` after first boot.

## Build an offline ISO

Run from this repository with `podman`, `skopeo`, and `cosign` available to root:

```bash
tools/offline-iso daredevil # or devil
```

Each build prints the ISO path and puts the ISO, checksum, and provenance in a new directory under `out/`. Pass an output directory as the second argument to override `out/`.

The image cache defaults to `/var/cache/os-offline-iso`. Set `OFFLINE_ISO_CACHE` as root to override it. Remove old digest and build directories to reclaim space. To stage the build on another volume, run `sudo TMPDIR=/path/to/staging tools/offline-iso daredevil`.

## Switch from Fedora Atomic

Verify and switch to the exact image using `skopeo` and `cosign` (replace `daredevil` with `devil` for the gaming PC):

```bash
image=$(tools/verified-image ghcr.io/abhayprabhakarannair/daredevil:latest) &&
  sudo bootc switch "$image" &&
  systemctl reboot
```

After booting into the image, switch to the signed update channel:

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/daredevil:latest &&
  systemctl reboot
```

## Commands (`daredevil`)

`devil` ships Bazzite's built-in `ujust` (including `ujust update`, `ujust setup-luks-tpm-unlock`, and `ujust remove-luks-tpm-unlock`).

| Command | What it does |
|---|---|
| `ujust update` | Updates the OS image, Flatpaks, and Distrobox containers. Reboot to use the new OS image. |
| `ujust setup-luks-tpm-unlock` | Unlocks the encrypted root disk with the TPM at boot, optionally with a PIN. The passphrase keeps working. |
| `ujust remove-luks-tpm-unlock` | Removes TPM2 unlock. |

## Verify

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/daredevil
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/devil
```
