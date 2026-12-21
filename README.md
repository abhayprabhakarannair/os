# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

The image every one of my devices runs, built with [BlueBuild](https://blue-build.org) on Universal Blue's `base-main`. It replaces [murdock](https://github.com/abhayprabhakarannair/murdock), which only served `daredevil`.

Right now it is a bare base: Universal Blue's `base-main` plus image signing, and nothing else. Features go in one at a time, each in its own PR.

## Install

From any Fedora Atomic system:

```bash
sudo bootc switch ghcr.io/abhayprabhakarannair/os:latest
systemctl reboot
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/os:latest
systemctl reboot
```

The first switch is unsigned; it installs the signing policy for this image, and the second switch enforces it. `latest` follows Universal Blue's current Fedora. Updates download in the background and apply on reboot; `sudo bootc rollback` goes back one.

## Verification

Images are signed with [cosign](https://github.com/sigstore/cosign), using the same key as murdock:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/os
```
