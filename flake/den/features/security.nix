{ den, ... }:
{
  den.aspects.nixos-security.nixos.imports = [ ../../../modules/nixos/security/defaults.nix ];
  den.aspects.nixos-openssh-defaults.nixos.imports = [ ../../../modules/nixos/services/openssh.nix ];

  # These were defaults for every NixOS system. SSH still needs to be enabled by the host.
  den.default.includes = [
    den.aspects.nixos-security
    den.aspects.nixos-openssh-defaults
  ];
}
