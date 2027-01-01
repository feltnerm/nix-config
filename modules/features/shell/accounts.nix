{
  # Account-only default. Override it with user.shell in the same user scope
  # so Nix merges the definitions before Den forwards the account to the OS.
  den.aspects.shell.account.user = { lib, pkgs, ... }: {
    shell = lib.mkDefault pkgs.zsh;
  };
}
