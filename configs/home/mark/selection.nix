# Shared Home Manager bundles selected by the standalone `mark` homes and by
# every host that manages `mark`'s home. Hosts append their own account and
# desktop choices on top of this list.
{
  den,
  ...
}:
[
  den.aspects.home-shell
  den.aspects.home-git-tools
  den.aspects.home-gpg
  den.aspects.home-editorconfig
  den.aspects.home-developer
  den.aspects.home-ai
  den.aspects.home-editor
  den.aspects.home-yubikey
]
