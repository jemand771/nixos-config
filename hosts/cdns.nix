{ pkgs, lib, ... }:
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cdns";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  system.stateVersion = "26.05";
}
