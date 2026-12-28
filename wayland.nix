{ pkgs, lib, config, ... }:

let
  kbLayout = "lv,de,ru";
  kbOptions = "grp:caps_toggle";

  # A fuzzel config used ONLY by the screencast picker. The user's launcher
  # config (~/.config/fuzzel) rebinds Enter to execute-input (return the typed
  # text) and disables execute, which is perfect for a command launcher but
  # means Enter never accepts the highlighted row. For a picker we need the
  # opposite, so we load these bindings via --config instead (fuzzel's --config
  # replaces the default file, so the launcher config is left untouched).
  fuzzelChooserCfg = pkgs.writeText "fuzzel-chooser.ini" ''
    [main]
    font=DejaVu Sans Mono:size=12
    lines=12
    width=60
    horizontal-pad=12
    vertical-pad=8

    [colors]
    background=0a0406ff
    text=8f8f89ff
    match=cd8b00ff
    selection=cd8b00ff
    selection-text=000000ff
    selection-match=000000ff
    border=cd8b00ff

    [border]
    width=1
    radius=0

    [key-bindings]
    execute=Return KP_Enter
    execute-input=none
  '';

  # Screencast source picker for xdg-desktop-portal-wlr. Lists every screen and
  # every open window; whole screen is pre-selected so Enter shares the screen,
  # while typing/arrowing picks a single window. writeShellApplication bakes the
  # tools onto PATH (the portal runs the chooser with a stripped PATH) and runs
  # shellcheck on the script at build time. See wlr-screen-chooser.sh.
  screenShareChooser = pkgs.writeShellApplication {
    name = "wlr-screen-chooser";
    runtimeInputs = with pkgs; [ sway jq fuzzel lswt ];
    text = ''
      export FUZZEL_CHOOSER_CONFIG="${fuzzelChooserCfg}"
    '' + builtins.readFile ./wlr-screen-chooser.sh;
  };

  # Persistent notification log: mako on-notify -> notify-log, read back with notifs.
  notifyLog = pkgs.writeShellApplication {
    name = "notify-log";
    runtimeInputs = with pkgs; [ mako jq util-linux coreutils ];
    text = builtins.readFile ./notify-log.sh;
  };
  notifs = pkgs.writeShellApplication {
    name = "notifs";
    runtimeInputs = with pkgs; [ jq less coreutils ];
    text = builtins.readFile ./notifs.sh;
  };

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
    lswt          # list Wayland toplevels (used by the screencast window picker)
    wayland-utils # wayland-info, for debugging portal/protocol issues
    swappy
    swaylock-effects
    swayidle
    swaybg
    mako
    notifyLog
    notifs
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

    #cantarell-fonts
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
    wlr = {
      enable = true;
      # Screen-share source picker. Without this, xdg-desktop-portal-wlr falls
      # back to launching a menu program (wofi/rofi/fuzzel/…) to choose an
      # output, but under the portal's own systemd service none are on PATH, so
      # the chooser fails and the portal returns "no output found" -- screen
      # sharing silently breaks. Point it at our own chooser instead (absolute
      # store path, so PATH doesn't matter): a fuzzel menu of every screen and
      # window, whole screen pre-selected. See screenShareChooser / the .sh.
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${screenShareChooser}/bin/wlr-screen-chooser";
      };
    };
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
