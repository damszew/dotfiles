{config, ...}: {
  # Prepended to PATH via hm-session-vars, which every HM-managed shell sources.
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.cargo/bin"
  ];

  programs.fish = {
    enable = true;
    shellAliases = {
      l = "eza -l --icons --git -a";
      ls = "eza";
      ll = "eza --all --long --classify";
      la = "eza --all";
      lt = "eza --tree";

      cat = "bat -p";
      grep = "rg";

      cp = "cp -v";
      mv = "mv -v";
      rm = "rm -v";
    };
    interactiveShellInit = ''
      set -U fish_greeting

      # devenv hook fish | source

      # DraculaDynamic ships [light]/[dark] blocks; fish picks the block that
      # matches $fish_terminal_color_theme (the terminal's reported background).
      fish_config theme choose DraculaDynamic
    '';
    functions = {
      # Reapply the theme whenever the terminal switches between a light and
      # dark background, so open shells follow the system theme live.
      _update_fish_theme = {
        body = ''fish_config theme choose DraculaDynamic'';
        onVariable = "fish_terminal_color_theme";
        description = "Reapply DraculaDynamic when the terminal's light/dark background changes";
      };
    };
  };
  xdg.configFile."fish/themes/DraculaDynamic.theme".source =
    ../config/fish/themes/DraculaDynamic.theme;

  programs.starship.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    shellWrapperName = "yy";
  };

  # Ctrl-r for fuzzy find cmd history
  # Ctrl-t for finding file paths
  # Alt-c for fuzzy finding cd
  programs.fzf.enable = true;
  programs.zoxide = {
    enable = true;
    options = ["--cmd cd"];
  };
}
