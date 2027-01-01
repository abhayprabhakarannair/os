{
  description = "NixOS config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      ...
    }:
    let
      sharedConfig = {
        allowUnfree = true;
      };

      systemOverlay = _: prev: {
        unstable = import nixpkgs-unstable {
          system = prev.stdenv.hostPlatform.system;
          config = sharedConfig;
        };
      };

      specialArgs = {
        inherit inputs;
        user = import ./user.nix;
        theme = import ./themes/graphite.nix;
      };

      mkHost =
        hostname:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;

          modules = [
            inputs.home-manager.nixosModules.home-manager
            {
              nixpkgs.config = sharedConfig;
              nixpkgs.overlays = [ systemOverlay ];
              networking.hostName = hostname;
              home-manager.extraSpecialArgs = specialArgs;
            }

            ./system
            ./hosts/${hostname}
          ];
        };
    in
    {
      # Every folder in hosts/ is a machine
      nixosConfigurations = nixpkgs.lib.genAttrs (builtins.attrNames (builtins.readDir ./hosts)) mkHost;
    };
}
