{
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  imports = [
    ./apps/emacs
    ./apps/fish.nix
    ./apps/git.nix
    ./apps/kitty.nix
    ./apps/languages.nix
    ./apps/librewolf
    ./apps/mpv.nix
    ./apps/ssh
    ./desktop
  ];

  home.stateVersion = osConfig.system.stateVersion;

  home.packages = [
    pkgs.brightnessctl
    pkgs.google-chrome
    pkgs.imv
    pkgs.pavucontrol
    pkgs.toolbox
    pkgs.unstable.claude-code
    pkgs.unstable.codex
    pkgs.unstable.t3code
    pkgs.unstable.antigravity-cli
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/plain" = "emacs.desktop";
      "text/html" = "librewolf.desktop";
      "application/pdf" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
      "application/x-terminal-emulator" = "kitty.desktop";
      "inode/directory" = "thunar.desktop";
    }
    // lib.genAttrs (map (type: "image/${type}") [
      "avif"
      "gif"
      "heic"
      "jpeg"
      "png"
      "svg+xml"
      "webp"
    ]) (_: "imv-dir.desktop");
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo.type = "none";
      modules = [
        "title"
        "separator"
        "os"
        "kernel"
        "uptime"
        "wm"
        "memory"
        "disk"
        "battery"
      ];
    };
  };

}
