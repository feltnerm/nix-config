{
  pkgs,
  config,
  lib,
  ...
}:
{

  nix = lib.mkIf config.nix.enable {
    gc = {
      automatic = lib.mkDefault true;
      interval = {
        Hour = lib.mkDefault 4;
        Minute = lib.mkDefault 0;
        Weekday = lib.mkDefault 7;
      };
    };

    settings = {
      # Give admins enhanced nix privs
      trusted-users = [ "@admin" ];
      auto-optimise-store = lib.mkDefault false;
    };
  };

  # enable Touch ID sudo authentication
  security.pam.services.sudo_local.touchIdAuth = lib.mkDefault true;

  system.keyboard = {
    enableKeyMapping = lib.mkDefault true;
    remapCapsLockToEscape = lib.mkDefault true;
  };
  system.defaults = {
    # GlobalPreferences.com.apple = {
    #   # disable mouse acceleration
    #   mouse.scaling = -1;

    #   # sound.beep.sound = "";
    # };

    # Firewall configuration examples (commented):
    # alf.globalstate = 1;                # enable firewall
    # alf.stealthenabled = 1;             # drop ICMP pings
    # alf.allowdownloadsignedenabled = 1; # allow signed downloads
    # alf.allowsignedenabled = 1;         # allow signed apps

    dock = {
      appswitcher-all-displays = lib.mkDefault true;
      autohide = lib.mkDefault true;
      autohide-delay = lib.mkDefault 0.100;
      dashboard-in-overlay = lib.mkDefault false;
      mru-spaces = lib.mkDefault false;
      show-recents = lib.mkDefault false;
      showhidden = lib.mkDefault true;
    };

    finder = {
      # show file extensions in Finder
      AppleShowAllExtensions = lib.mkDefault true;

      # show hidden files in Finder
      AppleShowAllFiles = lib.mkDefault true;

      # disable warning when changing file extension
      FXEnableExtensionChangeWarning = lib.mkDefault false;

      # list view
      # "icnv" = Icon view, "Nlsv" = List view, "clmv" = Column View, "Flwv" = Gallery View The default is icnv.
      FXPreferredViewStyle = lib.mkDefault "Nlsv";

      # show full POSIX path
      _FXShowPosixPathInTitle = lib.mkDefault true;

      # show folders first when sorting by name
      _FXSortFoldersFirst = lib.mkDefault true;

      # show path breadcrumbs
      ShowPathbar = lib.mkDefault true;

      # show disk space stats at the bottom of finder windows
      ShowStatusBar = lib.mkDefault true;

      QuitMenuItem = lib.mkDefault true;
    };

    menuExtraClock = {
      # 24-hour clock
      Show24Hour = lib.mkDefault true;
      ShowDate = lib.mkDefault 1;
    };

    screencapture = {
      # immediately open screenshots in preview
      target = lib.mkDefault "preview";
      type = lib.mkDefault "png";
    };

    loginwindow = {
      DisableConsoleAccess = lib.mkDefault true;
      GuestEnabled = lib.mkDefault false;
    };

    NSGlobalDomain = {
      AppleEnableMouseSwipeNavigateWithScrolls = lib.mkDefault true;

      # 24-hour clock
      AppleICUForce24HourTime = lib.mkDefault true;

      # dark mode
      AppleInterfaceStyle = lib.mkDefault "Dark";

      # always show scroll bars
      AppleShowScrollBars = lib.mkDefault "Always";

      # key repeat (values depend on hardware/preferences)
      InitialKeyRepeat = lib.mkDefault 10;
      KeyRepeat = lib.mkDefault 2;

      # stop messing with my text, Apple
      NSAutomaticCapitalizationEnabled = lib.mkDefault false;
      NSAutomaticDashSubstitutionEnabled = lib.mkDefault false;
      NSAutomaticSpellingCorrectionEnabled = lib.mkDefault false;

      # 1 (small), 2 (medium), 3 (large)
      NSTableViewDefaultSizeMode = lib.mkDefault 3;

      # use F1, F2, etc. as standard function keys
      "com.apple.keyboard.fnState" = lib.mkDefault true;
      # enable tap-to-click
      "com.apple.mouse.tapBehavior" = lib.mkDefault 1;
      # no beep
      "com.apple.sound.beep.feedback" = lib.mkDefault 0;
      # disable "natural" scroll
      "com.apple.swipescrolldirection" = lib.mkDefault false;
    };

    WindowManager = {
      # disable apple tiling
      EnableTilingByEdgeDrag = lib.mkDefault false;
      EnableTilingOptionAccelerator = lib.mkDefault false;
      EnableTopTilingByEdgeDrag = lib.mkDefault false;

      # disable stage man
      GloballyEnabled = lib.mkDefault false;
      # click wallpaper to reveal desktop
      EnableStandardClickToShowDesktop = lib.mkDefault true;
    };

    controlcenter = {
      AirDrop = lib.mkDefault false;
      BatteryShowPercentage = lib.mkDefault true;
      Bluetooth = lib.mkDefault true;
      Display = lib.mkDefault false;
      FocusModes = lib.mkDefault false;
      NowPlaying = lib.mkDefault false;
      Sound = lib.mkDefault true;
    };

    # ActivityMonitor = {};
    # AppleFontSmoothing = null;
    # CustomSystemPreferences = {};
    # CustomUserPreferences = {};
  };

  # allow nix to manage fonts
  fonts = {
    packages = with pkgs; [
      # sans fonts
      comic-neue
      source-sans

      # monospace
      nerd-fonts.hack
      nerd-fonts.jetbrains-mono
      nerd-fonts.iosevka
      nerd-fonts.blex-mono
    ];
  };

}
