# Shared git behaviour. Identity (user.name / user.email) and the credential
# helper are machine-specific: set them in hosts/<host>.nix.
{lib, ...}: {
  programs.git = {
    enable = true;

    settings = {
      alias = {
        s = "status -s";
        l = "log --decorate --oneline -10 --graph";
        lb = "l --branches";
        b = "branch";
        showfiles = "show --name-only";
        amend = "commit --amend --all --no-edit";
        co = "checkout";
        cr = "cherry-pick";
      };

      push.autoSetupRemote = true;
      credential.helper = lib.mkDefault "store";
      format.pretty = "format:%C(yellow)%h%Creset -%C(bold red)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset";
    };
  };
}
