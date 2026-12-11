# Work laptop. common.nix (and linux.nix on Linux) are added by mkHome in
# flake.nix; set `system` for the `work` output there to match the machine
# (x86_64-linux, aarch64-darwin, ...). Fill in the TODOs below.
{pkgs, ...}: {
  imports = [
    # ../modules/desktop.nix     # wezterm + fonts; skip on SSH-only machines
    # ../modules/gnome.nix       # if the desktop is GNOME
    # ../modules/1password.nix   # if 1Password is the SSH agent there too
    # ../modules/sccache.nix     # global RUSTC_WRAPPER=sccache
  ];

  home.username = "damian"; # TODO: login name on the work machine

  programs.git.settings = {
    user = {
      name = "Damian Szewczyk"; # TODO
      email = "TODO@work.example"; # TODO: work email
    };
    # credential.helper defaults to "store" (modules/git.nix). To use the OS
    # keychain instead, uncomment (libsecret also needs `programs.git.package = pkgs.gitFull;`):
    # credential.helper = if pkgs.stdenv.hostPlatform.isDarwin then "osxkeychain" else "libsecret";
  };

  home.packages = with pkgs; [
    # work-only tools
  ];
}
