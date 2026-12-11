# Non-NixOS Linux (any distro), headless or not: genericLinux integration,
# nixGL for GPU apps, Wayland hints, systemd timers for auto-upgrade.
# nixGL costs nothing until something is wrapped with config.lib.nixGL.wrap,
# so headless hosts (SSH, WSL) don't pull in its GL stack.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: {
  targets.genericLinux = {
    enable = true;
    nixGL.packages = inputs.nixGL.packages;
  };

  # Only when desktop.nix enables wezterm.
  programs.wezterm.package = lib.mkIf config.programs.wezterm.enable (config.lib.nixGL.wrap pkgs.wezterm);

  home.sessionVariables = {
    # Wayland: Electron apps (VSCode, Slack, Discord, Obsidian)
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";

    # Wayland: Firefox / Mozilla apps
    MOZ_ENABLE_WAYLAND = "1";

    # Wayland: Qt apps (prefer Wayland, fall back to XCB/X11)
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";

    # Wayland: GTK apps (prefer Wayland, fall back to X11)
    GDK_BACKEND = "wayland,x11";
  };

  services.home-manager.autoUpgrade = {
    enable = true;
    frequency = "weekly";
    useFlake = true;
    flakeDir = "${config.home.homeDirectory}/dotfiles";
    preSwitchCommands = ["nix flake update"];
  };
}
