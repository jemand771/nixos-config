{ pkgs }:
pkgs.writeShellApplication {
  name = "fritzbox-wireguard-config";
  runtimeInputs = [ pkgs.wireguard-tools ];
  text = ''
    key="$(wg genkey)"
    cat <<EOF
    [Interface]
    PrivateKey = $key
    Address = 192.168.0.1/24

    [Peer]
    PublicKey = Q0nyJDSCKVtrYKK/HA/QHqSAwaJLuJGItjgKH//DdDY=
    AllowedIPs = 10.6.0.0/16, 10.251.6.0/24
    Endpoint = 46.225.196.59:51820
    PersistentKeepalive = 15
    EOF
    echo "public key: $(wg pubkey <<<"$key")" >&2
  '';
}
