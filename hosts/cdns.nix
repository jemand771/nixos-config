{
  pkgs,
  lib,
  config,
  ...
}:
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cdns";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  services.knot = {
    enable = true;
    settings = {
      server = {
        listen = [
          "0.0.0.0@53"
          "::@53"
        ];
        automatic-acl = true;
      };
      remote = {
        cdns-treble.address = "10.6.53.11";
        cdns-clef.address = "10.6.53.12";
      };
      template.default = {
        storage = pkgs.buildEnv {
          name = "knot-zones";
          paths = lib.mapAttrsToList (
            domain: pkgs.writeTextDir "${domain}.zone"
          ) config.jemand771.dns-shared.zones;
        };
        notify = builtins.attrNames config.services.knot.settings.remote;
        zonefile-load = "difference-no-serial";
        journal-content = "all";
        zonefile-sync = -1;
      };
      zone = lib.mapAttrsToList (domain: value: {
        inherit domain;
        file = "${domain}.zone";
      }) config.jemand771.dns-shared.zones;
    };
  };
  preservation.preserveAt."/persist".directories = [ "/var/lib/knot" ];

  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];

  system.stateVersion = "26.05";
}
