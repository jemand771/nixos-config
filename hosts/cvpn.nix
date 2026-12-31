{
  config,
  ...
}:
let
  mtu = (1342 - 60) / 16 * 16;
in
{
  imports = [ ../modules/nixos/_incus-guest.nix ];
  networking.hostName = "cvpn";
  deployment.tags = [ "cloudlab" ];
  jemand771.user.sshKeyset = "cloudlab";

  networking.nftables.enable = true;
  networking.firewall = {
    allowedUDPPorts = [ 51820 ];
    filterForward = true;
    extraForwardRules = ''
      iifname "wg0" oifname "enp5s0" accept
    '';
  };
  networking.nftables.tables.mss-clamp = {
    family = "inet";
    content = ''
      chain forward {
        type filter hook forward priority mangle;
        tcp flags syn tcp option maxseg size set ${toString (mtu - 40)}
      }
    '';
  };
  systemd.network.config.networkConfig.IPv4Forwarding = true;

  systemd.network.networks."50-wg0" = {
    matchConfig.Name = "wg0";
    linkConfig.MTUBytes = toString mtu;
  };
  systemd.network.netdevs."50-wg0" = {
    netdevConfig = {
      Kind = "wireguard";
      Name = "wg0";
    };
    wireguardConfig = {
      ListenPort = 51820;
      PrivateKeyFile = config.age.secrets.cvpn-wireguard-key.path;
      RouteTable = "main";
    };
    wireguardPeers = [
      {
        PublicKey = "9bc0XU1fMAHEfJjLZ78HO/eoeLui5axqByVpXIycDlU=";
        AllowedIPs = [
          "192.168.0.0/24"
          "10.7.0.0/16"
        ];
      }
      {
        PublicKey = "hDKvcZW1Sz9f3Jq+WC3fnKbDpEC1MJHSSDDk6NYB8CY=";
        AllowedIPs = [ "10.251.6.2/32" ];
      }
    ];
  };

  system.stateVersion = "26.05";
}
