{ pkgs, ... }:
{
  # Model-specific tuning comes from the nixos-hardware module each host imports.
  environment.systemPackages = with pkgs; [
    brightnessctl
  ];
}
