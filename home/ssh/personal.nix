{ config, lib, ... }:
{
  options.jemand771.ssh.hostsets.personal.enable = lib.mkEnableOption "ssh.hostsets.personal";
  config.programs.ssh.settings = lib.mkIf config.jemand771.ssh.hostsets.personal.enable (
    builtins.listToAttrs (
      map
        (
          { name, ip }:
          {
            inherit name;
            value = {
              hostname = ip;
              user = "willy";
              identityFile = "~/.ssh/id_personal";
            };
          }
        )
        [
          {
            name = "nixbox";
            ip = "10.7.7.1";
          }
          {
            name = "nixbook";
            ip = "10.251.6.2";
          }
        ]
    )
  );
}
