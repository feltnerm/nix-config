{
  config = {
    feltnerm = {
      developer = {
        ai.opencode = {
          enable = true;
          provider.name = "openai";
        };
        git = {
          identity = {
            username = "feltnerm";
            email = "feltner.mj@gmail.com";
            signingKey = "~/.ssh/id_ed25519_sk.pub";
          };
        };
      };

    };

    # glances 4.5.7 pulls this in. Remove the exception once nixpkgs ships a fix for CVE-2026-120459.
    nixpkgs.config.permittedInsecurePackages = [ "python3.14-python-jose-3.5.0" ];

    home = {
      stateVersion = "25.05";
    };

  };
}
