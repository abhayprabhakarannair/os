# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

The images for all my devices, built with [BlueBuild](https://blue-build.org) on Universal Blue. It replaces [murdock](https://github.com/abhayprabhakarannair/murdock), which only served `daredevil`.

Each device has its own image, since devices can need different base images. Features go in one at a time, each in its own PR.

| Device | Recipe | Image | Base |
|---|---|---|---|
| daredevil | [`recipes/daredevil.yml`](recipes/daredevil.yml) | `ghcr.io/abhayprabhakarannair/daredevil` | `ublue-os/base-main` |

## Layout

- `recipes/<device>.yml`: one recipe per device. Its `name:` is the image name.
- `recipes/common/base.yml`: modules every device gets (today, image signing). Each device recipe pulls it in with `- from-file: common/base.yml`.
- `.github/workflows/build.yml`: builds every recipe listed in `matrix.recipe`, in parallel, signed with the same key.

To add a device, create `recipes/<device>.yml` with its own `base-image` and the `from-file` line, add it to `matrix.recipe`, and add a row to the table above.

## Install

From any Fedora Atomic system, using the device's image (daredevil here):

```bash
sudo bootc switch ghcr.io/abhayprabhakarannair/daredevil:latest
systemctl reboot
sudo bootc switch --enforce-container-sigpolicy ghcr.io/abhayprabhakarannair/daredevil:latest
systemctl reboot
```

The first switch is unsigned; it installs the signing policy for this image, and the second switch enforces it. Updates download in the background and apply on reboot; `sudo bootc rollback` goes back one.

## Verification

Images are signed with [cosign](https://github.com/sigstore/cosign), using the same key as murdock:

```bash
cosign verify --key cosign.pub ghcr.io/abhayprabhakarannair/daredevil
```
