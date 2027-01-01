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
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      inherit (nixpkgs) lib;
      mkTestHome =
        extraModules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            homeModule
            {
              home.username = "testuser";
              home.homeDirectory = "/home/testuser";
            }
          ]
          ++ extraModules;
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
      # Minimal NixOS configuration to validate downstream usage of the
      # Den-free native bundle.
      nixosConfigurations.test-minimal = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          feltnerm-config.nixosModules.default
          { nixpkgs.overlays = [ feltnerm-config.overlays.default ]; }
          ./hosts/test-nixos
        ];
      };

      homeConfigurations.testuser = mkTestHome [ ];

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
              users.testuser = homeModule;
            };
          }
          ({ pkgs, ... }: { environment.systemPackages = [ pkgs.chuckscii ]; })
        ];
      };

      checks.x86_64-linux = {
        # Both Home Manager export names resolve to the same bundle.
        export-home-modules =
          let
            bundle = feltnerm-config.homeManagerModules.default;
            wrapped = feltnerm-config.homeModules.default;
          in
          assert wrapped._class == "homeManager";
          assert builtins.isPath bundle;
          assert (builtins.isFunction (import bundle) || builtins.isAttrs (import bundle));
          assert builtins.all (name: feltnerm-config.homeModules.${name}._class == "homeManager") [
            "profile"
            "desktop"
            "developer"
            "developer-ai"
            "ai"
            "yubikey"
            "yubikey-fido"
            "yubikey-piv"
          ];
          nixpkgs.legacyPackages.x86_64-linux.runCommand "export-home-modules" { } "touch $out";

        example-build =
          let
            minimal = self.nixosConfigurations.test-minimal;
            withSsh = minimal.extendModules { modules = [ { services.openssh.enable = true; } ]; };
            withDesktop = minimal.extendModules {
              modules = [ { programs.hyprland.enable = true; } ];
            };
            withVm = minimal.extendModules { modules = [ feltnerm-config.nixosModules.vm-base ]; };
          in
          # Baseline policy is always applied.
          assert minimal.config.security.sudo.execWheelOnly;
          assert minimal.config.security.rtkit.enable;
          assert builtins.elem "@wheel" minimal.config.nix.settings.allowed-users;
          assert minimal.config.boot.zfs.forceImportRoot == false;
          assert minimal.config.console.useXkbConfig;
          assert minimal.config.services.xserver.xkb.options == "caps:escape";
          # Opt-in features stay off when only the default bundle is imported.
          assert !minimal.config.services.kanata.enable;
          assert !minimal.config.services.tlp.enable && !minimal.config.services.thermald.enable;
          assert !minimal.config.hardware.bluetooth.enable && !minimal.config.services.blueman.enable;
          assert !minimal.config.programs.hyprland.enable && !minimal.config.services.greetd.enable;
          assert !minimal.config.services.pipewire.enable;
          assert !minimal.config.services.openssh.enable;
          # Guarded defaults engage with native options.
          assert withSsh.config.services.openssh.settings.PermitRootLogin == "no";
          assert withSsh.config.services.openssh.settings.PasswordAuthentication;
          assert withSsh.config.boot.initrd.network.ssh.enable;
          assert withDesktop.config.programs.hyprland.withUWSM;
          assert withDesktop.config.programs.hyprlock.enable;
          assert withDesktop.config.services.hypridle.enable;
          assert withDesktop.config.security.polkit.enable;
          assert withDesktop.config.xdg.portal.enable && withDesktop.config.programs.uwsm.enable;
          assert !withDesktop.config.services.xserver.enable;
          # The named vm-base bundle is a standalone opt-in.
          assert !withVm.config.networking.networkmanager.enable;
          assert withVm.config.networking.useDHCP && withVm.config.networking.firewall.enable;
          assert withVm.config.services.openssh.enable;
          assert !withVm.config.services.openssh.settings.PasswordAuthentication;
          assert withVm.config.services.cloud-init.enable && withVm.config.services.qemuGuest.enable;
          assert !withVm.config.documentation.enable;
          minimal.config.system.build.toplevel;

        example-home =
          let
            home = self.homeConfigurations.testuser;
            withTheme = mkTestHome [
              { stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-latte.yaml"; }
            ];
            withDesktop = home.extendModules {
              modules = [ feltnerm-config.homeModules.desktop ];
            };
            withDeveloper = home.extendModules {
              modules = [
                feltnerm-config.homeModules.developer
                {
                  programs.git.enable = true;
                  programs.git.settings.user.name = "fixture";
                  home.sessionVariables.CODE_HOME = "/tmp/fixture-code";
                }
              ];
            };
            withYubikey = home.extendModules {
              modules = [
                feltnerm-config.homeModules.profile
                feltnerm-config.homeModules.yubikey
              ];
            };
            withFido = home.extendModules {
              modules = [
                feltnerm-config.homeModules.profile
                feltnerm-config.homeModules.yubikey-fido
              ];
            };
            withDeveloperAi = home.extendModules {
              modules = [
                feltnerm-config.homeModules.developer-ai
                { programs.nixvim.plugins.blink-copilot.enable = true; }
              ];
            };
            withLocalAi = home.extendModules {
              modules = [ feltnerm-config.homeModules.ai ];
            };
            withShell = home.extendModules {
              modules = [
                feltnerm-config.homeModules.profile
                { programs.zsh.history.save = 42; }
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
          assert withDesktop.config.programs.firefox.profiles ? testuser;
          assert withDesktop.config.programs.firefox.profiles.testuser.name == "testuser";
          assert withDesktop.config.stylix.targets.firefox.profileNames == [ "testuser" ];
          assert home.config.programs.bash.enable;
          assert lib.hasSuffix "/gruvbox-dark-hard.yaml" (toString home.config.stylix.base16Scheme);
          assert lib.hasSuffix "/catppuccin-latte.yaml" (toString withTheme.config.stylix.base16Scheme);
          assert withDeveloper.config.programs.git.settings.user.name == "fixture";
          assert withDeveloper.config.home.sessionVariables.CODE_HOME == "/tmp/fixture-code";
          assert !(home.config.home.sessionVariables ? CODE_HOME);
          assert !home.config.services.yubikey-agent.enable;
          assert
            withYubikey.config.services.yubikey-agent.enable && !withYubikey.config.services.gpg-agent.enable;
          assert !withFido.config.services.yubikey-agent.enable;
          assert withFido.config.services.gpg-agent.enable && withFido.config.home.packages != [ ];
          assert withDeveloperAi.config.programs.nixvim.plugins.copilot-lua.enable;
          assert withDeveloperAi.config.programs.nixvim.plugins.blink-copilot.enable;
          assert builtins.elem "copilot"
            withDeveloperAi.config.programs.nixvim.plugins.blink-cmp.settings.sources.default;
          assert withLocalAi.config.services.ollama.enable;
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
