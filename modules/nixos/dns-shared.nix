{
  config,
  lib,
  ...
}:
{
  options.jemand771.dns-shared.zonefiles = lib.mkOption {
    type = with lib.types; attrsOf str;
  };
  options.jemand771.dns-shared.zones = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          soa = {
            ns = lib.mkOption {
              type = lib.types.str;
              default = "treble.jemand771.net.";
            };
            noc = lib.mkOption {
              type = lib.types.str;
              default = "noc.jemand771.net.";
            };
            serial = lib.mkOption {
              type = lib.types.int;
              default = 0;
            };
            refresh = lib.mkOption {
              type = lib.types.int;
              default = 86400;
            };
            retry = lib.mkOption {
              type = lib.types.int;
              default = 7200;
            };
            expiry = lib.mkOption {
              type = lib.types.int;
              default = 3600000;
            };
            negttl = lib.mkOption {
              type = lib.types.int;
              default = 172800;
            };
          };
          ns = lib.mkOption {
            type = with lib.types; listOf str;
            default = [
              "treble.jemand771.net."
              "clef.jemand771.net."
            ];
          };
          a = lib.mkOption {
            type = with lib.types; attrsOf str;
          };
        };
      }
    );
  };
  # TODO dnssec
  # TODO auto acme zones?
  # TODO dedup between primary/secondary config
  config.jemand771.dns-shared.zones = {
    "771.blue" = {
      a = {
        ingresstest = "46.225.196.58";
      };
    };
    "771.red" = { };
    "embed.works" = {
      a = {
        "@" = "88.198.57.211";
        "*" = "88.198.57.211";
        "*.com" = "88.198.57.211";
        "*.reddit" = "88.198.57.211";
        "*.reddit.com" = "88.198.57.211";
        "*.tiktok" = "88.198.57.211";
        "*.tiktok.com" = "88.198.57.211";
        "*.youtube" = "88.198.57.211";
        "*.youtube.com" = "88.198.57.211";
      };
    };
    "malware.zip" = {
      a = {
        "@" = "88.198.57.211";
      };
    };
  };
  config.jemand771.dns-shared.zonefiles = builtins.mapAttrs (
    name: value:
    let
      soaLine =
        with value.soa;
        builtins.concatStringsSep " " (
          [
            "@"
            "SOA"
            ns
            noc
          ]
          ++ builtins.map builtins.toString [
            serial
            refresh
            retry
            expiry
            negttl
          ]
        );
      nsLines = builtins.map (ns: "@ NS ${ns}") value.ns;
      aLines = lib.mapAttrsToList (name: value: "${name} A ${value}") value.a;
    in
    lib.concatLines ([ soaLine ] ++ nsLines ++ aLines)
  ) config.jemand771.dns-shared.zones;
}
