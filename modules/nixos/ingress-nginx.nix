{
  config,
  lib,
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
        localhost.locations."/" = {
          return = "200 '<html><body>Hello world!</body></html>'";
          extraConfig = "default_type text/html;";
        };
      };
    };
  };
}
