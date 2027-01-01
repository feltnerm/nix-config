{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Everyday shell: the interactive experience and a small set of tools worth
  # having on any machine you log into. The broader toolkit lives in
  # ./extras.nix, which the `shell.full` aspect composes on top of this.
  programs = {
    bat.enable = lib.mkDefault true;
    dircolors.enable = lib.mkDefault true;
    direnv = {
      enable = lib.mkDefault true;
      nix-direnv.enable = true;
    };
    eza = {
      enable = lib.mkDefault true;
      icons = lib.mkDefault "auto";
      git = lib.mkDefault true;
    };
    fzf = {
      enable = lib.mkDefault true;
      # disable fzf for shell history
      historyWidget.command = lib.mkIf config.programs.mcfly.enable "";
    };
    htop.enable = lib.mkDefault true;
    jq.enable = lib.mkDefault true;
    mcfly.enable = lib.mkDefault true;
    readline.enable = lib.mkDefault true;
    ripgrep.enable = lib.mkDefault true;
    starship = {
      enable = lib.mkDefault true;
      settings = {
        add_newline = true;
      };
    };
    tealdeer.enable = lib.mkDefault true;
    tmux.enable = lib.mkDefault true;
    zoxide.enable = lib.mkDefault true;
    zsh.enable = lib.mkDefault true;
  };

  xdg = {
    enable = lib.mkDefault true;
    userDirs = {
      enable = lib.mkDefault false;
      createDirectories = lib.mkDefault false;
    };
  };

  home = {
    # don't display login message
    file.".hushlogin" = {
      text = "";
    };

    # if mcfly is enabled, set VI keybindings in env
    sessionVariables = lib.mkIf config.programs.mcfly.enable {
      MCFLY_KEYBINDINGS_VI = "true";
      MCFLY_KEYBINDINGS_EMACS = "false";
    };

    shellAliases = {
      cp = "cp -i"; # write error instead of overwriting
      mv = "mv -i";
      rm = "rm -ir";

      cpv = "${pkgs.rsync}/bin/rsync -pogr --progress";
      cpp = "${pkgs.rsync}/bin/rsync -Wavp --human-readable --progress $1 $2";

      weather = "${pkgs.curl}/bin/curl wttr.in";
    };

    # `base` is the small set worth having on any machine; curl and rsync back
    # the aliases above.
    packages = [
      pkgs.zsh
      pkgs.vim
      pkgs.git
      pkgs.man
      pkgs.readline
      pkgs.ripgrep
      pkgs.curl
      pkgs.wget
      pkgs.rsync
      pkgs.unzip
      pkgs.tree
    ];
  };
}
