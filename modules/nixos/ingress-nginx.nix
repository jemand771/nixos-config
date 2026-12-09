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
    security.acme = {
      acceptTerms = true;
      defaults = {
        email = "willy@jemand771.net";
        # TODO remove
        server = "https://acme-staging-v02.api.letsencrypt.org/directory";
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
