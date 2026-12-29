{ config, lib, pkgs, ... }:
{
  # AMD has better battery life with PPD over TLP:
  # https://community.frame.work/t/responded-amd-7040-sleep-states/38101/13
  services.power-profiles-daemon.enable = lib.mkDefault true;

  services.fwupd.enable = true;

  # Fingerprint reader (power button).
  services.fprintd.enable = true;

  environment.systemPackages = with pkgs; [
    brightnessctl
  ];
}
