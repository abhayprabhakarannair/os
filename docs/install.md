# Install

Needs: UEFI machine, NixOS USB, internet.

1. Firmware: Secure Boot on, "Reset to Setup Mode". Not "Clear All Secure Boot Keys".
2. Boot the NixOS USB and run:

   ```bash
   nmtui                                   # Wi-Fi
   git clone https://github.com/abhayprabhakarannair/os
   nano os/user.nix                        # User name, email, time zone
   bash os/install.sh
   ```

   It asks for the host, login password (lock screen, `sudo`) and disk password (every boot), then wipes the disk and installs.
   A new host name also asks for the disk and creates `hosts/NAME`.

3. GitHub, pick SSH and `github.pub`, then save the key to the repo:

   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/github
   gh auth login -s admin:ssh_signing_key
   gh ssh-key add ~/.ssh/github.pub --type signing
   cd /etc/nixos
   echo "$(git config user.email) $(cat ~/.ssh/github.pub)" >> home/apps/ssh/allowed_signers
   git commit -am "Add key"
   git push
   ```

Optional: `bootctl status` (shows Secure Boot), `fprintd-enroll`, `sudo tailscale up --ssh`.

## Secure Boot not enrolled

If the USB doesn't boot in Setup Mode, install with Secure Boot off. Then boot NixOS in Setup Mode and run:

```bash
sudo sbctl enroll-keys --microsoft --ignore-immutable
reboot                                  # turn Secure Boot on
```
