{
  description = "Smoke tests for feltnerm/nix-config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Use the repository root as the input under local development
    feltnerm-config.url = "path:../..";
  };

  outputs =
    {
      self,
      nixpkgs,
      feltnerm-config,
      ...
    }:
    let
      inherit (feltnerm-config.inputs)
        darwin
        home-manager
        nix-homebrew
        nixvim
        stylix
        ;
      mkTestHome =
        feltnermTheme:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit feltnermTheme; };
          modules = [
            homeModule
            {
              home.username = "testuser";
              home.homeDirectory = "/home/testuser";
            }
          ];
        };
      homeModule = {
        imports = [
          feltnerm-config.homeModules.default
          nixvim.homeModules.nixvim
          stylix.homeModules.stylix
        ];
        home.stateVersion = "25.05";
        stylix.enable = false;
      };
    in
    {
      # Minimal NixOS configuration to validate downstream usage
      nixosConfigurations.test-minimal = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          feltnerm-config.nixosModules.default
          { nixpkgs.overlays = [ feltnerm-config.overlays.default ]; }
          ./hosts/test-nixos
        ];
      };

      homeConfigurations.testuser = mkTestHome null;

      darwinConfigurations.test-mac = darwin.lib.darwinSystem {
        modules = [
          feltnerm-config.darwinModules.default
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          {
            nixpkgs.hostPlatform = "aarch64-darwin";
            nixpkgs.overlays = [ feltnerm-config.overlays.default ];
            system.stateVersion = 6;
            system.primaryUser = "testuser";
            users.users.testuser.home = "/Users/testuser";
            home-manager = {
              extraSpecialArgs.feltnermTheme = null;
              users.testuser = homeModule;
            };
          }
          ({ pkgs, ... }: { environment.systemPackages = [ pkgs.chuckscii ]; })
        ];
      };

      checks.x86_64-linux = {
        example-build =
          let
            minimal = self.nixosConfigurations.test-minimal;
            withKanata = minimal.extendModules { modules = [ { feltnerm.kanata.enable = true; } ]; };
            withLaptop = minimal.extendModules {
              modules = [
                { feltnerm.laptop.enable = true; }
                { services.tlp.settings.CPU_SCALING_GOVERNOR_ON_AC = "powersave"; }
              ];
            };
            withBluetooth = minimal.extendModules {
              modules = [
                {
                  feltnerm.bluetooth.enable = true;
                  hardware.bluetooth.powerOnBoot = false;
                }
              ];
            };
            withNetworking = minimal.extendModules {
              modules = [
                {
                  feltnerm.networking.enable = true;
                  networking.firewall.enable = false;
                  networking.useDHCP = false;
                }
              ];
            };
            withSsh = minimal.extendModules {
              modules = [
                {
                  services.openssh.enable = true;
                  services.openssh.settings.PasswordAuthentication = false;
                }
              ];
            };
            withDesktop = minimal.extendModules { modules = [ { feltnerm.gui.enable = true; } ]; };
            withNativeServices = minimal.extendModules {
              modules = [
                {
                  programs.hyprland.enable = true;
                  services.pipewire.enable = true;
                  fonts.fontconfig.enable = false;
                }
              ];
            };
          in
          assert !minimal.config.services.kanata.enable;
          assert withKanata.config.services.kanata.enable;
          assert nixpkgs.lib.hasInfix "(deflayer symbols"
            withKanata.config.services.kanata.keyboards.internalKeyboard.config;
          assert !minimal.config.services.tlp.enable && !minimal.config.services.thermald.enable;
          assert withLaptop.config.services.tlp.enable && withLaptop.config.services.thermald.enable;
          assert withLaptop.config.services.tlp.settings.CPU_SCALING_GOVERNOR_ON_AC == "powersave";
          assert !withLaptop.config.services.blueman.enable;
          assert !minimal.config.hardware.bluetooth.enable;
          assert
            withBluetooth.config.hardware.bluetooth.enable && withBluetooth.config.services.blueman.enable;
          assert
            !withBluetooth.config.hardware.bluetooth.powerOnBoot && !withBluetooth.config.services.tlp.enable;
          assert
            !minimal.config.feltnerm.networking.enable && !minimal.config.networking.networkmanager.enable;
          assert withNetworking.config.networking.networkmanager.enable;
          assert
            !withNetworking.config.networking.firewall.enable && !withNetworking.config.networking.useDHCP;
          assert minimal.config.security.sudo.execWheelOnly && minimal.config.security.rtkit.enable;
          assert !minimal.config.services.openssh.enable && !minimal.config.boot.initrd.network.ssh.enable;
          assert withSsh.config.services.openssh.settings.PermitRootLogin == "no";
          assert !withSsh.config.services.openssh.settings.PasswordAuthentication;
          assert withSsh.config.boot.initrd.network.ssh.enable;
          assert !minimal.config.programs.hyprland.enable && !minimal.config.services.pipewire.enable;
          assert withDesktop.config.programs.hyprland.enable && withDesktop.config.services.greetd.enable;
          assert withDesktop.config.services.pipewire.enable;
          assert !withNativeServices.config.feltnerm.gui.enable;
          assert withNativeServices.config.programs.hyprland.withUWSM;
          assert
            withNativeServices.config.services.pipewire.alsa.enable
            && withNativeServices.config.services.pipewire.pulse.enable;
          assert
            !(builtins.elem withNativeServices.pkgs.nerd-fonts.iosevka withNativeServices.config.fonts.packages);
          minimal.config.system.build.toplevel;
        example-home =
          let
            home = self.homeConfigurations.testuser;
            withTheme = mkTestHome "catppuccin-latte";
            withDesktop = home.extendModules {
              modules = [ { feltnerm.home.gui.enable = true; } ];
            };
            withDeveloper = home.extendModules {
              modules = [
                {
                  programs.git.enable = true;
                  feltnerm.developer = {
                    enable = true;
                    git.identity.username = "fixture";
                  };
                }
              ];
            };
            withYubikey = home.extendModules {
              modules = [
                {
                  feltnerm.enable = true;
                  feltnerm.yubikey.enable = true;
                }
              ];
            };
            withShell = home.extendModules {
              modules = [
                {
                  feltnerm.enable = true;
                  programs.zsh.history.save = 42;
                }
              ];
            };
          in
          assert !home.config.programs.zsh.enable && !home.config.programs.tmux.enable;
          assert withShell.config.programs.zsh.enable && withShell.config.programs.zsh.history.save == 42;
          assert withShell.config.programs.tmux.prefix == "C-a" && withShell.config.programs.fzf.enable;
          assert withShell.config.home.shellAliases.cp == "cp -i";
          assert !home.config.programs.git.enable && !home.config.programs.gpg.enable;
          assert !home.config.editorconfig.enable;
          assert withShell.config.programs.git.enable && withShell.config.programs.gh.enable;
          assert withShell.config.programs.gpg.enable && withShell.config.programs.jujutsu.enable;
          assert withShell.config.editorconfig.enable;
          assert !home.config.wayland.windowManager.hyprland.enable;
          assert withDesktop.config.wayland.windowManager.hyprland.enable;
          assert withDesktop.config.programs.firefox.enable && withDesktop.config.programs.ghostty.enable;
          assert withDesktop.config.feltnerm.home.gui.firefoxProfiles == [ "testuser" ];
          assert withDesktop.config.stylix.targets.firefox.profileNames == [ "mark" ];
          assert home.config.programs.bash.enable;
          assert home.config.feltnerm.theme == "gruvbox-dark-hard";
          assert withTheme.config.feltnerm.theme == "catppuccin-latte";
          assert withDeveloper.config.programs.git.settings.user.name == "fixture";
          assert !(home.config.home.sessionVariables ? CODE_HOME);
          assert !home.config.services.yubikey-agent.enable;
          assert
            withYubikey.config.services.yubikey-agent.enable && !withYubikey.config.services.gpg-agent.enable;
          home.activationPackage;
      };

      checks.aarch64-darwin.example-darwin =
        let
          host = self.darwinConfigurations.test-mac;
          mac = host.config;
          withHomebrew =
            (host.extendModules {
              modules = [
                {
                  homebrew.enable = true;
                  nix-homebrew.user = "testuser";
                }
              ];
            }).config;
        in
        assert mac.system.defaults.dock.autohide;
        assert mac.system.keyboard.enableKeyMapping && mac.system.keyboard.remapCapsLockToEscape;
        assert mac.security.pam.services.sudo_local.touchIdAuth;
        assert builtins.elem "@admin" mac.nix.settings.trusted-users;
        assert !mac.homebrew.enable && !mac.nix-homebrew.enable;
        assert withHomebrew.nix-homebrew.enable && !withHomebrew.homebrew.onActivation.autoUpdate;
        assert mac.home-manager.users.testuser.home.homeDirectory == "/Users/testuser";
        mac.system.build.toplevel;
    };
}
