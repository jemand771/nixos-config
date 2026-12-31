# I know it's not very creative, and I've complained about people using "fancy" hostnames instead of just counting upwards before,
# but I was obsessed with this game when I sketched this. for lack of better names, might aswell embrace this
{
  lib,
  config,
  ...
}:
let
  # ugly to have this as a separate list,
  # would be even uglier if every node had to eval all others
  controllerIPs = [
    "10.5.1.11"
    "10.5.1.12"
  ];
  cloudIPs = [
    "10.5.0.2"
  ];
in
{
  options.jemand771.unbeatable = {
    enable = lib.mkEnableOption "base configs for my hetzner cluster";
    isCloud = lib.mkOption {
      type = lib.types.bool;
      description = "is this a hcloud node? (as opposed to a dedi (default))";
      default = false;
    };
    ip = lib.mkOption {
      type = lib.types.str;
      description = "internal IP address. cloud: 10.5.0.0/24, dedi: 10.5.1.0/24. 10.5.1.1 is reserved as hetzner's magic gateway";
    };
  };

  config = lib.mkIf config.jemand771.unbeatable.enable {
    deployment = {
      buildOnTarget = !config.jemand771.unbeatable.isCloud;
      tags = [ "cloudlab" ];
    };
    # TODO is this correct?
    # boot.kernelParams = [ "console=tty0" "console=ttyS0,115200" ];
    networking = lib.mkMerge [
      {
        useNetworkd = true;
        firewall.allowedTCPPorts = [ 8443 ];
        # OVN ACLs always allow RA, which is a problem in our cheapskate single-/64 network for everything
        nftables.tables.ra-guard = {
          family = "netdev";
          content = ''
            chain guests {
              type filter hook ingress devices = { "tap*", "veth*" } priority -500; policy accept;
              icmpv6 type nd-router-advert counter drop
            }
          '';
        };
        # TODO remove with next lkl update
        nftables.preCheckRuleset = ''
          sed -i 's/devices = { "tap\*", "veth\*" }/device "lo"/' ruleset.conf
        '';
      }
      (
        if config.jemand771.unbeatable.isCloud then
          {
            # to internal vswitch
            interfaces.enp7s0.mtu = 1400;
            firewall.trustedInterfaces = [ "enp7s0" ];
            # IP is assigned via hetzner UI, cloud node gets dhcp
          }
        else
          {
            # cluster traffic goes here
            vlans.cloudlab-int = {
              id = 4001;
              interface = "enp0s31f6";
            };
            interfaces.cloudlab-int = {
              mtu = 1400;
            };
            bridges.br-underlay.interfaces = [ "cloudlab-int" ];
            # for attaching vms to the incus host net
            interfaces.br-underlay = {
              mtu = 1400;
              ipv4.routes = [
                {
                  # hetzner magic
                  address = "10.5.0.0";
                  prefixLength = 16;
                  via = "10.5.1.1";
                }
              ];
            };
            interfaces.br-underlay.ipv4.addresses = [
              {
                address = config.jemand771.unbeatable.ip;
                prefixLength = 24;
              }
            ];
            firewall.trustedInterfaces = [ "br-underlay" ];
            # ingress traffic ("public subnets") comes in here
            vlans.cloudlab-ext = {
              id = 4002;
              interface = "enp0s31f6";
            };
            interfaces.cloudlab-ext = {
              mtu = 1400;
            };
          }
      )
    ];
    systemd.services.incus.after = [
      "ovn-ovs-setup.service"
      "ovn-nb-ovsdb.service"
      "ovn-sb-ovsdb.service"
      "ovn-northd.service"
      "ovn-controller.service"
      "linstor-satellite-online.service"
      "drbd-reactor.service"
      "drbd-graceful-shutdown.service"
    ];
    virtualisation.incus.preseed.config = {
      # api listener for clients (not cluster traffic)
      "core.https_address" = ":8443";
      # also see incus-unevacuate.service
      "core.shutdown_action" = "evacuate";
      "network.ovn.northbound_connection" = lib.concatMapStringsSep "," (
        host: "tcp:${host}:6641"
      ) config.jemand771.ovn.peers;
      "storage.linstor.controller_connection" = lib.concatMapStringsSep "," (
        ip: "http://${ip}:3370"
      ) controllerIPs;
    };
    virtualisation.incus.preseed.storage_pools = [
      {
        name = "default";
        driver = "linstor";
        config = {
          # not like we have any more lol
          "linstor.resource_group.place_count" = "2";
          "linstor.resource_group.storage_pool" = "incus_zfs";
        };
      }
    ];
    # preseed technically can't create cluster networks this way, but it _can_ maintain them.
    # creation happens elsewhere, see oneshot in incus.nix. (mapping per-node hardware to cluster-wide abstractions)
    virtualisation.incus.preseed.networks = [
      {
        name = "cloudlab-ext";
        type = "physical";
        config = {
          "parent" = "br-uplink";
          "ipv4.gateway" = "46.225.196.57/29";
          "ipv4.ovn.ranges" = "46.225.196.60-46.225.196.62";
          "ipv6.gateway" = "2a01:4f8:fff0:18a::1/64";
          "ipv6.routes" = "2a01:4f8:fff0:18a::/64";
          "ipv6.ovn.ranges" = "2a01:4f8:fff0:18a::10-2a01:4f8:fff0:18a::1f";
          "dns.nameservers" = "185.12.64.1,185.12.64.2,2a01:4ff:ff00::add:1,2a01:4ff:ff00::add:2";
        };
      }
      {
        # managed macvlan on vSwitch. do not use (except for vrrp shenanigans)
        name = "public";
        type = "macvlan";
        config = {
          "parent" = "br-uplink";
        };
      }
      {
        name = "default";
        type = "ovn";
        config = {
          "network" = "cloudlab-ext";
          "security.acls" = "default";
          "security.acls.default.ingress.action" = "reject";
          "security.acls.default.egress.action" = "allow";
          "ipv4.address" = "10.6.0.1/16";
          "ipv4.nat" = "true";
          "ipv6.address" = "2a01:4f8:fff0:18a::1/64";
          "ipv6.nat" = "false";
          "bridge.mtu" = "1342";
        };
      }
      {
        name = "dnsbr";
        type = "bridge";
        config = {
          "ipv4.address" = "192.168.53.1/24";
          "ipv4.nat" = "false";
          "ipv6.address" = "fdeb:3a2c:4783::1/64";
          "ipv6.nat" = "false";
          # all-static addressing
          "ipv4.dhcp" = "false";
          "ipv6.dhcp" = "false";
          "ipv6.ra" = "false";
        };
      }
    ];
    jemand771 = {
      incus = {
        enable = true;
        localIp = config.jemand771.unbeatable.ip;
        trustedCertificates.willy = ../../certs/incus-client-willy.crt;
        memberConfig = lib.optionalAttrs config.jemand771.unbeatable.isCloud {
          "scheduler.instance" = "manual";
        };
        projects =
          lib.mapAttrs
            (
              _: project:
              project
              // {
                defaultNicConfig = {
                  "security.mac_filtering" = "true";
                  "security.ipv4_filtering" = "true";
                  "security.ipv6_filtering" = "true";
                }
                // project.defaultNicConfig or { };
              }
            )
            {
              default.config = {
                "limits.containers" = "0";
                "limits.instances" = "0";
                "restricted.networks.uplinks" = "cloudlab-ext";
              };
              infra = { };
              vpn = {
                config = {
                  # ipv4.routes is considered dangerous
                  # TODO would be nice if this could be more granular (upstream)
                  "restricted" = "false";
                  "limits.instances" = "1";
                };
                defaultNicConfig."security.acls" = "vpn";
              };
              ingress = {
                config."restricted.networks.access" = "default,public";
                defaultNicConfig."security.acls" = "ingress";
              };
              dns = {
                config = {
                  "restricted.networks.access" = "default,dnsbr";
                  "restricted.devices.proxy" = "allow";
                };
                defaultNicConfig."security.acls" = "dns-secondary";
              };
            };
        # self is evil
        networkAcls = with import ../../lib/incusNetworkAcls.nix { inherit lib; }; {
          default.ingress = enabled (allow [
            (ping { })
            (ssh (from "ingress"))
            (from "10.7.7.1/32")
          ]);
          # no rules but referencable as `source = "ingress";`
          ingress = { };
          vpn.ingress = enabled (allow {
            protocol = "udp";
            destination_port = "51820";
          });
          dns-primary.ingress = enabled (
            allow (tcpudp {
              source = "dns-secondary,ingress";
              destination_port = "53";
            })
          );
          dns-secondary.ingress = enabled (
            allow (tcpudp {
              source = "dns-primary";
              destination_port = "53";
            })
          );
        };
      };
      linstor = {
        enable = true;
        controller.enable = !config.jemand771.unbeatable.isCloud;
        controllers = map (ip: "linstor://${ip}") controllerIPs;
        localIp = config.jemand771.unbeatable.ip;
        dbStoragePool = if config.jemand771.unbeatable.isCloud then null else "incus_zfs";
        storagePools = lib.optionalAttrs (!config.jemand771.unbeatable.isCloud) {
          incus_zfs = {
            type = "zfs";
            backing = "rpool/incus-linstor";
          };
        };
      };
      openssh.enable = true;
      user.sshKeyset = "cloudlab";
      ovn = {
        enable = true;
        localIp = config.jemand771.unbeatable.ip;
        peers = controllerIPs ++ cloudIPs;
        chassis.enable = !config.jemand771.unbeatable.isCloud;
      };
      preservation.enable = true;
      zfs-rpool = {
        enable = true;
        extraDatasets = {
          "incus-local" = {
            type = "zfs_fs";
            options = {
              canmount = "off";
              mountpoint = "none";
            };
          };
        }
        // lib.optionalAttrs (!config.jemand771.unbeatable.isCloud) {
          "incus-linstor" = {
            type = "zfs_fs";
            options = {
              canmount = "off";
              mountpoint = "none";
            };
          };
        };
      };
    };
  };
}
