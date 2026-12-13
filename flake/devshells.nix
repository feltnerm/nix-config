_: {
  perSystem =
    { pkgs, system, ... }:
    {
      devShells.default = pkgs.mkShell {
        name = "feltnerm-dev";
        NIX_CONFIG = "experimental-features = nix-command flakes\nextra-substituters = https://feltnerm.cachix.org\nextra-trusted-public-keys = feltnerm.cachix.org-1:ZZ9S0xOGfpYmi86JwCKyTWqHbTAzhWe4Qu/a/uHZBIQ=";
        nativeBuildInputs = with pkgs; [
          nix
          git
          treefmt
          gitlint
          gnupg
          home-manager
        ];
        shellHook = ''
          echo "Welcome to feltnerm-dev"
          echo "Commands:"
          echo "  nix fmt                                 # format the repo"
          echo "  nix flake check                         # run flake checks"
          echo "  nix flake update                        # update inputs"
          echo "  home-manager switch --flake .#mark@${system}"
        '';
      };

      devShells.vm = pkgs.mkShell {
        name = "feltnerm-vm";
        NIX_CONFIG = "experimental-features = nix-command flakes\nextra-substituters = https://feltnerm.cachix.org\nextra-trusted-public-keys = feltnerm.cachix.org-1:ZZ9S0xOGfpYmi86JwCKyTWqHbTAzhWe4Qu/a/uHZBIQ=";
        nativeBuildInputs = with pkgs; [
          nix
          cloud-utils # provides cloud-localds
          openssh # ssh-keygen for seed validation and the VM smoke test
        ];
        shellHook = ''
          echo "Welcome to feltnerm-vm"
          echo "VM Commands:"
          echo "  build-vm virtmark vm|vmWithBootLoader"
          echo "  seed-cloud-init <user> <pubkey> [iso]  # create seed ISO"
          echo "  run-vm [result|path] [QEMU args...]"

          if [ -f scripts/devshell-vm.sh ]; then
            source scripts/devshell-vm.sh
          fi
        '';
      };

    };
}
