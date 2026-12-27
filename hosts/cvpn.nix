{
  pkgs,
  lib,
  config,
  ...
}:
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cvpn";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  system.stateVersion = "26.05";
}
