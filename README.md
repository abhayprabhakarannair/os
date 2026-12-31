# NixOS config

NixOS with MangoWC, Home Manager, disk encryption and Secure Boot.

Install: [docs/install.md](docs/install.md)

## Run

In `/etc/nixos`:

```sh
sudo nixos-rebuild switch --flake .     # apply
nix flake update                        # update inputs
sudo nixos-rebuild switch --rollback    # undo
nix flake check --no-build              # check
```

These are read straight from `/etc/nixos`, no rebuild (undo with Git):

- [mango.conf](home/desktop/mango/mango.conf): shortcuts, window look. Applies on save.
- [menu.sh](home/desktop/menu.sh): Super + I menu. Applies on save.
- [init.el](home/apps/emacs/init.el): Emacs. Applies on next start.

Wallpaper: put images in `~/Pictures/walls`, then **Super + I**, Wallpaper. The lock screen uses it too.

Boot menu: hold **Space** at startup.

## Layout

| Path | Contents |
| --- | --- |
| [user.nix](user.nix) | User name, email, time zone |
| [hosts/](hosts) | One folder per machine: disk, drivers, screen scale |
| [system/](system) | Boot, disk layout, network, login |
| [home/default.nix](home/default.nix) | Installed and default apps |
| [home/apps/](home/apps) | App settings |
| [home/desktop/](home/desktop) | Font, launcher, notifications, clipboard, menu, lock |
| [home/desktop/mango/](home/desktop/mango) | Shortcuts, window manager |
| [themes/](themes) | Colors |

New files need `git add` before Nix sees them.

## Shortcuts

| Keys | Action |
| --- | --- |
| **Caps Lock** | Ctrl |
| **Super + I** | Menu: status, settings, power |
| **Super + Enter** | Terminal |
| **Super + E** | Files |
| **Super + C** | Emacs |
| **Super + B** | Browser |
| **Super + Space** | Launcher |
| **Super + V** | Clipboard history |
| **Super + L** | Lock |
| **Super + Q** | Close window |
| **Super + T** | Float window |
| **Print Screen** | Screenshot |
| **Shift + Print Screen** | Screenshot of an area |
