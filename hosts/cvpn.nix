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
        PublicKey = "9bc0XU1fMAHEfJjLZ78HO/eoeLui5axqByVpXIycDlU=";
        AllowedIPs = [
          "192.168.0.0/24"
          "10.7.0.0/16"
        ];
      }
    ];
  };

  system.stateVersion = "26.05";
}
