let
  nixbox = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMS5uOqFENq1oDlZLOxWEp7cwnKm6eom4ZdSYOAHu0+h";
  nixbook = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINYEVnmOd0Qjy3UZJE9AhpgTUI1WJ9QudxK6K2Fi7cYy";
  cnb004 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIzafjoKVvEzC+J10uq6hy9T3ARprkRtuzogVs34b29j";
  cdns = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFsVvDh+FVa0Sp1vA7SRA14j+NshMs/sqmnJ6W15mXi2";
  cina = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMoeTuadW1+Y8ULAD6DiP5HOKjj6YbxCntuv6Yhc1I9F";
  cinb = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKinQVMx3tb+i4NlR3Vhoxqt8yLqWLFjIQeW0VgxH16T";
  cvpn = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKNOPaCl88YWEAfi4vCOi87VMh4Iri4U6GQve6DpJBBU";
in
{
  hosts = {
    inherit
      cdns
      cina
      cinb
      cnb004
      cvpn
      nixbook
      nixbox
      ;
  };
  secrets = {
    restic-password.hosts = [ nixbox ];
    intenta-jenkins-mcp-auth = {
      hosts = [ cnb004 ];
      owner = "willy";
    };
    d39s-jenkins-mcp-auth = {
      hosts = [
        nixbox
        nixbook
        cnb004
      ];
      owner = "willy";
    };
    github-mcp-pat = {
      hosts = [
        nixbox
        nixbook
        cnb004
      ];
      owner = "willy";
    };
    claude-code-oauth-token = {
      hosts = [
        nixbox
        nixbook
        cnb004
      ];
      owner = "willy";
    };
    incus-client-willy-key = {
      hosts = [
        nixbox
        nixbook
      ];
      owner = "willy";
    };
    caltrain-vpn-password.hosts = [ cnb004 ];
    intop01-smb-credentials.hosts = [ cnb004 ];
    kubeconfig-771-new-key = {
      hosts = [
        nixbox
        nixbook
        cnb004
      ];
      owner = "willy";
    };
    acme-tsig-ingress.hosts = [
      cdns
      cina
      cinb
    ];
    cvpn-wireguard-key = {
      hosts = [ cvpn ];
      owner = "systemd-network";
    };
    nixbox-wireguard-key = {
      hosts = [ nixbox ];
      owner = "systemd-network";
    };
  };
}
