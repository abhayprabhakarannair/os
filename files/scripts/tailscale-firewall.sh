#!/usr/bin/env bash
set -euo pipefail

# Lock down LAN/WAN to public (no high ports, no SSH), keep WireGuard UDP open for direct
# Tailscale connections, and trust tailnet peers on tailscale0.
if [[ "$(firewall-offline-cmd --get-default-zone)" != public ]]; then
    firewall-offline-cmd --set-default-zone=public
fi
firewall-offline-cmd --zone=public --remove-service-from-zone=ssh
firewall-offline-cmd --zone=public --add-port=41641/udp
firewall-offline-cmd --zone=trusted --add-interface=tailscale0
