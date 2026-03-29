{ ... }:
{
  networking.networkmanager.enable = true;
  networking.hostName = "hedron";
  networking.firewall.enable = false;
  services.openssh.enable = true;
  services.openssh.ports = [ 22 ];
}
