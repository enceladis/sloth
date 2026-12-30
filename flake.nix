{
  description = "Shared Hollow Knight Niri NixOS Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    vicinae = {
      url = "github:vicinaehq/vicinae";
    };
  };

  outputs = { self, nixpkgs, home-manager, niri, stylix, vicinae, ... }@inputs:
    let
      system = "x86_64-linux";
      mkHost = hostPath: userName: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs userName; };
        modules = [
          stylix.nixosModules.stylix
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
          { home-manager.sharedModules = [ inputs.vicinae.homeManagerModules.default ]; }
        ];
      };
    in {
      nixosConfigurations = {
        enceladis = mkHost ./hosts/enceladis "enceladis";
        sloraris = mkHost ./hosts/sloraris "sloraris";
      };
    };
}
