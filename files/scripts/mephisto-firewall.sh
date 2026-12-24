#!/usr/bin/env bash
set -euo pipefail

# Allow direct Tailscale connections. homelab's firewall role decides what the tailnet can reach,
# so tailscale0 isn't trusted here. SSH stays open on public as the only way into a new VM.
firewall-offline-cmd --zone=public --add-port=41641/udp
