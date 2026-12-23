#!/usr/bin/env bash
set -euo pipefail

# Lock down LAN/WAN to public (no high ports, no SSH), keep WireGuard UDP open for direct
# Tailscale connections, and trust tailnet peers on tailscale0.
firewall-offline-cmd --set-default-zone=public
firewall-offline-cmd --zone=public --remove-service-from-zone=ssh
firewall-offline-cmd --zone=public --add-port=41641/udp
firewall-offline-cmd --zone=trusted --add-interface=tailscale0
