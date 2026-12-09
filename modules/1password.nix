# Use the 1Password app as SSH agent. Opt-in per host.
{
  config,
  pkgs,
  ...
}: let
  # Path relative to $HOME; the macOS one contains a space.
  socket =
    if pkgs.stdenv.hostPlatform.isDarwin
    then "Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    else ".1password/agent.sock";
in {
  # Fix for `git-bug` not using `IdentityAgent`
  home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/${socket}";

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*".identityAgent =
      if pkgs.stdenv.hostPlatform.isDarwin
      then ''"~/${socket}"''
      else "~/${socket}";
  };
}
