{ runCommand }:
# nix shell nixpkgs#cups-filters -c driverless ipp://192.168.0.8/ipp/print > pkgs/brother-hl3142cw-ppd/brother-hl3142cw.ppd
runCommand "brother-hl3142cw-ppd" { } ''
  install -Dm644 ${./brother-hl3142cw.ppd} $out/share/cups/model/brother-hl3142cw.ppd
''
