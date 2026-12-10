{
  lib,
  config,
  ...
}:
{
  options.jemand771.openssh.enable = lib.mkEnableOption "opinionated openssh";
  config = lib.mkIf config.jemand771.openssh.enable {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        # fail2ban wants to set VERBOSE but I don't + INFO works just fine
        LogLevel = "INFO";
      };
    };
    networking.firewall.allowedTCPPorts = [ 22 ];
    services.fail2ban.enable = true;
  };
}
