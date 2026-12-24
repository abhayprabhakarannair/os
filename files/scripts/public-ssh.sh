#!/usr/bin/env bash
set -euo pipefail

# A cloud VM has no local console login, so SSH must work before Tailscale is set up.
firewall-offline-cmd --zone=public --add-service=ssh
