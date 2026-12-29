{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../hardware/framework.nix
  ];

  networking.hostName = "hedron";

  boot.kernelModules = [ "kvm-amd" "amd64_edac" ];
  boot.initrd.luks.devices.nixos = {
    device = "/dev/disk/by-uuid/e4af8a8b-dec9-45f0-862d-7bc1ecce07f9";
  };
}
