{ lib, config, ... }:
let
  cfg = config.jemand771.knot-replica;
in
{
  options.jemand771.knot-replica = {
    enable = lib.mkEnableOption "knot replica pulling from authorative knot";
    address = lib.mkOption {
      type = lib.types.str;
      description = "own ipv4 on dnsbr, has to match incus device";
      example = "192.168.53.11";
    };
    address6 = lib.mkOption {
      type = lib.types.str;
      description = "own ipv6 on dnsbr, has to match incus device";
      example = "fdeb:3a2c:4783::11";
    };
    internalInterface = lib.mkOption {
      type = lib.types.str;
      description = "guest network nic";
      default = "enp5s0";
    };
    dnsInterface = lib.mkOption {
      type = lib.types.str;
      description = "dnsbr nic";
      default = "enp6s0";
    };
  };

  config = lib.mkIf cfg.enable {
    networking = {
      useNetworkd = true;
      useDHCP = false;
    };

    systemd.network.networks = {
      "10-internal" = {
        matchConfig.Name = cfg.internalInterface;
        networkConfig.DHCP = "yes";
        # networkd by default ignores the (correct) mtu ovn hands out
        dhcpV4Config.UseMTU = true;
        linkConfig.RequiredForOnline = "routable";
      };
      "10-dns" = {
        matchConfig.Name = cfg.dnsInterface;
        address = [
          "${cfg.address}/24"
          "${cfg.address6}/64"
        ];
        routes = [
          {
            Gateway = "192.168.53.1";
            Table = 53;
          }
          {
            Gateway = "fdeb:3a2c:4783::1";
            Table = 53;
          }
        ];
        routingPolicyRules = [
          {
            From = cfg.address;
            Table = 53;
            Priority = 100;
          }
          {
            From = cfg.address6;
            Table = 53;
            Priority = 100;
          }
        ];
        linkConfig.RequiredForOnline = "routable";
      };
    };
  };
}
