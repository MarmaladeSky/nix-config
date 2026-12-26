{
  pkgs,
  lib,
  disko,
  ...
}:
{
  imports = [
    disko.nixosModules.disko
    ./disko.nix
  ];

  system.stateVersion = "25.05";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.logind.settings.Login.extraConfig = ''
    # don’t shutdown when power button is short-pressed
    HandlePowerKey=ignore
  '';

  time.timeZone = "UTC";
  networking.hostName = "thinkpad";
  networking.networkmanager.enable = true;

  sops = {
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="backlight", ACTION=="add", \
    RUN+="${pkgs.coreutils}/bin/chgrp video /sys$devpath/brightness", \
    RUN+="${pkgs.coreutils}/bin/chmod g+w /sys$devpath/brightness"
  '';

  users.users.user = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
    ];
  };

  # somehow it gets enabled
  systemd.user.services.orca.enable = false;

  services = {
    fwupd.enable = true;

    syncthing = {
      enable = true;
      openDefaultPorts = true;
      configDir = "/home/user/.config/syncthing";
      user = "user";
      group = "users";
      settings = {
        devices =
          let
            ids = {
              fw12 = "AAAAAAA-AAAAAAA-AAAAAAA-AAAAAAA-AAAAAAA-AAAAAAA-AAAAAAA-AAAAAAA";
              fw13 = "BBBBBBB-BBBBBBN-BBBBBBB-BBBBBBN-BBBBBBB-BBBBBBN-BBBBBBB-BBBBBBN";
              thinkpad = "CCCCCCC-CCCCCC2-CCCCCCC-CCCCCC2-CCCCCCC-CCCCCC2-CCCCCCC-CCCCCC2";
              pi = "DDDDDDD-DDDDDDH-DDDDDDD-DDDDDDH-DDDDDDD-DDDDDDH-DDDDDDD-DDDDDDH";
              huananzhi = "EEEEEEE-EEEEEEE-EEEEEEE-EEEEEEE-EEEEEEE-EEEEEEE-EEEEEEE-EEEEEEE";
            }
            // (
              if builtins.pathExists ../../syncthing-devices.nix then import ../../syncthing-devices.nix else { }
            );
          in
          {
            fw12.id = ids.fw12;
            fw13.id = ids.fw13;
            thinkpad.id = ids.thinkpad;
            pi.id = ids.pi;
            huananzhi.id = ids.huananzhi;
          };

        folders = {
          "Pictures" = {
            path = "/home/user/Pictures";
            ignorePerms = false;
            devices = [
              "fw12"
              "fw13"
              "pi"
              "huananzhi"
            ];
          };
          "Documents" = {
            path = "/home/user/Documents";
            ignorePerms = false;
            devices = [
              "fw12"
              "fw13"
              "pi"
              "huananzhi"
            ];
          };
          "Videos" = {
            path = "/home/user/Videos";
            ignorePerms = false;
            devices = [
              "fw12"
              "fw13"
              "pi"
              "huananzhi"
            ];
          };
          "Music" = {
            path = "/home/user/Music";
            ignorePerms = false;
            devices = [
              "fw12"
              "fw13"
              "pi"
              "huananzhi"
            ];
          };
        };
      };
    };

    xserver = {
      enable = true;
      dpi = 166;
      displayManager.lightdm.enable = true;
      windowManager.awesome.enable = true;
      xkb.layout = "us,ru";
      xkb.variant = ",";
      xkb.options = "grp:caps_toggle";
    };
    displayManager.defaultSession = "none+awesome";
    gvfs.enable = true;
  };

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      log-driver = "journald";
    };
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
    allowedBridges = [ "br0" ];
  };

  environment.systemPackages = with pkgs; [
    # Window Management
    nautilus # implicitly required by vscodium to open file dialogs

    # part of virtualization
    kubectl
    cloud-utils
    kubernetes-helm
    k9s

    # Development
    # Scala
    bloop
  ];
}
