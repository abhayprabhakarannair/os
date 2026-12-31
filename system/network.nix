{user, ...}: {
  networking = {
    networkmanager.enable = true;
    nftables.enable = true;
    firewall.allowPing = false;
  };

  programs.ssh.knownHosts."github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

  services.tailscale = {
    enable = true;
    extraSetFlags = ["--operator=${user.name}"]; # No sudo
  };
}
