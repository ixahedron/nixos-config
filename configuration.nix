{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./packages.nix
    ./framework.nix
    # ./xserver.nix
    ./wayland.nix
    ./networking.nix
    ./work/geosurge.nix
  ];

  nixpkgs.config.allowUnfree = true;

  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.kernelModules = [ "kvm-amd" "amd64_edac" ];

  # systemd-boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.graceful = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.luks.devices.nixos = {
    device = "/dev/disk/by-uuid/e4af8a8b-dec9-45f0-862d-7bc1ecce07f9";
  };

  services.automatic-timezoned.enable = true;

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [ "en_GB.UTF-8/UTF-8" ];
  console = {
    font = "LatArCyrHeb-16";
    useXkbConfig = true;
  };

  hardware.bluetooth.enable = true;

  # Sound
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.direnv.enable = true;

  services.blueman.enable = true;

  # Users
  users.users = {
    ix = {
      isNormalUser = true;
      extraGroups = [ "wheel" "video" "audio" "disk" "networkmanager" ];
    };
    guest = {
      isNormalUser = true;
      extraGroups = [ "video" ];
    };
  };

  nix = {
    channel.enable = true;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    settings = {
      auto-optimise-store = true;
      trusted-users = [ "ix" ];
    };
  };

  programs.command-not-found.enable = true;

  # system.autoUpgrade.enable = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  system.stateVersion = "24.05";

}
