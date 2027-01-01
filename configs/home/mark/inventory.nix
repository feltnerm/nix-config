# Shared Home Manager profile selected by the standalone `mark` homes and by
# every host that manages `mark`'s home. The native module is ./default.nix;
# `standalone.systems` publishes top-level home outputs for this profile.
{ den, ... }:
{
  includes = [
    den.aspects.shell.profile
    den.aspects.git-tools
    den.aspects.gpg
    den.aspects.editorconfig
    den.aspects.developer
    den.aspects.developer.ai
    den.aspects.yubikey
  ];

  standalone.systems = [
    "x86_64-linux"
    "aarch64-darwin"
  ];
}
