{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkMerge [
    { environment.systemPackages = [ pkgs.xdg-utils ]; }

    (lib.mkIf config.services.pipewire.enable {
      services.pipewire = {
        alsa.enable = lib.mkDefault true;
        pulse.enable = lib.mkDefault true;
      };
    })

    (lib.mkIf config.programs.hyprland.enable {
      programs.hyprlock.enable = true;
      security.pam.services.hyprlock = { };
      services.hypridle.enable = true;

      security.polkit.enable = true;
      services.gnome.gnome-keyring.enable = true;

      xdg.portal = {
        enable = lib.mkDefault true;
        wlr.enable = true;
        extraPortals = [ ];
      };

      programs.hyprland.withUWSM = lib.mkDefault true;
      programs.uwsm = {
        enable = lib.mkDefault true;
        waylandCompositors.hyprland = {
          prettyName = "Hyprland";
          comment = "Hyprland compositor managed by UWSM";
          binPath = lib.mkDefault "/run/current-system/sw/bin/Hyprland";
        };
      };

      services.xserver.enable = lib.mkDefault false;

      services.displayManager.regreet.enable = lib.mkDefault true;
      services.greetd = lib.mkIf config.services.greetd.enable {
        restart = lib.mkDefault true;
        settings =
          let
            hyprlandConf = pkgs.writeTextFile {
              name = "hyprland.conf";
              text = ''
                exec-once = regreet; uwsm stop
                misc {
                    disable_hyprland_logo = true
                    disable_splash_rendering = true
                    disable_hyprland_qtutils_check = true
                }

              '';
            };
          in
          {
            user = "greeter";
            command = "Hyprland --config ${hyprlandConf}";
          };
      };
    })
  ];
}
