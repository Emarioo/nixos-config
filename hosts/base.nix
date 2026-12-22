{ config, lib, pkgs, opts, ... }:
let
  home-manager = builtins.fetchTarball https://github.com/nix-community/home-manager/archive/release-25.11.tar.gz;
  astronautTheme = pkgs.runCommand "sddm-astronaut-theme" {} ''
    mkdir -p $out/share/sddm/themes
    cp -r ${../sddm/astronaut} $out/share/sddm/themes/astronaut
  '';
in
{
  imports = [
    /etc/nixos/hardware-configuration.nix
    (import "${home-manager}/nixos")
  ];

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    backupFileExtension = "backup";
    users."${opts.userName}" = {config, lib, pkgs, ...}: {
      imports = [ (import ./home.nix {inherit config lib pkgs opts;}) ];
    };
  };

  users.users."${opts.userName}" = {
    isNormalUser = true;
    extraGroups = [
      "wheel" # Enable ‘sudo’ for the user.
      "libvirtd"
      "kvm"
       ];
    packages = with pkgs; [ ];
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  security.polkit.enable = true;
  
  time.timeZone = "Europe/Stockholm";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  console = {
    #font = "Lat2-Terminus16";
    keyMap = "sv-latin1";
    #useXkbConfig = true; # use xkb.options in tty.
  };

  nixpkgs.config.allowUnfree = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  programs.hyprlock.enable = true;
  programs.steam.enable = true;
  programs.obs-studio.enable = true;

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  programs.ssh.startAgent = true;

  services.xserver.enable = true;
  services.xserver.xkb = {
     layout = "se";
     variant = "";
  };
  
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    package = pkgs.kdePackages.sddm;
    extraPackages = with pkgs; [
      kdePackages.qtbase
      kdePackages.qtmultimedia
      kdePackages.qtsvg
      kdePackages.qtvirtualkeyboard
    ];
    theme = "astronaut";
    # theme = "catppuccin-mocha";
  };
  # environment.sessionVariables.QT_QML_IMPORT_PATH = "${pkgs.kdePackages.qtmultimedia}/lib/qt-6/qml";
  # TODO: Remove autologin
  # services.displayManager.autoLogin.enable = true;
  #services.displayManager.autoLogin.user = userName;

  # Enable sound.
  #services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.libinput = {
    enable = true;
    touchpad.tapping = false;
    touchpad.disableWhileTyping = false;
    mouse.disableWhileTyping = false;
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      font-awesome # optional, if you also want Font Awesome glyphs
    ];
  };


  environment.systemPackages = with pkgs; [
    # essentials
    vim
    pkg-config
    wget
    unzip
    mpv
    ntfs3g
    parted
    meld
    nix-index

    mesa
    libGL
    xorg.libX11

    astronautTheme
    ( catppuccin-sddm.override {
      flavor = "mocha";
      font  = "Noto Sans";
      fontSize = "9";
      background = "${opts.repoPath}/wallpapers/frieren-chilling-wallhaven.png";
      loginBackground = true;
    })

    # programming tools
    gcc13
    gdb
    python311   
    cmake
    gnumake
    qemu
 
    # desktop, hyprland utilities
    wofi   # app launcher
    mako   # notifications
    wl-clipboard
    polkit
    networkmanagerapplet
    swww
    mpvpaper
    swaylock
    graphite-cursors
    (flameshot.override { enableWlrSupport = true; })

    # laptop stuff
    brightnessctl
    playerctl
  ];

  xdg.portal.enable = true;
  xdg.portal.extraPortals = with pkgs; [
    # xdg-desktop-portal-wlr
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
  ];

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  services.mullvad-vpn.enable = true;

  systemd.user.services.lock-before-sleep = {
    description = "Lock screen before suspend";
    wantedBy = [ "sleep.target" ];
    before = [ "sleep.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.hyprlock}/bin/hyprlock";
    };
  };

  system.stateVersion = "25.11";
}

