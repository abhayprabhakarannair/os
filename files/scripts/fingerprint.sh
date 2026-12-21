#!/usr/bin/env bash
set -euo pipefail

rpm -q fprintd fprintd-pam
authselect enable-feature with-fingerprint
