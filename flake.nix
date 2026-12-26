{
  description = "Shared Hollow Knight Niri NixOS Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, niri, ... }@inputs:
    let
      system = "x86_64-linux";
      mkHost = hostPath: userName: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          hostPath
          ./modules/common.nix
          ./packages.nix
          niri.nixosModules.niri
          home-manager.nixosModules.home-manager
          { nixpkgs.overlays = [ inputs.helium.overlays.default ]; }
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${userName} = import ./modules/home.nix;
            home-manager.extraSpecialArgs = { inherit userName; };
          }
        ];
      };
    in {
      nixosConfigurations = {
        enceladis = mkHost ./hosts/enceladis "enceladis";
        sloraris = mkHost ./hosts/sloraris "sloraris";
      };
    };
}
