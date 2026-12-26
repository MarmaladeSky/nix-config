{ pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfree = true;

  programs.nix-ld.enable = true;

  programs.fish.enable = true;
  programs.fish.interactiveShellInit = ''
    set -gx PINENTRY_USER_DATA tty
    gpg-connect-agent updatestartuptty /bye > /dev/null 2>&1
  '';

  programs.neovim = {
    enable = true;
    withRuby = false;
    withPython3 = true;
    defaultEditor = true;
  };

  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      nerd-fonts.symbols-only
    ];
  };

  programs.gnupg = {
    agent = {
      enable = true;
      enableSSHSupport = true;
      pinentryPackage = lib.mkDefault pkgs.pinentry-tty;
    };
  };

  services.openssh.enable = true;

  services.usbmuxd.enable = true;

  environment.systemPackages = with pkgs; [
    # Shell
    tmux
    jq
    yq-go
    pv

    # File management
    mc
    zip
    unzip
    libimobiledevice
    ifuse

    # System
    htop
    btop
    pciutils
    usbutils
    efibootmgr
    mokutil
    exfat

    # Encryption
    gnupg
    pinentry-tty

    # Networking
    frp
    wget
    sshfs
    weechat
    nettools

    # Development
    git
    gitleaks
    git-filter-repo
    gitui
    nixfmt
    awscli2
    sqlite
    # Javascript
    nodejs
    # Haskell
    stack
    # Python
    (removeAttrs python3 [ "doc" ]) # python3 3.14.11 docs fail to build with sphinx 9.2.0
    uv
    # Java
    jdk17
    jdk25
    # Scala
    scala
    sbt
    mill
    # Zig
    zig
  ];
}
