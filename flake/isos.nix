{ inputs, ... }:
{
  config = {
    flake = {
      # Expose convenience packages for building ISOs
      perSystem =
        { system, ... }:
        {
          packages = {
            # Installer ISOs (interactive, small/light, offline-capable via closure)
            iso-codemonkey-installer = inputs.nixos-generators.nixosGenerate {
              inherit system;
              modules = [
                ../modules/nixos/installer.nix
                ../configs/nixos/codemonkey
              ];
              format = "install-iso";
            };

            iso-markbook-installer = inputs.nixos-generators.nixosGenerate {
              inherit system;
              modules = [
                ../modules/nixos/installer.nix
                ../configs/nixos/markbook
              ];
              format = "install-iso";
            };
          };
        };
    };
  };
}
