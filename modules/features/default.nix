{
  # Den feature registry. Importing this directory registers every feature
  # aspect. Order matches the historical flat registration in
  # flake/den/default.nix so package-list merge order is preserved.
  imports = [
    ./kanata
    ./laptop
    ./bluetooth
    ./security
    ./desktop
    ./shell
    ./git-tools
    ./gpg
    ./editorconfig
    ./developer
    ./editor
    ./theme
    ./yubikey
    ./vm-base
  ];
}
