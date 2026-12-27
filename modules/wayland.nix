{
  config,
  lib,
  pkgs,
  noctalia-shell,
  ...
}:
{
  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    rofi
    xwayland-satellite
    wl-clipboard
  ];

  home-manager.users.user = {
    imports = [ noctalia-shell.homeModules.default ];

    programs.noctalia = {
      enable = true;
      settings = {
        bar.default = {
          smart_auto_hide = true;
          reserve_space = false;
        };
        wallpaper.default.path = "~/.config/awesome/themes/default/background.png";
      };
    };

    programs.foot = {
      enable = true;
      settings.main.shell = "fish";
    };
  };

  home-manager.users.user.home.file.".config/niri/config.kdl".text = ''
    spawn-at-startup "noctalia"
    spawn-at-startup "xwayland-satellite" ":69"
    spawn-at-startup "blueman-applet"

    environment {
        DISPLAY ":69"
    }

    prefer-no-csd

    screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

    animations {
        off
    }

    input {
        keyboard {
            xkb {
                layout "us,ru"
                options "grp:caps_toggle"
            }
        }
        touchpad {
            tap
        }
        focus-follows-mouse
    }

    layout {
        gaps 0
        default-column-width { proportion 0.5; }
        focus-ring {
            off
        }
        border {
            off
        }
        struts {
            left 0
            right 0
            top 0
            bottom 0
        }
    }

    binds {
        Mod+S { show-hotkey-overlay; }
        Mod+W { toggle-overview; }
        Mod+Shift+Q { quit; }
        Mod+L repeat=false hotkey-overlay-title="Lock Screen" { spawn-sh "noctalia msg session lock && sleep 1 && niri msg action power-off-monitors"; }

        Mod+Return hotkey-overlay-title="Terminal" { spawn "foot"; }
        Mod+P hotkey-overlay-title="Applications" { spawn "rofi" "-show" "drun"; }
        Mod+R hotkey-overlay-title="Run Command" { spawn "rofi" "-show" "run"; }

        Mod+J            { focus-window-down-or-column-right; }
        Mod+K            { focus-window-up-or-column-left; }
        Mod+Up           { focus-window-up; }
        Mod+Down         { focus-window-down; }
        Mod+Tab          { focus-window-previous; }
        Mod+Shift+J      { move-column-right; }
        Mod+Shift+K      { move-column-left; }
        Mod+Ctrl+Left    { move-column-left; }
        Mod+Ctrl+Right   { move-column-right; }
        Mod+Ctrl+Up      { move-window-up; }
        Mod+Ctrl+Down    { move-window-down; }
        Mod+Ctrl+Return  { move-column-to-first; }
        Mod+BracketLeft  { consume-or-expel-window-left; }
        Mod+BracketRight { consume-or-expel-window-right; }

        Mod+Shift+C    { close-window; }
        Mod+Ctrl+Space { toggle-window-floating; }
        Mod+F          { fullscreen-window; }
        Mod+M          { maximize-column; }
        Mod+C          { center-column; }

        Mod+Space       { switch-preset-column-width; }
        Mod+Shift+Space { switch-preset-column-width-back; }
        Mod+Minus       { set-column-width "-10%"; }
        Mod+Equal       { set-column-width "+10%"; }

        Mod+Ctrl+J { focus-monitor-next; }
        Mod+Ctrl+K { focus-monitor-previous; }
        Mod+O      { move-window-to-monitor-next; }

        Mod+Left      { focus-workspace-up; }
        Mod+Right     { focus-workspace-down; }
        Mod+Page_Up   { focus-workspace-up; }
        Mod+Page_Down { focus-workspace-down; }
        Mod+Escape    { focus-workspace-previous; }

        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }

        Mod+Shift+1 { move-window-to-workspace 1; }
        Mod+Shift+2 { move-window-to-workspace 2; }
        Mod+Shift+3 { move-window-to-workspace 3; }
        Mod+Shift+4 { move-window-to-workspace 4; }
        Mod+Shift+5 { move-window-to-workspace 5; }
        Mod+Shift+6 { move-window-to-workspace 6; }
        Mod+Shift+7 { move-window-to-workspace 7; }
        Mod+Shift+8 { move-window-to-workspace 8; }
        Mod+Shift+9 { move-window-to-workspace 9; }

        XF86AudioRaiseVolume  allow-when-locked=true { spawn "noctalia" "msg" "volume-up"; }
        XF86AudioLowerVolume  allow-when-locked=true { spawn "noctalia" "msg" "volume-down"; }
        XF86AudioMute         allow-when-locked=true { spawn "noctalia" "msg" "volume-mute"; }
        XF86MonBrightnessUp   allow-when-locked=true { spawn "noctalia" "msg" "brightness-up"; }
        XF86MonBrightnessDown allow-when-locked=true { spawn "noctalia" "msg" "brightness-down"; }

        Alt+Shift+F4 { spawn "flameshot" "gui"; }
        Alt+Shift+F5 hotkey-overlay-title="Capture Text" { spawn "pixyank"; }
        Print        { screenshot; }
        Ctrl+Print   { screenshot-screen; }
        Alt+Print    { screenshot-window; }
    }
  '';

  systemd.user.services.picom = lib.mkIf config.services.picom.enable {
    unitConfig.ConditionEnvironment = "!WAYLAND_DISPLAY";
  };

  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json" =
    lib.mkIf (lib.elem "nvidia" config.services.xserver.videoDrivers) {
      text = builtins.toJSON {
        rules = [
          {
            pattern = {
              feature = "procname";
              matches = "niri";
            };
            profile = "Limit Free Buffer Pool On Wayland Compositors";
          }
        ];
        profiles = [
          {
            name = "Limit Free Buffer Pool On Wayland Compositors";
            settings = [
              {
                key = "GLVidHeapReuseRatio";
                value = 0;
              }
            ];
          }
        ];
      };
    };
}
