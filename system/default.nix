{
  config,
  lib,
  pkgs,
  user,
  ...
}:
{
  imports = [
    ./boot.nix
    ./desktop.nix
    ./disk.nix
    ./network.nix
  ];

  time.timeZone = user.timeZone;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  hardware.bluetooth.enable = true;
  services.fwupd.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  security.rtkit.enable = true;

  # Password first; empty Enter falls through to fingerprint (avoids keeping the sensor LED on)
  security.pam.services.login.fprintAuth = false;
  security.pam.services.hyprlock = {
    fprintAuth = true;
    rules.auth.fprintd.order = lib.mkForce (
      config.security.pam.services.hyprlock.rules.auth.unix.order + 10
    );
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.${user.name} = import ../home;
  };

  users.users.${user.name} = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  virtualisation.podman.enable = true;

  environment.systemPackages = [
    pkgs.gitMinimal
    pkgs.emacs-pgtk
  ];
  programs.fish.enable = true;
  programs.nano.enable = false;
  programs.nix-ld.enable = true;
  environment.variables = {
    EDITOR = "emacs -nw";
    VISUAL = "emacs -nw";
  };
}
