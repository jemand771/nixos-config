{ ... }:
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cdns-clef";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  jemand771.knot-replica = {
    enable = true;
    address = "192.168.53.12";
    address6 = "fdeb:3a2c:4783::12";
  };

  system.stateVersion = "26.05";
}
