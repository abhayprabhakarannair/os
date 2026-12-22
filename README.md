# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

Images for my devices, built with [BlueBuild](https://blue-build.org).

| Device | Image | Installer |
|---|---|---|
| daredevil | `ghcr.io/abhayprabhakarannair/daredevil` | [daredevil.iso](https://github.com/abhayprabhakarannair/os/releases/tag/daredevil-installer) |

daredevil runs MangoWC with Quickshell, behind a greetd login with a Quickshell greeter. Everything under `$HOME` comes from the dotfiles.

## Install

Write the device's ISO to a USB stick and boot it. It needs internet while installing, and switches to the signed image before the first boot. Rebuild it from Actions → iso → Run workflow.

Offline installer, built locally with image-builder (about 4.5 GB, too big for a GitHub release):

```bash
tools/offline-iso daredevil
```

From another Fedora Atomic system:

```bash
sudo bootc switch ghcr.io/abhayprabhakarannair/daredevil:latest
systemctl reboot
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/daredevil:latest
systemctl reboot
```

## Verify

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/daredevil
```
