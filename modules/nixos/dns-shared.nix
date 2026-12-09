{
  lib,
  ...
}:
{
  options.jemand771.dns-shared.zones = lib.mkOption {
    type = with lib.types; attrsOf str;
  };
  # TODO better interface
  # TODO dnssec
  # TODO auto acme zones?
  # TODO dedup between primary/secondary config
  config.jemand771.dns-shared.zones = {
    "771.blue" = ''
      @ SOA treble.jemand771.net. noc.jemand771.net. 0 86400 7200 3600000 172800
      @ A 127.0.0.1
      @ NS treble.jemand771.net.
      @ NS clef.jemand771.net.
      ingresstest A 46.225.196.58
    '';
  };
}
