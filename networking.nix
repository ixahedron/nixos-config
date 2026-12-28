{ ... }:
{
  networking.networkmanager.enable = true;
  networking.hostName = "hedron";
  networking.firewall.enable = false;
  networking.nameservers = [ "8.8.8.8" ];
  services.openssh.enable = true;
  services.openssh.ports = [ 22 ];
  services.netbird.enable = true;
}
