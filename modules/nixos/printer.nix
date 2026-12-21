{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.jemand771.printer.enable = lib.mkEnableOption "printer configuration";
  config = lib.mkIf config.jemand771.printer.enable {
    services.printing = {
      enable = true;
      drivers = [ pkgs.brother-hl3142cw-ppd ];
    };
    hardware.printers = {
      ensurePrinters = [
        {
          name = "Brother-HL-3142CW";
          location = "Home";
          deviceUri = "ipp://192.168.0.8/ipp/print";
          model = "brother-hl3142cw.ppd";
          ppdOptions = {
            PageSize = "A4";
          };
        }
      ];
      ensureDefaultPrinter = "Brother-HL-3142CW";
    };
  };
}
