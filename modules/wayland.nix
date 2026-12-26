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
        Mod+Shift+Slash { show-hotkey-overlay; }

        Mod+T { spawn "sakura"; }
        Mod+P { spawn "rofi" "-show" "drun"; }
        Mod+Shift+C { close-window; }
        Mod+V { toggle-window-floating; }

        Mod+Left  { focus-column-left; }
        Mod+Right { focus-column-right; }
        Mod+Up    { focus-window-up; }
        Mod+Down  { focus-window-down; }
        Mod+H     { focus-column-left; }
        Mod+L     { focus-column-right; }
        Mod+K     { focus-window-up; }
        Mod+J     { focus-window-down; }

        Mod+Ctrl+Left  { move-column-left; }
        Mod+Ctrl+Right { move-column-right; }
        Mod+Ctrl+Up    { move-window-up; }
        Mod+Ctrl+Down  { move-window-down; }

        Mod+Page_Down { focus-workspace-down; }
        Mod+Page_Up   { focus-workspace-up; }

        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }

        Mod+Shift+1 { move-column-to-workspace 1; }
        Mod+Shift+2 { move-column-to-workspace 2; }
        Mod+Shift+3 { move-column-to-workspace 3; }
        Mod+Shift+4 { move-column-to-workspace 4; }
        Mod+Shift+5 { move-column-to-workspace 5; }

        Mod+R       { switch-preset-column-width; }
        Mod+F       { maximize-column; }
        Mod+Shift+F { fullscreen-window; }
        Mod+C       { center-column; }
        Mod+Minus   { set-column-width "-10%"; }
        Mod+Equal   { set-column-width "+10%"; }

        Alt+Shift+F4 { spawn "sh" "-c" "flameshot gui"; }

        Print      { screenshot; }

        Ctrl+Print { screenshot-screen; }
        Alt+Print  { screenshot-window; }

        Mod+Shift+E { quit; }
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
