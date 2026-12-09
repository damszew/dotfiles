{
  description = "System config flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixGL = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    appmanager = {
      url = "github:kem-a/AppManager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    ...
  }: let
    # One home-manager configuration per machine: shared modules, plus the
    # platform module for Linux, plus the host's own file.
    mkHome = {
      system,
      host,
    }:
      home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        modules =
          [./modules/common.nix host]
          ++ nixpkgs.lib.optional (nixpkgs.lib.hasSuffix "-linux" system) ./modules/linux.nix;
        extraSpecialArgs = {inherit inputs;};
      };
  in {
    homeConfigurations = {
      tuxedo = mkHome {
        system = "x86_64-linux";
        host = ./hosts/tuxedo.nix;
      };
      # `home-manager switch --flake .` (used by autoUpgrade) resolves user@host first
      "damian@tuxedo" = self.homeConfigurations.tuxedo;

      work = mkHome {
        system = "x86_64-linux"; # or "aarch64-darwin" for an Apple Silicon Mac
        host = ./hosts/work.nix;
      };
    };
  };
}
