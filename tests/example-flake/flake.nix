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
