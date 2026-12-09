# dotfiles

## How to setup and use?

### non-NixOS

1. [Install `nix`](https://zero-to-nix.com/concepts/nix-installer)
2. Clone this repo to `${HOME}/dotfiles` directory and `cd` there.
3. Activate config with:
    ```shell
    nix run home-manager/master -- switch --flake .#tuxedo
    ```
4. Subsequent calls cal be done via `home-manager`:
    ```shell
    home-manager switch --flake .#tuxedo
    ```

#### New machine

1. Fill in `hosts/work.nix` (username, git name/email) or copy it to `hosts/<name>.nix`.
2. In `flake.nix`, set the `system` of its `mkHome` entry (`x86_64-linux`, `aarch64-darwin`, ...).
3. Activate with `nix run home-manager/master -- switch --flake .#work`.

#### Other software

```plain
1password
docker-ce
google-chrome
zed
nixGL
```

## Cheatsheet

### nix flakes

| action                     | cmd                                               |
|--------------------------- | ------------------------------------------------- |
| update inputs in lock file | `nix flake update`                                |
| nixos config switch        | `nixos-rebuild switch --flake .`                  |
| home-manager init          | `nix run home-manager/master -- switch --flake .` |
| home-manager switch        | `home-manager switch --flake .`                   |
| remove old generations     | `nix-collect-garbage --delete-older-than 1w`      |
