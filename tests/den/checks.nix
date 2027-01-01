{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake) nixosConfigurations homeConfigurations;
  hosts = [
    "codemonkey"
    "markbook"
    "virtmark"
  ];
  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];
  virtmark = nixosConfigurations.virtmark.config;
  linuxHome = homeConfigurations."mark@x86_64-linux";

  hasPackage = name: c: builtins.any (p: (p.pname or p.name or "") == name) c.home.packages;

  # `unrar` (installed by shell.full) is the only unfree package; the unfree
  # battery allows it by name while the blanket `allowUnfree` stays off.
  unfreeNarrow = c: c.unfree.packages == [ "unrar" ] && !(c.nixpkgs.config.allowUnfree or false);

  kanataMatches =
    name: keyboard:
    let
      c = nixosConfigurations.${name}.config;
      k = c.services.kanata.keyboards.internalKeyboard;
    in
    c.services.kanata.enable
    && c.hardware.uinput.enable
    && c.systemd.services ? kanata-internalKeyboard
    &&
      c.systemd.services.kanata-internalKeyboard.serviceConfig.SupplementaryGroups == [
        "input"
        "uinput"
      ]
    && k.devices == [ "/dev/input/by-id/usb-Keychron_Keychron_${keyboard}-event-kbd" ]
    && k.extraDefCfg == "process-unmapped-keys yes"
    && lib.hasInfix "(deflayer symbols" k.config;

  markbook = nixosConfigurations.markbook.config;
  laptopDisabled =
    c:
    !c.services.tlp.enable
    && !c.services.thermald.enable
    && !(c.systemd.services ? tlp)
    && !(c.systemd.services ? thermald);

  bluetoothDisabled =
    c: !c.hardware.bluetooth.enable && !c.services.blueman.enable && !(c.systemd.services ? bluetooth);

  networkMatches =
    name:
    {
      networkManager,
      firewall,
      dhcp,
    }:
    let
      host = nixosConfigurations.${name};
      n = host.config.networking;
    in
    !(host.options ? feltnerm.networking)
    && n.networkmanager.enable == networkManager
    && n.firewall.enable == firewall
    && n.useDHCP == dhcp;

  securityMatches =
    name:
    let
      c = nixosConfigurations.${name}.config;
      vm = name == "virtmark";
    in
    c.security.sudo.enable
    && c.security.sudo.execWheelOnly
    && c.security.sudo.wheelNeedsPassword == vm
    && c.security.rtkit.enable
    &&
      c.nix.settings.allowed-users == [
        "root"
        "@wheel"
      ]
    &&
      c.nix.settings.trusted-users == [
        "root"
        "mark"
      ]
    && c.services.openssh.enable
    && c.services.openssh.settings.PermitRootLogin == "no"
    && c.services.openssh.settings.PasswordAuthentication == !vm
    && c.boot.initrd.network.ssh.enable
    && !c.boot.initrd.network.enable;

  desktopMatches =
    c:
    c.programs.hyprland.enable
    && c.programs.hyprland.withUWSM
    && c.programs.uwsm.enable
    && c.programs.uwsm.waylandCompositors ? hyprland
    && c.programs.hyprlock.enable
    && c.security.pam.services ? hyprlock
    && c.services.hypridle.enable
    && c.services.gnome.gnome-keyring.enable
    && c.security.polkit.enable
    && !c.services.xserver.enable
    && c.services.greetd.enable
    && c.services.displayManager.regreet.enable
    && c.services.greetd.settings.user == "greeter"
    && lib.hasPrefix "Hyprland --config " c.services.greetd.settings.command
    && c.xdg.portal.enable
    && c.xdg.portal.wlr.enable
    && c.services.pipewire.enable
    && c.services.pipewire.alsa.enable
    && c.services.pipewire.pulse.enable;

  desktopDisabled =
    c:
    !c.programs.hyprland.enable
    && !c.programs.uwsm.enable
    && !c.programs.hyprlock.enable
    && !c.services.greetd.enable
    && !c.services.displayManager.regreet.enable
    && !c.services.pipewire.enable
    && !c.xdg.portal.enable;

  fontsMatch =
    host:
    let
      c = host.config;
      inherit (host) pkgs;
    in
    c.fonts.fontconfig.enable
    && c.fonts.enableDefaultPackages
    && builtins.elem "Iosevka Nerd Font" c.fonts.fontconfig.defaultFonts.monospace
    && builtins.elem pkgs.nerd-fonts.iosevka c.fonts.packages
    && builtins.elem pkgs.xdg-utils c.environment.systemPackages;

  homeDesktopMatches =
    username: c:
    c.wayland.windowManager.hyprland.enable
    && !c.wayland.windowManager.hyprland.systemd.enable
    && c.programs.firefox.enable
    && c.programs.ghostty.enable
    && c.programs.hyprlock.enable
    && c.programs.waybar.enable
    && c.services.hypridle.enable
    && c.services.cliphist.enable
    && c.services.mako.enable
    && builtins.hasAttr username c.programs.firefox.profiles
    && c.stylix.targets.firefox.profileNames == [ username ];

  homeDesktopDisabled =
    c:
    !c.wayland.windowManager.hyprland.enable
    && !c.programs.firefox.enable
    && !c.programs.ghostty.enable;

  homeShellMatches =
    c:
    c.programs.zsh.enable
    && c.programs.zsh.defaultKeymap == "viins"
    && c.programs.zsh.history.save == 10000
    && c.programs.readline.enable
    && lib.hasInfix "set editing-mode vi" c.programs.readline.extraConfig
    && c.programs.tmux.enable
    && c.programs.tmux.prefix == "C-a"
    && c.programs.fzf.enable
    && c.programs.fzf.historyWidget.command == ""
    && c.programs.mcfly.enable
    && !c.programs.atuin.enable
    && c.home.shellAliases.cp == "cp -i"
    && c.home.sessionVariables.MCFLY_KEYBINDINGS_VI == "true";

  homeShellDisabled =
    c:
    !c.programs.zsh.enable
    && !c.programs.tmux.enable
    && !c.programs.fzf.enable
    && !c.programs.mcfly.enable
    && !(c.home.shellAliases ? cp);

  homeFeaturesMatch =
    c: theme:
    c.editorconfig.enable
    && c.programs.git.enable
    && c.programs.gh.enable
    && c.programs.jujutsu.enable
    && c.programs.gpg.enable
    && c.programs.home-manager.enable
    && c.programs.ssh.enable
    && c.programs.git.settings.user.name == "feltnerm"
    && c.programs.git.signing.format == "ssh"
    && c.programs.jujutsu.settings.user.name == c.programs.git.settings.user.name
    && c.home.sessionVariables.CODE_HOME == "${c.home.homeDirectory}/code"
    && c.programs.nixvim.enable
    && c.programs.nixvim.plugins.codecompanion.enable
    && toString c.programs.nixvim.nixpkgs.source == toString inputs.nixvim.inputs.nixpkgs
    && c.programs.opencode.enable
    && c.programs.opencode.settings.enabled_providers == [ "openai" ]
    && c.stylix.enable
    && lib.hasSuffix "/${theme}.yaml" (toString c.stylix.base16Scheme)
    && c.services.yubikey-agent.enable
    && !c.services.gpg-agent.enable;

  hostedMatches =
    name: stateVersion: theme:
    let
      host = nixosConfigurations.${name};
      c = host.config;
      account = c.users.users.mark;
      hm = c.home-manager;
      profile = hm.users.mark;
    in
    c.networking.hostName == name
    && c.system.stateVersion == stateVersion
    && c.users.groups ? mark
    && account.isNormalUser
    && account.createHome
    && account.home == "/home/mark"
    && toString account.shell == toString host.pkgs.zsh
    && builtins.elem "mark" account.extraGroups
    && builtins.elem "wheel" account.extraGroups
    && !hm.useGlobalPkgs
    && hm.useUserPackages
    && hm.backupFileExtension == "bak"
    && profile.home.username == "mark"
    && profile.home.homeDirectory == "/home/mark"
    && profile.home.stateVersion == "25.05"
    && profile.programs.firefox.profiles.mark.name == "Mark Feltner"
    && homeDesktopMatches "mark" profile
    && homeFeaturesMatch profile theme
    && unfreeNarrow profile;

  standaloneMatches =
    c: directory:
    c.home.username == "mark"
    && c.home.homeDirectory == directory
    && c.home.stateVersion == "25.05"
    && lib.hasSuffix "/catppuccin-mocha.yaml" (toString c.stylix.base16Scheme)
    && homeDesktopDisabled c
    && unfreeNarrow c;

  # Keep the edge cases isolated from the production inventory.
  fixture = inputs.flake-parts.lib.evalFlakeModule { inherit inputs; } {
    imports = [
      ../../flake/den
      (import ../../flake/den/inventory.nix { configsPath = ./configs; })
      inputs.home-manager.flakeModules.default
    ];
  };
  synthetic = (fixture.extendModules { modules = [ ./synthetic.nix ]; }).config.flake;
  smokeHost = synthetic.nixosConfigurations.smoke;
  testHost = smokeHost.config;
  hostOnly = synthetic.nixosConfigurations.desktop-host-only.config;
  mac = synthetic.darwinConfigurations.smoke-mac;
  testMac = mac.config;
  macWithServices =
    (mac.extendModules {
      modules = [
        {
          homebrew.enable = true;
          nix-homebrew.user = "macuser";
          services.yabai.enable = true;
          services.skhd.enable = true;
          system.defaults.dock.autohide = false;
        }
      ];
    }).config;
  testHome = synthetic.homeConfigurations."testuser@smoke";
  inlineHome = synthetic.homeConfigurations.inline.config;
  shellHome = synthetic.homeConfigurations.shell-only.config;
  fullShellHome = synthetic.homeConfigurations.shell-full-only.config;
  developerHome = synthetic.homeConfigurations.developer-only.config;
  developerToolsHome = synthetic.homeConfigurations.developer-tools-only.config;
  fidoHome = synthetic.homeConfigurations.yubikey-fido-only;
  pivDisabledHome = synthetic.homeConfigurations.yubikey-piv-disabled;
  editorOnly = synthetic.homeConfigurations.editor-only.config;
  aiAddonOnly = synthetic.homeConfigurations.ai-addon-only.config;
  developerWithAi = synthetic.homeConfigurations.developer-with-ai.config;
  localAi = synthetic.homeConfigurations.local-ai.config;
  localAiLegacy = synthetic.homeConfigurations.local-ai-legacy.config;
  gpgOnly = synthetic.homeConfigurations.gpg-only;
  hostWithTypo =
    (fixture.extendModules {
      modules = [ { den.hosts.x86_64-linux.typo.loadConfg = false; } ];
    }).config.den.hosts.x86_64-linux.typo;
  invalidFixture = inputs.flake-parts.lib.evalFlakeModule { inherit inputs; } {
    imports = [
      ../../flake/den
      (import ../../flake/den/inventory.nix { configsPath = ./configs-invalid; })
      inputs.home-manager.flakeModules.default
    ];
  };
  invalid = builtins.tryEval (
    builtins.attrNames invalidFixture.config.flake.nixosConfigurations or { }
  );
in
{
  perSystem =
    { pkgs, system, ... }:
    {
      checks =
        lib.optionalAttrs (system == "x86_64-linux") {
          den-configurations =
            assert config.systems == systems;
            assert builtins.attrNames nixosConfigurations == hosts;
            assert (config.flake.darwinConfigurations or { }) == { };
            assert builtins.attrNames homeConfigurations == map (s: "mark@${s}") systems;
            assert builtins.all (s: !((config.flake.legacyPackages.${s} or { }) ? homeConfigurations)) systems;
            assert hostedMatches "codemonkey" "25.05" "catppuccin-mocha";
            assert hostedMatches "markbook" "25.11" "catppuccin-latte";
            assert kanataMatches "codemonkey" "K3";
            assert kanataMatches "markbook" "K2";
            assert !virtmark.services.kanata.enable && !(virtmark.systemd.services ? kanata-internalKeyboard);
            assert markbook.services.tlp.enable && markbook.services.thermald.enable;
            assert markbook.systemd.services ? tlp && markbook.systemd.services ? thermald;
            assert markbook.services.tlp.settings.CPU_SCALING_GOVERNOR_ON_AC == "performance";
            assert markbook.services.tlp.settings.CPU_SCALING_GOVERNOR_ON_BAT == "powersave";
            assert markbook.services.tlp.settings.CPU_ENERGY_PERF_POLICY_ON_AC == "performance";
            assert markbook.services.tlp.settings.CPU_ENERGY_PERF_POLICY_ON_BAT == "power";
            assert laptopDisabled nixosConfigurations.codemonkey.config && laptopDisabled virtmark;
            assert markbook.hardware.bluetooth.enable && markbook.hardware.bluetooth.powerOnBoot;
            assert markbook.services.blueman.enable && markbook.systemd.services ? bluetooth;
            assert bluetoothDisabled nixosConfigurations.codemonkey.config && bluetoothDisabled virtmark;
            assert builtins.all
              (
                name:
                networkMatches name {
                  networkManager = true;
                  firewall = false;
                  dhcp = false;
                }
              )
              [
                "codemonkey"
                "markbook"
              ];
            assert networkMatches "virtmark" {
              networkManager = false;
              firewall = true;
              dhcp = true;
            };
            assert builtins.elem 22 virtmark.networking.firewall.allowedTCPPorts;
            assert virtmark.networking.hostName == "virtmark" && virtmark.system.stateVersion == "25.11";
            assert virtmark.services.cloud-init.enable && virtmark.services.qemuGuest.enable;
            assert builtins.all securityMatches hosts;
            assert desktopMatches nixosConfigurations.codemonkey.config;
            assert desktopMatches markbook;
            assert desktopDisabled virtmark;
            assert builtins.all (name: fontsMatch nixosConfigurations.${name}) hosts;
            assert !(virtmark.users.users ? mark) && !(virtmark ? home-manager);
            assert standaloneMatches linuxHome.config "/home/mark";
            assert homeFeaturesMatch linuxHome.config "catppuccin-mocha";
            assert homeShellMatches linuxHome.config;
            assert homeShellMatches nixosConfigurations.codemonkey.config.home-manager.users.mark;
            assert homeShellMatches markbook.home-manager.users.mark;
            assert lib.hasSuffix ".drv" linuxHome.activationPackage.drvPath;
            assert builtins.all (
              name: lib.hasSuffix ".drv" nixosConfigurations.${name}.config.system.build.toplevel.drvPath
            ) hosts;
            assert lib.hasSuffix ".drv" virtmark.system.build.vm.drvPath;
            assert lib.hasSuffix ".drv" virtmark.system.build.vmWithBootLoader.drvPath;
            pkgs.runCommand "den-configurations" { } "touch $out";

          den-conventions =
            assert testHost.networking.hostName == "override-hostname";
            assert desktopDisabled testHost;
            assert homeDesktopMatches "desktopuser" testHost.home-manager.users.desktopuser;
            assert
              testHost.home-manager.users.desktopuser.programs.firefox.profiles.desktopuser.name == "desktopuser";
            assert homeDesktopDisabled testHost.home-manager.users.testuser;
            assert desktopMatches hostOnly;
            assert homeDesktopDisabled hostOnly.home-manager.users.desktopuser;
            assert homeDesktopDisabled inlineHome && homeDesktopDisabled testHome.config;
            assert homeShellDisabled inlineHome && homeShellDisabled testHost.home-manager.users.testuser;
            assert homeShellMatches shellHome;
            assert !shellHome.programs.git.enable;
            assert !shellHome.programs.gh.enable && !shellHome.programs.jujutsu.enable;
            assert !shellHome.programs.gpg.enable && !shellHome.editorconfig.enable;
            assert
              developerToolsHome.editorconfig.enable
              && developerToolsHome.editorconfig.settings."*".end_of_line == "lf";
            assert developerToolsHome.programs.git.enable && developerToolsHome.programs.jujutsu.enable;
            assert !developerToolsHome.programs.gh.enable && !developerToolsHome.programs.ssh.enable;
            assert developerToolsHome.programs.git.signing.format == "ssh";
            assert developerToolsHome.programs.gpg.enable && developerToolsHome.services.gpg-agent.enable;
            assert !developerToolsHome.services.yubikey-agent.enable;
            assert developerToolsHome.home.sessionVariables.CODE_HOME == "/home/testuser/code";
            assert developerToolsHome.programs.nixvim.enable;
            assert homeShellDisabled developerToolsHome;
            assert !shellHome.programs.nixvim.enable && !shellHome.programs.opencode.enable;
            assert !(shellHome.home.sessionVariables ? CODE_HOME) && !shellHome.services.yubikey-agent.enable;
            # `shell.default` keeps the interactive setup without the full toolkit.
            assert !shellHome.programs.btop.enable && !shellHome.programs.yazi.enable;
            assert !(hasPackage "glances" shellHome) && hasPackage "curl" shellHome;
            # `shell.full` composes the everyday shell with the broader toolkit.
            assert homeShellMatches fullShellHome;
            assert fullShellHome.programs.btop.enable && fullShellHome.programs.yazi.enable;
            assert hasPackage "glances" fullShellHome && hasPackage "unrar" fullShellHome;
            assert unfreeNarrow fullShellHome;
            assert developerHome.home.sessionVariables.CODE_HOME == "/home/testuser/code";
            assert developerHome.programs.nixvim.enable && developerHome.programs.nixvim.plugins.lsp.enable;
            assert
              toString developerHome.programs.nixvim.nixpkgs.source == toString inputs.nixvim.inputs.nixpkgs;
            assert
              !developerHome.programs.opencode.enable
              && !developerHome.programs.nixvim.plugins.codecompanion.enable;
            assert !developerHome.services.yubikey-agent.enable;
            assert editorOnly.programs.nixvim.enable && !editorOnly.programs.nixvim.plugins.lsp.enable;
            assert !(editorOnly.home.sessionVariables ? CODE_HOME);
            assert lib.hasSuffix "/gruvbox-dark-hard.yaml" (toString fidoHome.config.stylix.base16Scheme);
            assert !fidoHome.config.services.yubikey-agent.enable && fidoHome.config.services.gpg-agent.enable;
            assert builtins.elem fidoHome.pkgs.yubikey-manager fidoHome.config.home.packages;
            assert
              !(fidoHome.pkgs ? libsk-libfido2)
              || builtins.elem fidoHome.pkgs.libsk-libfido2 fidoHome.config.home.packages;
            # Explicitly disabling the agent restores gpg-agent.
            assert !pivDisabledHome.config.services.yubikey-agent.enable;
            assert pivDisabledHome.config.services.gpg-agent.enable;
            # The add-on supplies AI tools without pulling in the base setup.
            assert aiAddonOnly.programs.pi-coding-agent.enable;
            assert !aiAddonOnly.programs.nixvim.enable && !aiAddonOnly.programs.nixvim.plugins.lsp.enable;
            assert !(aiAddonOnly.home.sessionVariables ? CODE_HOME);
            assert developerWithAi.programs.nixvim.enable;
            assert developerWithAi.programs.nixvim.plugins.codecompanion.enable;
            assert developerWithAi.programs.nixvim.plugins.opencode.enable;
            assert builtins.any (k: k.key == "<leader>at") developerWithAi.programs.nixvim.keymaps;
            assert builtins.any (k: k.key == "<leader>oa") developerWithAi.programs.nixvim.keymaps;
            assert !developerWithAi.services.ollama.enable;
            assert localAi.services.ollama.enable && localAiLegacy.services.ollama.enable;
            assert !localAi.programs.pi-coding-agent.enable && !localAi.programs.nixvim.enable;
            # Plain GPG keeps the agent and its login hooks.
            assert gpgOnly.config.services.gpg-agent.enable;
            assert lib.hasInfix "gpgconf --launch gpg-agent" gpgOnly.config.programs.zsh.loginExtra;
            assert lib.hasInfix "gpgconf --launch gpg-agent" gpgOnly.config.programs.bash.profileExtra;
            # PIV mode disables gpg-agent and omits its login hooks.
            assert !markbook.home-manager.users.mark.services.gpg-agent.enable;
            assert
              !(lib.hasInfix "gpgconf --launch gpg-agent" markbook.home-manager.users.mark.programs.zsh.loginExtra);
            assert
              !(lib.hasInfix "gpgconf --launch gpg-agent" markbook.home-manager.users.mark.programs.bash.profileExtra);
            # tmux helpers follow the tmux enable flag.
            assert hasPackage "tmuxn" shellHome;
            assert !(hasPackage "tmuxn" inlineHome);
            assert testHost.security.sudo.execWheelOnly && testHost.security.rtkit.enable;
            assert !testHost.services.openssh.enable && !testHost.boot.initrd.network.ssh.enable;
            assert testHost.environment.variables.DEN_HOST == "host-fallback";
            assert smokeHost.options ? disko.devices;
            assert testHost.services.kanata.keyboards.internalKeyboard.devices == [ "/dev/input/fixture" ];
            assert !testHost.services.kanata.enable && !(testHost.systemd.services ? kanata-internalKeyboard);
            assert testHost.environment.variables.DEN_USER == "user-default";
            assert testHost.users.users.testuser.description == "inline-user";
            assert testHost.users.users.account.name == "account" && !(testHost.home-manager.users ? account);
            assert toString testHost.users.users.account.shell == toString smokeHost.pkgs.zsh;
            assert testHost.users.users.account-with-shell-override.shell == "/bin/sh";
            assert !(testHost.home-manager.users ? account-with-shell-override);
            assert testHost.users.users.renamed-login.description == "renamed-account";
            assert !(testHost.users.users ? renamed);
            assert !(testHost.environment.variables ? DEN_UNACCEPTED_USER);
            # Acceptance boundary: `true` forwards the account's user-scoped OS
            # content to the host; an omitted field does not.
            assert testHost.environment.variables.DEN_ACCEPTED_USER == "accepted";
            assert !(testHost.environment.variables ? DEN_UNACCEPTED_BY_DEFAULT);
            assert !testHost.users.users.testuser.createHome;
            assert testHost.home-manager.users.testuser.home.homeDirectory == "/custom-home";
            assert
              testHost.home-manager.users.testuser.home.sessionVariables.DEN_HOST_HOME == "host-home-fallback";
            assert
              testHost.home-manager.users.testuser.home.sessionVariables.DEN_SHARED_HOME == "shared-fallback";
            assert testHome.config.home.sessionVariables.DEN_SHARED_HOME == "shared-fallback";
            assert !(testHome.config.home.sessionVariables ? DEN_HOST_HOME);
            assert testHome.config.home.sessionVariables.DEN_OS == "override-hostname";
            assert testHome.config.home.sessionVariables.DEN_HOME == "inline-home";
            assert
              inlineHome.home.username == "testuser" && !(inlineHome.home.sessionVariables ? DEN_SHARED_HOME);
            assert testHome.options ? age;
            # Force the entity schema, not the later convention-file lookup.
            assert !(builtins.tryEval (builtins.attrNames hostWithTypo)).success;
            # A discovered host with no module and no `module = null` is rejected.
            assert !invalid.success;
            pkgs.runCommand "den-conventions" { } "touch $out";
        }
        // {
          den-darwin-defaults =
            assert testMac.system.primaryUser == "macuser";
            assert testMac.system.keyboard.enableKeyMapping && testMac.system.keyboard.remapCapsLockToEscape;
            assert
              testMac.system.defaults.dock.autohide && testMac.system.defaults.finder.AppleShowAllExtensions;
            assert testMac.security.pam.services.sudo_local.touchIdAuth;
            assert
              testMac.nix.gc.interval.Hour == 4 && builtins.elem "@admin" testMac.nix.settings.trusted-users;
            assert builtins.elem mac.pkgs.nerd-fonts.iosevka testMac.fonts.packages;
            assert !testMac.homebrew.enable && !testMac.nix-homebrew.enable;
            assert !testMac.services.yabai.enable && !testMac.services.skhd.enable;
            assert testMac.home-manager.users.macuser.home.homeDirectory == "/Users/macuser";
            assert homeDesktopDisabled testMac.home-manager.users.macuser;
            assert !(testMac.home-manager.users.macuser ? age);
            assert macWithServices.nix-homebrew.enable;
            assert
              !macWithServices.homebrew.onActivation.autoUpdate && macWithServices.homebrew.onActivation.upgrade;
            assert macWithServices.homebrew.onActivation.cleanup == "none";
            assert macWithServices.services.yabai.config.layout == "bsp";
            assert lib.hasInfix "yabai -m window --focus west" macWithServices.services.skhd.skhdConfig;
            assert !macWithServices.system.defaults.dock.autohide;
            assert lib.hasSuffix ".drv" testMac.system.build.toplevel.drvPath;
            pkgs.runCommand "den-darwin-defaults" { } "touch $out";
        };
    };
}
