{ config, pkgs, ... }: {
  nixpkgs.overlays = [
    (final: prev: {
      _1password-gui = prev._1password-gui.override {
        polkitPolicyOwners = [ "damian" ];
      };
    })
  ];

  home.username = "damian";
  home.homeDirectory = "/home/damian";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "24.05";

  home.sessionVariables = {
    BROWSER = "google-chrome";
    EDITOR = "hx";

    # Fix for `git-bug` not using `IdentityAgent`
    SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";
  };

  programs.home-manager.enable = true;

  services.home-manager.autoUpgrade = {
    enable = true;
    frequency = "weekly";
    useFlake = true;
    flakeDir = "${config.home.homeDirectory}/dotfiles";
    preSwitchCommands = ["nix flake update"];
  };

  # Runs on Sunday so it doesn't overlap with the Monday autoUpgrade
  nix.gc = {
    automatic = true;
    dates = "Sun";
    options = "--delete-older-than 1w";
  };

  home.packages = with pkgs; [
    htop
    bat
    eza
    just
    ripgrep
    lazygit
    git-town
    fd
    jq
    vscode # May cause problems with extensions on NixOS
    spotify
    obsidian
    discord
    # ubuntu_font_family
    commit-mono
    taplo
    slack
  ];

  programs.ssh = {
    enable = true;
    extraConfig = ''
      Host *
          IdentityAgent ~/.1password/agent.sock
    '';
  };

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

      fish_add_path /home/damian/.cargo/bin
      fish_add_path /home/damian/.config/herd-lite/bin

      fish_config theme choose "Dracula Official"
    '';
  };
  home.file."${config.xdg.configHome}/fish/themes/Dracula Official.theme" = {
    source = pkgs.fetchFromGitHub
      {
        owner = "dracula";
        repo = "fish";
        rev = "269cd7d76d5104fdc2721db7b8848f6224bdf554";
        sha256 = "Hyq4EfSmWmxwCYhp3O8agr7VWFAflcUe8BUKh50fNfY=";
      } + "/themes/Dracula Official.theme";
  };

  programs.starship.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
  };
  
  # OpenGL problems on non-NixOs distros
  # programs.wezterm = {
  #   enable = true;
  #   extraConfig = builtins.readFile ./wezterm.lua;
  # };

  home.file."${config.xdg.configHome}/wezterm/wezterm.lua" = {
    source = ./wezterm.lua;
  };

  # Ctrl-r for fuzzy find cmd history
  # Ctrl-t for finding file paths
  # Alt-c for fuzzy finding cd
  programs.fzf.enable = true;
  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.git = {
    enable = true;
    package = pkgs.gitFull;

    userName = "damszew";
    userEmail = "damian.szewczyk111@gmail.com";
    aliases = {
      s = "status -s";
      l = "log --decorate --oneline -10 --graph";
      lb = "l --branches";
      b = "branch";
      showfiles = "show --name-only";
      amend = "commit --amend --all --no-edit";
      co = "checkout";
      cr = "cherry-pick";
    };
    extraConfig = {
      push.autoSetupRemote = true;
      credential.helper = "libsecret";
      format.pretty = "format:%C(yellow)%h%Creset -%C(bold red)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset";
    };
  };

  programs.helix = {
    enable = true;
    defaultEditor = true;

    settings = {
      theme = "dracula";

      editor = {
        line-number = "relative";
        cursorline = true;
        bufferline = "multiple";

        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };

        lsp = { display-inlay-hints = true; };

        indent-guides = {
          render = true;
          character = "┊"; # "▏", "┆", "┊", "⸽"
        };
      };

      keys.normal = {
        A-j = [ "extend_to_line_bounds" "delete_selection" "paste_after" ];
        A-k = [
          "extend_to_line_bounds"
          "delete_selection"
          "move_line_up"
          "paste_before"
        ];
        esc = [ "collapse_selection" "keep_primary_selection" ];
      };
    };

    languages = {
      language = [
        {
          name = "nix";
          auto-format = true;
          formatter.command = "alejandra"; # For some reason `nil` doesn't fmt devenv.nix;
        }
        {
          name = "toml";
          auto-format = true;
        }
        {
          name = "rust";
          auto-pairs = {
            "(" = ")";
            "{" = "}";
            "[" = "]";
            "\"" = "\"";
            "`" = "`";
            "<" = ">";
          };
        }
      ];
    };
  };

  dconf.settings = {
    "org/gnome/shell" = {
      favorite-apps = [
        "org.gnome.Nautilus.desktop"
        "code.desktop"
        "google-chrome.desktop"
        "1password.desktop"
        "discord.desktop"
      ];
    };
    "org/gnome/desktop/interface" = {
      enable-hot-corners = false;
    };

    "org/gnome/desktop/background" = {
      picture-uri = "file:///home/damian/dotfiles/wallpaper.png";
      picture-uri-dark = "file:///home/damian/dotfiles/wallpaper.png";
    };

    "org/gnome/desktop/wm/keybindings" = {
      close = [ "<Super>q" ];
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

  # services.dropbox.enable = true;

  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;
}
