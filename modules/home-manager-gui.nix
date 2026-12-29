{
  config,
  pkgs,
  home-manager,
  elkfarm,
  hadaka-agent,
  pixyank,
  ...
}:
{
  imports = [ (import "${home-manager}/nixos") ];

  # i3lock
  security.pam.services.i3lock = {
    enable = true;
    text = ''
      auth include login
      account include login
      password include login
      session include login
    '';
  };

  home-manager.users.user = {

    home.packages = with pkgs; [
      # awesome
      pamixer
      picom
      pavucontrol
      acpilight
      i3lock-color
      networkmanagerapplet
      networkmanager-openvpn

      # utils
      elkfarm
      hadaka-agent
      pixyank
      sops
      # the capture overlay must bypass the window manager, awesomewm places it
      # under the wibar otherwise
      (flameshot.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/widgets/capture/capturewidget.cpp \
            --replace-fail "if (DesktopInfo().waylandDetected()) {" "if (true) {"
        '';
      }))
    ];

    home.file.".config/awesome".source = builtins.fetchGit {
      url = "https://github.com/MarmaladeSky/awesomewm.git";
      rev = "d6320521583938711b04e33c7feb734792532f16";
      submodules = true;
    };

    # Awesome's rc.lua starts Picom with this file. Disable the package's XDG autostart.
    xdg.configFile."picom/picom.conf".text = ''
      backend = "xrender";
      vsync = false;
    '';
    xdg.configFile."autostart/picom.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=picom
      Hidden=true
    '';

    # required by awesomewm
    home.file.".config/flameshot/flameshot.ini" = {
      force = true;
      text = ''
        [General]
        contrastOpacity=188
        useX11LegacyScreenshot=true
      '';
    };

    # default applications
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = "thunar.desktop";
        "video/mp4" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "video/quicktime" = "mpv.desktop";
        "video/x-msvideo" = "mpv.desktop";
      };
    };
  };
}
