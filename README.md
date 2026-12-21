# os &nbsp; [![bluebuild build badge](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml/badge.svg)](https://github.com/abhayprabhakarannair/os/actions/workflows/build.yml)

Images for my devices, built with [BlueBuild](https://blue-build.org).

| Device | Image |
|---|---|
| daredevil | `ghcr.io/abhayprabhakarannair/daredevil` |

## Install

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
