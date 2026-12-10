{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.jemand771.ingress.enable {
    jemand771.ingress.ports = [
      80
      443
    ];
    services.nginx = {
      enable = true;
      recommendedTlsSettings = true;
      recommendedProxySettings = true;
      recommendedOptimisation = true;
      recommendedGzipSettings = true;
      recommendedBrotliSettings = true;
      enableReload = true;
      appendHttpConfig = ''
        limit_req_zone $binary_remote_addr zone=perip:10m rate=20r/s;
        limit_req zone=perip burst=100 nodelay;
        limit_req_status 429;
        limit_conn_zone $binary_remote_addr zone=perconn:10m;
        limit_conn perconn 100;
        limit_conn_status 429;
      '';
      virtualHosts = {
        "_" = {
          default = true;
          locations."/".return = 444;
        };
        "ingresstest.771.blue" = {
          enableACME = true;
          # use security.acme.defaults
          acmeRoot = null;
          forceSSL = true;
          locations."/" = {
            return = "200 '<html><body>Hello world!</body></html>'";
            extraConfig = "default_type text/html;";
          };
        };
      };
    };
    services.fail2ban.jails.nginx-limit-req.enabled = true;
    security.acme = {
      acceptTerms = true;
      defaults = {
        email = "willy@jemand771.net";
        dnsProvider = "dnsupdate";
        environmentFile = pkgs.writeText "acme-dnsupdate.env" ''
          DNSUPDATE_NAMESERVER=cdns.incus
          DNSUPDATE_TSIG_KEY=acme-ingress
          DNSUPDATE_TSIG_ALGORITHM=hmac-sha256
        '';
        credentialFiles.DNSUPDATE_TSIG_SECRET_FILE = config.age.secrets.acme-tsig-ingress.path;
      };
    };
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/acme";
        user = "acme";
        group = "acme";
      }
    ];
  };
}
