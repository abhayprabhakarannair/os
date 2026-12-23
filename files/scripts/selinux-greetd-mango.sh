#!/usr/bin/env bash
set -euo pipefail

te="/usr/share/selinux/daredevil/daredevil-greetd-mango.te"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

checkmodule -M -m -o "$tmpdir/daredevil-greetd-mango.mod" "$te"
semodule_package -o "$tmpdir/daredevil-greetd-mango.pp" -m "$tmpdir/daredevil-greetd-mango.mod"
semodule -i "$tmpdir/daredevil-greetd-mango.pp"
