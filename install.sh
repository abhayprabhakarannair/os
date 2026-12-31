#!/usr/bin/env bash
# Run from the NixOS USB, see docs/install.md
set -euo pipefail
[ "$EUID" = 0 ] || exec sudo bash "$0"
cd "$(dirname "$0")"
[ -d /sys/firmware/efi ] || { echo "Boot the USB in UEFI mode."; exit 1; }

ask_password() {
  local IFS= first second
  while
    read -rsp "$1: " first || exit; echo >&2
    read -rsp "Again: " second || exit; echo >&2
    [ -z "$first" ] || [ "$first" != "$second" ]
  do echo "Empty or different, try again." >&2; done
  printf %s "$first"
}

export NIX_CONFIG="experimental-features = nix-command flakes"
flake="path:$PWD"
sbctl() { nix run --inputs-from "$flake" nixpkgs#sbctl -- "$@"; }

# Questions
echo "Hosts: $(ls -m hosts)"
until read -rp "Host (new name for a new machine): " host && [[ $host =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; do :; done
config="hosts/$host/default.nix"

if [ -e "$config" ]; then
  disk=$(grep -o '/dev/[^"]*' "$config")
else
  echo "New host. Disk to wipe:"
  mapfile -t disks < <(lsblk -dnpo NAME,SIZE,MODEL,TRAN -e 7,11 | grep -vE 'usb *$|zram')
  select disk in "${disks[@]}"; do [ -z "$disk" ] || break; done
  disk=${disk%% *}
  id=$(find /dev/disk/by-id -lname "*/${disk##*/}" | sort | head -n 1)
  disk=${id:-$disk}
fi

name=$(nix eval --raw --file user.nix name)
login_password=$(ask_password "Login password for $name")
disk_password=$(ask_password "Disk password")

lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "$disk"
read -rp "Wipe this disk? Type yes: " answer
[ "$answer" = yes ]

# Everything below runs unattended
if [ ! -e "$config" ]; then
  mkdir -p "hosts/$host"
  nixos-generate-config --no-filesystems --show-hardware-config > "hosts/$host/hardware.nix"
  release=$(nix eval --raw --inputs-from "$flake" nixpkgs#lib.trivial.release)
  cat > "$config" <<NIX
{
  imports = [./hardware.nix];

  disko.devices.disk.main.device = "$disk";

  system.stateVersion = "$release"; # Version at first install
}
NIX
  git add "hosts/$host"
fi

# Anything that can fail without the disk goes before the wipe
nix eval --raw "$flake#nixosConfigurations.$host.config.system.build.toplevel.drvPath" > /dev/null
sbctl create-keys

printf '%s\n' "$disk_password" "$disk_password" |
  nix run --inputs-from "$flake" disko -- --mode destroy,format,mount --yes-wipe-all-disks --flake "$flake#$host"

mkdir -p /mnt/var/lib
cp -aT /var/lib/sbctl /mnt/var/lib/sbctl

nixos-install --no-root-passwd --flake "$flake#$host"
cp -rT . /mnt/etc/nixos
printf '%s:%s\n' "$name" "$login_password" |
  nixos-enter --root /mnt --silent -c "chpasswd && chown -R $name: /etc/nixos"

setup_mode() { [ "$(od -An -tu1 -j4 /sys/firmware/efi/efivars/SetupMode-* | tr -d ' ')" = 1 ]; }
if ! setup_mode || ! sbctl enroll-keys --microsoft --ignore-immutable; then
  echo "Secure Boot keys not enrolled, see docs/install.md."
fi

read -rp "Done. Press Enter to reboot."
reboot
