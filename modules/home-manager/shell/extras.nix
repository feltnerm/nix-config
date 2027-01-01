{
  lib,
  pkgs,
  ...
}:
{
  # Additional programs and the broad package collection that the `shell.full`
  # aspect layers on top of the everyday shell in ./default.nix. Tools already
  # provided by the everyday shell are not repeated.
  programs = {
    btop = {
      enable = lib.mkDefault true;
      settings = {
        vim_keys = true;
      };
    };
    info.enable = lib.mkDefault true;
    mise.enable = lib.mkDefault true;
    nix-index.enable = lib.mkDefault true;
    yazi = {
      enable = lib.mkDefault true;
      shellWrapperName = lib.mkDefault "yy";
    };
  };

  home = {
    shellAliases.oracow = "${pkgs.fortune}/bin/fortune | ${pkgs.cowsay}/bin/cowsay";

    packages =
      let
        # development tools
        developmentPkgs = [
          pkgs.ack
          pkgs.fd
          pkgs.fpp
          pkgs.bottom
          pkgs.killall
          pkgs.lsof
          pkgs.glances
          pkgs.gawk
          pkgs.unrar
          pkgs.poppler
          pkgs.imagemagick
          pkgs.dust
          pkgs.procs
          pkgs.tokei
          pkgs.vivid
        ];

        # file browsers
        fileBrowsers = [
          pkgs.dua
          pkgs.ncdu_1
        ];

        # networking tools
        networkingPkgs = [
          pkgs.mosh
          pkgs.mtr
          pkgs.openssl
          pkgs.openvpn
          pkgs.prettyping
          pkgs.rclone
          pkgs.speedtest-cli
          pkgs.sshfs
          pkgs.trippy
          pkgs.hexyl
          pkgs.httpie
          pkgs.lynx
          pkgs.surfraw
        ];

        # fun/toys
        funPkgs = [
          pkgs.cowsay
          pkgs.figlet
          pkgs.fortune
          pkgs.lolcat
          pkgs.fastfetch
          pkgs.toilet
          pkgs.ascii-image-converter
          pkgs.asciinema
          pkgs.nyancat
          pkgs.yt-dlp
          pkgs.golazo
        ];

      in
      developmentPkgs
      ++ fileBrowsers
      ++ networkingPkgs
      ++ funPkgs
      # custom local packages via pkgs-by-name
      ++ (
        let
          byname = pkgs.by-name or { };
        in
        builtins.filter (p: p != null) [
          (byname.greet or null)
          (byname.chuckscii or null)
          (byname.screensaver or null)
          (byname.year-progress or null)
        ]
      );
  };
}
