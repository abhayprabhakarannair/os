{ inputs, pkgs, ... }: {
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  environment.systemPackages = [ pkgs.sbctl ];

  boot = {
    kernelParams = [
      "zswap.enabled=1"
      "quiet"
    ];
    kernelPackages = pkgs.linuxPackages_zen;
    consoleLogLevel = 3;
    plymouth.enable = true;

    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 7;
    };

    loader = {
      timeout = 0; # Hold Space at startup for the menu
      efi.canTouchEfiVariables = true;
      systemd-boot.editor = false;
    };
  };
}
