{ den, ... }:
{
  den.aspects.nixos-security.nixos =
    { lib, ... }:
    {
      # Enable root and sudo access to `nix`
      nix.settings.allowed-users = lib.mkDefault [
        "root"
        "@wheel"
      ];

      nix.settings.trusted-users = lib.mkDefault [
        "root"
        "@wheel"
      ];

      security = {
        rtkit.enable = lib.mkDefault true;

        sudo = {
          enable = lib.mkDefault true;
          execWheelOnly = lib.mkDefault true;
        };
      };
    };

  den.aspects.nixos-openssh-defaults.nixos =
    { config, lib, ... }:
    {
      config = lib.mkIf config.services.openssh.enable {
        services.openssh.settings = {
          PermitRootLogin = lib.mkDefault "no";
          PasswordAuthentication = lib.mkDefault true;
        };

        boot.initrd.network.ssh.enable = lib.mkDefault true;
      };
    };

  # These were defaults for every NixOS system. SSH still needs to be enabled by the host.
  den.default.includes = [
    den.aspects.nixos-security
    den.aspects.nixos-openssh-defaults
  ];
}
