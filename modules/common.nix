# Cross-platform base: everything here must work on any Linux distro and macOS.
# Added to every host by mkHome in flake.nix; hosts set `home.username` and their git identity.
{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./shell.nix
    ./git.nix
    ./helix.nix
  ];

  home.homeDirectory =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "/Users/${config.home.username}"
    else "/home/${config.home.username}";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = lib.mkDefault "24.05";

  home.sessionVariables = {
    EDITOR = "hx";

    # Compilation cache for rust (rustup-managed toolchains in ~/.cargo/bin).
    # Shared across all projects; size/eviction left at sccache defaults.
    RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
    SCCACHE_DIR = "${config.xdg.cacheHome}/sccache";
  };

  programs.home-manager.enable = true;

  # On Linux it runs on Sunday so it doesn't overlap with the Monday
  # autoUpgrade; launchd on macOS only accepts coarse intervals.
  nix.gc = {
    automatic = true;
    dates =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "weekly"
      else "Sun";
    options = "--delete-older-than 1w";
  };

  home.packages = with pkgs; [
    htop
    bat
    eza
    just
    ripgrep
    lazygit
    fd
    jq
    gh
    devenv
    git-branchless
    commit-mono
    taplo
    sccache
  ];

  programs.wezterm = {
    enable = true;
    extraConfig = builtins.readFile ../wezterm.lua;
  };

  fonts.fontconfig.enable = true;
}
