# Shared Home Manager profile selected by the standalone `mark` homes and by
# every host that manages `mark`'s home. The native module is ./default.nix;
# `standalone.systems` publishes top-level home outputs for this profile.
{ den, ... }:
{
  includes = [
    den.aspects.home-shell
    den.aspects.home-git-tools
    den.aspects.home-gpg
    den.aspects.home-editorconfig
    den.aspects.home-developer
    den.aspects.home-ai
    den.aspects.home-editor
    den.aspects.home-yubikey
  ];

  standalone.systems = [
    "x86_64-linux"
    "aarch64-darwin"
  ];
}
