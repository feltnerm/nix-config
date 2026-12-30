{ den, ... }:
{
  den.aspects.nixos-security.nixos.imports = [ ../../nixos/security.nix ];

  den.aspects.nixos-openssh-defaults.nixos.imports = [ ../../nixos/openssh.nix ];

  # These were defaults for every NixOS system. SSH still needs to be enabled by the host.
  den.default.includes = [
    den.aspects.nixos-security
    den.aspects.nixos-openssh-defaults
  ];
}
