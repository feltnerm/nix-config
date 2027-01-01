{
  config,
  lib,
  ...
}:
{
  programs = {
    git = {
      settings.user = {
        name = "feltnerm";
        email = "feltner.mj@gmail.com";
      };
      signing.key = "~/.ssh/id_ed25519_sk.pub";
    };

    jujutsu.settings.user = {
      name = "feltnerm";
      email = "feltner.mj@gmail.com";
    };

    opencode = {
      enable = true;
      settings = {
        enabled_providers = [ "openai" ];
        provider.openai = { };
      };
    };
  };

  # glances 4.5.7 pulls this in. Remove the exception once nixpkgs ships a fix for CVE-2026-120459.
  nixpkgs.config.permittedInsecurePackages = [ "python3.14-python-jose-3.5.0" ];

  home = {
    stateVersion = "25.05";
  };

  # Mark's Firefox identity. The profile key and id come from the desktop
  # module; only the display name is personal.
  programs.firefox.profiles.mark.name = lib.mkIf config.programs.firefox.enable "Mark Feltner";
}
