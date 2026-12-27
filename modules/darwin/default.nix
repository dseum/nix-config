{
  config,
  lib,
  self,
  pkgs,
  user,
  ...
}:
let
  sharedSystemPackages = import ../shared/system-packages.nix { inherit pkgs; };
in
{
  imports = [
    ../shared
    ./home-manager.nix
  ];
  environment = {
    # babelfish mis-translates POSIX $PATH manipulation; fish handles REX_BIN_DIR natively
    etc."fish/interactiveShellInit.fish".source = lib.mkForce pkgs.emptyFile;
    interactiveShellInit = ''
      if [ -n "$REX_BIN_DIR" ] && [ "''${PATH%%:*}" != "$REX_BIN_DIR" ]; then
        export PATH="$REX_BIN_DIR:$PATH"
      fi
    '';
    shells = [
      pkgs.zsh
    ];
    systemPackages = sharedSystemPackages ++ [
      pkgs.appcleaner
      pkgs.tailscale-gui
    ];
  };
  homebrew = {
    enable = true;
    casks = [
      "google-chrome"
      "ghostty"
      "orbstack"
    ];
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      extraEnv.HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS = "1";
      upgrade = true;
    };
  };
  # FIXME: Work around org.nixos.activate-system aborting on TCC App Management at boot before applying hidutil
  launchd.user.agents.user-key-mapping = lib.mkIf config.system.keyboard.enableKeyMapping {
    serviceConfig = {
      ProgramArguments = [
        "/usr/bin/hidutil"
        "property"
        "--set"
        (builtins.toJSON { UserKeyMapping = config.system.keyboard.userKeyMapping; })
      ];
      RunAtLoad = true;
    };
  };
  networking = {
    knownNetworkServices = [
      "Wi-Fi"
    ];
    dns = [
      "1.1.1.1"
      "1.0.0.1"
      "2606:4700:4700::1111"
      "2606:4700:4700::1001"
    ];
    hostName = "darwin";
  };
  nix = {
    gc.interval = {
      Hour = 2;
      Minute = 30;
    };
  };
  nix-homebrew = {
    inherit user;
    enable = true;
    enableFishIntegration = false;
  };
  nixpkgs.overlays = [
    (_final: prev: {
      # FIXME: lldb 23 fails on Darwin because `xcrun codesign` cannot find `codesign`
      lldb = prev.lldb_22;
    })
  ];
  power.sleep = {
    computer = 20;
    display = 15;
  };
  programs = {
    fish = {
      enable = true;
      useBabelfish = true;
      interactiveShellInit =
        let
          brewPrefix = config.homebrew.prefix;
        in
        ''
          set --global --export HOMEBREW_PREFIX "${brewPrefix}"
          set --global --export HOMEBREW_CELLAR "${brewPrefix}/Cellar"
          set --global --export HOMEBREW_REPOSITORY "${brewPrefix}/Library/.homebrew-is-managed-by-nix"
          fish_add_path --global --move --path "${brewPrefix}/bin" "${brewPrefix}/sbin"
          if test -n "$MANPATH"
            set --global --export MANPATH (string replace --regex '^:*(.*?):*$' ':$1' -- "$MANPATH")
          end
          if not set --query INFOPATH
            set INFOPATH ""
          end
          set --global --export INFOPATH "${brewPrefix}/share/info" $INFOPATH
        '';
    };
    zsh.enable = true;
  };
  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };
  services = {
    openssh.enable = true;
    skhd.enable = true;
    yabai = {
      enable = true;
      enableScriptingAddition = true;
    };
  };
  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    defaults = {
      CustomUserPreferences."com.superlogical.rex" = {
        "Workspace.appearance" = "dark";
        "Workspace.showsPaneHeaders" = false;
        "Workspace.terminalFontName" = "IBMPlexMono";
        "Workspace.terminalFontPointSize" = 13;
        "Workspace.terminalFontSmoothing" = true;
        "Workspace.terminalAllowsLigatures" = false;
        "Workspace.terminalCursorStyle" = "block";
        "Workspace.terminalCursorStyleForced" = false;
        "Workspace.terminalCursorBlinkIntervalMilliseconds" = 0;
        "Workspace.terminalCursorBlinkUsesCustomInterval" = false;
        "Workspace.terminalCopyOnSelect" = true;
        "Workspace.terminalUsesDisplayP3" = true;
        "Workspace.terminalStartupCommand" = "${pkgs.fish}/bin/fish --interactive --login";
        "Workspace.terminalUseThemePalette" = false;
        "Workspace.terminalImproveTextContrast" = false;
        "Workspace.lightUsesExtendedThemePalette" = false;
        "Workspace.darkUsesExtendedThemePalette" = false;
        "rex.client.remoteControl" = true;
      };
      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.0;
        persistent-apps = [
          "/Applications/Nix Apps/Helium.app"
          "/System/Applications/Mail.app"
          "/System/Applications/Calendar.app"
          "/Applications/Nix Apps/Spotify.app"
          "/Applications/Rex.app"
          "/Applications/Nix Apps/Slack.app"
          "/Applications/WhatsApp.app"
          "/Applications/Nix Apps/Signal.app"
          "/System/Applications/System Settings.app"
        ];
        launchanim = false;
        mru-spaces = false;
        show-recents = false;
        wvous-br-corner = 1;
      };
      finder = {
        _FXSortFoldersFirst = true;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = false;
        CreateDesktop = false;
        FXEnableExtensionChangeWarning = false;
        FXPreferredViewStyle = "clmv";
        FXRemoveOldTrashItems = true;
        NewWindowTarget = "Home";
      };
      hitoolbox.AppleFnUsageType = "Change Input Source";
      loginwindow.GuestEnabled = false;
      menuExtraClock = {
        Show24Hour = true;
        ShowAMPM = false;
        ShowDate = 1;
      };
      NSGlobalDomain = {
        AppleEnableMouseSwipeNavigateWithScrolls = false;
        AppleEnableSwipeNavigateWithScrolls = false;
        AppleICUForce24HourTime = true;
        AppleMeasurementUnits = "Centimeters";
        AppleScrollerPagingBehavior = true;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = false;
        AppleSpacesSwitchOnActivate = false;
        AppleTemperatureUnit = "Celsius";
      };
      WindowManager = {
        EnableStandardClickToShowDesktop = false;
        EnableTiledWindowMargins = false;
        EnableTilingByEdgeDrag = false;
        EnableTilingOptionAccelerator = false;
        EnableTopTilingByEdgeDrag = false;
        StandardHideDesktopIcons = true;
        StandardHideWidgets = true;
      };
    };
    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToEscape = true;
    };
    primaryUser = user;
    stateVersion = 6;
  };
  users.users.${user} = {
    home = "/Users/${user}";
    isHidden = false;
  };
}
