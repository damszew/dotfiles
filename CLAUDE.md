# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Nix-based dotfiles managed with [home-manager](https://github.com/nix-community/home-manager), split so most of the config can be reused on other machines (other Linux distros or macOS).

- `flake.nix` — `mkHome { system, host }` builds one `homeConfiguration` per machine from `modules/common.nix` + the host file, and adds `modules/linux.nix` automatically when `system` is `*-linux`. Outputs: `tuxedo` (personal laptop, aliased as `damian@tuxedo` so the bare `home-manager switch --flake .` used by the Linux autoUpgrade resolves to it) and `work` (template with TODOs; a Linux work host needs its own `user@hostname` alias for autoUpgrade to work).
- `modules/common.nix` — cross-platform base: CLI packages, nix gc; imports `shell.nix` (fish, starship, direnv, yazi, fzf, zoxide), `git.nix` (aliases and behaviour, no identity; `credential.helper` is `mkDefault "store"`), `helix.nix`.
- `modules/linux.nix` — non-NixOS Linux: nixGL (`targets.genericLinux`; wezterm wrapped with `config.lib.nixGL.wrap` only when it's enabled), Wayland env vars, weekly home-manager `autoUpgrade` (systemd, Linux only).
- `modules/desktop.nix`, `modules/gnome.nix`, `modules/1password.nix`, `modules/sccache.nix` — opt-in, imported by host files. desktop.nix holds GUI-only bits (wezterm, fonts); leave it out on headless/SSH-only hosts. 1password.nix picks the right agent socket on Linux vs macOS; sccache.nix sets a global `RUSTC_WRAPPER`.
- `hosts/<host>.nix` — per-machine: `home.username`, git `user.name`/`user.email`/`credential.helper`, personal apps.

Rules: anything in `modules/common.nix` must work on every platform; machine identity (username, git email, credentials) belongs only in `hosts/`. Inside modules, use `pkgs.stdenv.hostPlatform.isDarwin` for platform branches, never in `imports` (infinite recursion); platform module selection happens in `mkHome`.

## Applying changes

First-time activation (no `home-manager` in PATH yet):
```sh
nix run home-manager/master -- switch --flake .#tuxedo
```

Subsequent activations:
```sh
home-manager switch --flake .#tuxedo
```

Other useful commands:
```sh
nix flake update                              # bump all inputs in flake.lock
nix-collect-garbage --delete-older-than 1w   # prune old generations
```

## Key structural notes

- **nixGL** — a wrapper that patches OpenGL/GPU library paths so Nix-built apps can use the host system's GPU drivers. Required on non-NixOS machines with proprietary or hybrid GPUs. nixGL is a flake input; all flake inputs reach modules as `inputs` via `extraSpecialArgs`; packages are activated with `targets.genericLinux.nixGL.packages` and individual apps wrapped with `config.lib.nixGL.wrap <pkg>`.

- **Config files** — non-Nix config lives in `config/<app>/` and is pulled in by modules with relative paths: `config/wezterm/wezterm.lua` (read by `programs.wezterm`, wrapped with nixGL), `config/fish/themes/`, `config/wallpapers/` (`wallpaper.png` is copied into the nix store and set via dconf in `gnome.nix`). `config/wallpapers/forrest.jpg` is kept as an alternative and not wired in.

- **SSH agent** — `modules/1password.nix` sets `SSH_AUTH_SOCK` to `~/.1password/agent.sock` as a workaround for `git-bug` ignoring `IdentityAgent`.

- The repo must be cloned to `~/dotfiles`: `services.home-manager.autoUpgrade.flakeDir` in `modules/linux.nix` points there.
