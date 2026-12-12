{ lib }:
let
  applyEach =
    list: rules: lib.concatMap (rule: map (variant: variant // rule) list) (lib.flatten [ rules ]);
  apply = attrs: applyEach [ attrs ];
in
{
  enabled = apply { state = "enabled"; };
  disabled = apply { state = "disabled"; };
  logged = apply { state = "logged"; };
  allow = apply { action = "allow"; };
  drop = apply { action = "drop"; };
  reject = apply { action = "reject"; };
  from = source: { inherit source; };
  tcpudp = applyEach [
    { protocol = "tcp"; }
    { protocol = "udp"; }
  ];
  ping = applyEach [
    {
      protocol = "icmp4";
      icmp_type = "8";
    }
    {
      protocol = "icmp6";
      icmp_type = "128";
    }
  ];
  ssh = apply {
    protocol = "tcp";
    destination_port = "22";
  };
}
