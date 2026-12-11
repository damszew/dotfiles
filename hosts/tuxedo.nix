# Personal laptop: Tuxedo, generic Linux + GNOME.
{
  pkgs,
  inputs,
  ...
}: {
  # common.nix and linux.nix are added by mkHome in flake.nix.
  imports = [
    ../modules/desktop.nix
    ../modules/gnome.nix
    ../modules/1password.nix
    ../modules/sccache.nix
  ];

  home.username = "damian";

  programs.git.settings.user = {
    name = "damszew";
    email = "damian.szewczyk111@gmail.com";
  };

  home.sessionVariables.BROWSER = "google-chrome";

  home.packages = with pkgs; [
    vscode
    spotify
    obsidian
    discord
    slack
    inputs.appmanager.packages.${pkgs.stdenv.hostPlatform.system}.default
    (pkgs.callPackage ../pkgs/appimage-thumbnailer.nix {})
  ];
}
