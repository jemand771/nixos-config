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
      acl.acme = {
        key = [
          "acme-ingress"
          "acme-k8s"
        ];
        action = "update";
        update-type = "TXT";
        update-owner = "name";
        update-owner-match = "pattern";
        update-owner-name = [
          "_acme-challenge"
          "_acme-challenge.*"
          "_acme-challenge.*.*"
        ];
      };
      remote = {
        cdns-treble.address = "10.6.53.11";
        cdns-clef.address = "10.6.53.12";
      };
      template.default = {
        storage = pkgs.buildEnv {
          name = "knot-zones";
          paths = lib.mapAttrsToList (
            domain: text:
            pkgs.writeTextFile {
              name = "${domain}.zone";
              destination = "/${domain}.zone";
              inherit text;
              checkPhase = ''
                ${lib.getExe' config.services.knot.package "kzonecheck"} -o ${domain} "$target"
              '';
            }
          ) config.jemand771.dns-shared.zonefiles;
        };
        notify = builtins.attrNames config.services.knot.settings.remote;
        acl = [ "acme" ];
        zonefile-load = "difference-no-serial";
        journal-content = "all";
        zonefile-sync = -1;
      };
      zone = lib.mapAttrsToList (domain: value: {
        inherit domain;
        file = "${domain}.zone";
      }) config.jemand771.dns-shared.zones;
    };
    keyFiles = [ "/run/knot/tsig.conf" ];
  };
  systemd.services.knot.serviceConfig.ExecStartPre =
    "+"
    + pkgs.writeShellScript "knot-tsig-keys" ''
      umask 077
      cat > /run/knot/tsig.conf <<EOF
      key:
        - id: acme-ingress
          algorithm: hmac-sha256
          secret: "$(< ${config.age.secrets.acme-tsig-ingress.path})"
        - id: acme-k8s
          algorithm: hmac-sha256
          secret: "$(< ${config.age.secrets.acme-tsig-k8s.path})"
      EOF
      chown knot:knot /run/knot/tsig.conf
    '';
  preservation.preserveAt."/persist".directories = [ "/var/lib/knot" ];

  services.resolved.settings.Resolve.DNSStubListener = false;
  environment.etc."resolv.conf".source = lib.mkForce "/run/systemd/resolve/resolv.conf";

  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];

  system.stateVersion = "26.05";
}
