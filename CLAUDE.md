# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Nix-based dotfiles managed with [home-manager](https://github.com/nix-community/home-manager). A single home-manager configuration, `home.nix`, for a non-NixOS machine using nixGL for OpenGL/GPU support. It is wired into `flake.nix` as `homeConfigurations.tuxedo` (also aliased as `damian@tuxedo`, so a bare `home-manager switch --flake .` resolves to it).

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

- **nixGL** — a wrapper that patches OpenGL/GPU library paths so Nix-built apps can use the host system's GPU drivers. Required on non-NixOS machines with proprietary or hybrid GPUs. nixGL is a flake input (`github:nix-community/nixGL`) passed to `home.nix` via `extraSpecialArgs`; packages are activated with `targets.genericLinux.nixGL.packages` and individual apps wrapped with `config.lib.nixGL.wrap <pkg>`.

- **Notable files** — `wezterm.lua` is the WezTerm config read by `programs.wezterm` (wrapped with nixGL). `helix/` contains a standalone Helix config (legacy; the active config is inlined in the nix files). `wallpaper.png` is referenced directly by its absolute path in dconf.

- **SSH agent** — `home.nix` sets `SSH_AUTH_SOCK` to `~/.1password/agent.sock` as a workaround for `git-bug` ignoring `IdentityAgent`.

- The repo must be cloned to `~/dotfiles` for the wallpaper path to resolve correctly.
