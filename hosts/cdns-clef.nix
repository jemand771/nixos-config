{ ... }:
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cdns-clef";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  jemand771.knot-replica = {
    enable = true;
    internalAddress = "10.6.53.12";
    dnsAddress = "192.168.53.12";
    dnsAddress6 = "fdeb:3a2c:4783::12";
  };

  system.stateVersion = "26.05";
}
