{
  config,
  ...
}:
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
  systemd.network.config.networkConfig.IPv4Forwarding = true;

  systemd.network.networks."50-wg0" = {
    matchConfig.Name = "wg0";
    address = [
      # TODO v6?
      "10.251.6.1/32"
    ];
    linkConfig.MTUBytes = "1282";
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
        PublicKey = "BGGbZst+7/o1Px5dNy2gg9vunavpiyhN11j32r/99zY=";
        AllowedIPs = [ "10.251.6.2/32" ];
      }
    ];

  };

  system.stateVersion = "26.05";
}
