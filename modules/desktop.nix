# Graphical machines (Linux or macOS): terminal emulator and fonts. Imported by
# host files; skip it on headless/SSH-only machines. On Linux, linux.nix wraps
# wezterm with nixGL when this module is enabled.
{pkgs, ...}: {
  programs.wezterm = {
    enable = true;
    extraConfig = builtins.readFile ../config/wezterm/wezterm.lua;
  };

  # Font for wezterm; needs fontconfig to be picked up on Linux.
  home.packages = [pkgs.commit-mono];
  fonts.fontconfig.enable = true;
}
