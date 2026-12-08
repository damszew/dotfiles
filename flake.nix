{
  description = "System config flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixGL.url = "github:nix-community/nixGL";
    appmanager = {
      url = "github:kem-a/AppManager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      homeConfigurations.damian = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        modules = [ ./home.nix ];

        # Optionally use extraSpecialArgs
        # to pass through arguments to home.nix
      };
      homeConfigurations.tuxedo = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        modules = [ ./home-2.nix ];
        extraSpecialArgs = { nixgl = inputs.nixGL; appmanager = inputs.appmanager; };
      };
      # `home-manager switch --flake .` (used by autoUpgrade) resolves user@host first
      homeConfigurations."damian@tuxedo" = self.homeConfigurations.tuxedo;

    };
}
