{ pkgs, ... }:

let
  kbLayout = "lv,de,ru";
  kbOptions = "grp:caps_toggle";

  utils = with pkgs; [
    firefox
    chromium
    discord

    pavucontrol

    mplayer
    ffmpeg
    vlc

    rxvt-unicode
    rxvt-unicode-plugins.perls

    haskellPackages.xmobar
    dmenu

    feh
    inkscape
    gimp

    xclip
    xorg.xev
    xorg.xhost

    xorg.libXinerama
    xorg.libXcursor
    xorg.libXrandr
    xorg.libXi
    xorg.libX11

    wireshark-cli

    sddm-astronaut
  ];

  fonts = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji

    cantarell-fonts
    corefonts
    dejavu_fonts
    dina-font
    dosemu_fonts
    freefont_ttf
    gyre-fonts
    open-sans
    proggyfonts
    terminus_font
    ubuntu-classic
    ucs-fonts
    comic-neue
  ];

in
{
  services = {
    xserver = {
      enable = true;
      displayManager.sessionCommands =
        "${pkgs.xorg.xsetroot}/bin/xsetroot -solid black";

      xkb = {
        layout = kbLayout;
        options = kbOptions;
      };

      windowManager.xmonad = {
        enable = true;
        enableContribAndExtras = true;
      };
    };

    libinput.enable = true;

    logind.settings.Login = {
      HandlePowerKey = "hibernate";
      HandleLidSwitch = "hibernate";
    };

    upower = {
      enable = true;
      percentageLow = 20;
      percentageCritical = 15;
      percentageAction = 10;
      criticalPowerAction = "Hibernate";
    };

    displayManager.sddm = {
      enable = true;
      autoNumlock = true;
      theme = "sddm-astronaut-theme";
      extraPackages = [ pkgs.sddm-astronaut ];
    };
  };

  fonts = {
    fontDir.enable = true;
    enableDefaultPackages = true;

    packages = fonts;

    fontconfig = {
      defaultFonts = {
        serif = [ "DejaVu Serif" ];
        sansSerif = [ "DejaVu Sans" "Open Sans" "Liberation Sans" ];
        monospace = [ "DejaVu Sans Mono" ];
      };
    };
  };

  environment.systemPackages = utils;
}
