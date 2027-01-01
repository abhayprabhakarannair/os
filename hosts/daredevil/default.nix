{
  imports = [ ./hardware.nix ];

  disko.devices.disk.main.device = "/dev/disk/by-id/nvme-eui.ace42e0055b4bee0";

  boot.initrd.kernelModules = [ "amdgpu" ];

  services.fprintd.enable = true;
  networking.networkmanager.wifi.powersave = false; # Power saving crashes this card

  home-manager.sharedModules = [
    { xdg.configFile."mango/config.conf".text = "monitor_rule=name:^eDP-1$,scale:1.333333"; }
  ];

  system.stateVersion = "26.11"; # Version at first install
}
