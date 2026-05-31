{ pkgs, lib, config, ... }:

let
  kbLayout = "lv,de,ru";
  kbOptions = "grp:caps_toggle";

  utils = with pkgs; [
    firefox
    chromium
    discord
    signal-desktop

    pavucontrol

    mpv
    mplayer
    ffmpeg
    vlc

    foot
    fuzzel
    waybar
    cliphist

    wl-clipboard
    wev
    grim
    slurp
    swappy
    swaylock-effects
    swayidle
    swaybg
    mako
    playerctl

    imv
    inkscape
    gimp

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

    (google-fonts.override { fonts = [
      "Monoton"             # neon-tube parallel lines
      "Major Mono Display"  # tall geometric all-caps mono
      "Orbitron"            # classic sci-fi geometric
      "Audiowide"           # rounded retro-futurist
      "VT323"               # CRT terminal
      "Bungee"              # bold neon-sign blocky
    ]; })
  ];

in
{
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  security.pam.services.swaylock = { };
  security.pam.services.swaylock.rules.auth.fprintd.order =
    config.security.pam.services.swaylock.rules.auth.unix.order + 100;

  # Screen sharing & file pickers under Wayland.
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  security.polkit.enable = true;

  # XKB lives here so console + Sway pick it up. Sway also re-declares
  # the layout in its own input block (libxkbcommon reads it directly).
  services.xserver.xkb = {
    layout = kbLayout;
    options = kbOptions;
  };
  console.useXkbConfig = true;

  services = {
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
      wayland.enable = true;
      autoNumlock = true;
      theme = "sddm-astronaut-theme";
      extraPackages = [ pkgs.sddm-astronaut ];
    };
  };

  fonts = {
    fontDir.enable = true;
    enableDefaultPackages = true;

    packages = fonts;

    fontconfig.defaultFonts = {
      serif = [ "DejaVu Serif" ];
      sansSerif = [ "DejaVu Sans" "Open Sans" "Liberation Sans" ];
      monospace = [ "DejaVu Sans Mono" ];
    };
  };

  # Encourage Electron/Chromium and Firefox to use Wayland natively.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  environment.systemPackages = utils;
}
