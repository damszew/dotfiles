let
  # Copied into the nix store, so it doesn't depend on where the repo is cloned.
  wallpaper = "file://${../config/wallpapers/wallpaper.png}";
in {
  dconf.settings = {
    "org/gnome/desktop/background" = {
      picture-uri = wallpaper;
      picture-uri-dark = wallpaper;
    };

    "org/gnome/desktop/wm/keybindings" = {
      close = ["<Super>q"];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
      binding = "<Super>Return";
      command = "x-terminal-emulator";
      name = "Open terminal";
    };

    # 1Password's own global shortcut doesn't work on Wayland (GNOME 46 has no
    # GlobalShortcuts portal), so bind Quick Access via GNOME instead.
    # On GNOME 48+ (e.g. Ubuntu 26.04) the portal exists: try launching 1Password
    # with `--enable-features=GlobalShortcutsPortal` and drop this binding if it works.
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2" = {
      binding = "<Control><Shift>space";
      command = "1password --quick-access";
      name = "1Password Quick Access";
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/"
      ];
    };
  };
}
