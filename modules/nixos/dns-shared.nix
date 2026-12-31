{
  config,
  lib,
  ...
}:
let
  recordsOption = lib.mkOption {
    type = with lib.types; attrsOf (coercedTo str lib.singleton (listOf str));
  };
  txtRdata =
    text:
    let
      chunks =
        s:
        if lib.stringLength s <= 255 then
          [ s ]
        else
          [ (lib.substring 0 255 s) ] ++ chunks (lib.substring 255 (lib.stringLength s) s);
    in
    lib.concatMapStringsSep " " (chunk: "\"${lib.escape [ "\\" "\"" ] chunk}\"") (chunks text);
in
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
          a = recordsOption;
          mx = recordsOption;
          txt = recordsOption;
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
    "no-bitch.es" = {
      a = {
        "@" = "88.198.57.211";
        api = "88.198.57.211";
      };
      mx = {
        "@" = "10 jemand771.net.";
      };
      txt = {
        "@" = "v=spf1 mx a:jemand771.net ~all";
        _dmarc = "v=DMARC1; p=reject; adkim=s; aspf=s";
        "dkim._domainkey" =
          "v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyRDD4Kqlfsv7Yum0qJW0Sy+mGi2hXk2V2p0fyiIj9qcqRk5JRcFcauu6B+mAeFda4LIoGcYnzlC0LUHCoqvKEuhzOSOovi/LLw+13go71pIPBRKNZLp71kHwL9xc9ANESknuiYzLYxnvw6NYtVWEdexYKHmZI99ksH0ztM6j/hPzTx5HIroYVj2ROO2NZbZ0UQzv032mrYteG2FnpMQrz5RDjrCOJFLqWnT3V4/Bt7w/YrGQ32ZZwbwo2K+I1DbO9sp1ENP4U0Q4Ij61aVZTl4vI4WaccS3Xirz+yVtXj+Ahq7NibSRJ4WcrqvcY5CIobq84YyLrjN5+PXRFPSm8XQIDAQAB";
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
      recordLines =
        type: render: records:
        lib.concatLists (lib.mapAttrsToList (name: map (rdata: "${name} ${type} ${render rdata}")) records);
    in
    lib.concatLines (
      [ soaLine ]
      ++ nsLines
      ++ recordLines "A" lib.id value.a
      ++ recordLines "MX" lib.id value.mx
      ++ recordLines "TXT" txtRdata value.txt
    )
  ) config.jemand771.dns-shared.zones;
}
