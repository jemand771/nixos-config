# incus

## start

```
incus create cina cina -d eth0,ipv4.address=10.6.0.21
incus config device add cina eth1 nic network=public
incus config device add cina eth2 nic network=public
incus start cina

incus create cinb cinb -d eth0,ipv4.address=10.6.0.22
incus config device add cinb eth1 nic network=public
incus config device add cinb eth2 nic network=public
incus start cinb
```

### dns

```
incus create cdns cdns -d eth0,ipv4.address=10.6.53.1
incus start cdns
```

```
incus create cdns-treble cdns-treble --target treble -d eth0,ipv4.address=10.6.53.11
incus config device add cdns-treble eth1 nic network=dnsbr ipv4.address=192.168.53.11 ipv6.address=fdeb:3a2c:4783::11 security.ipv4_filtering=true security.ipv6_filtering=true
incus config device add cdns-treble dns-tcp4 proxy nat=true listen=tcp:88.99.147.182:53 connect=tcp:192.168.53.11:53
incus config device add cdns-treble dns-udp4 proxy nat=true listen=udp:88.99.147.182:53 connect=udp:192.168.53.11:53
incus config device add cdns-treble dns-tcp6 proxy nat=true listen=tcp:[2a01:4f8:10a:2bcd::1]:53 connect=tcp:[fdeb:3a2c:4783::11]:53
incus config device add cdns-treble dns-udp6 proxy nat=true listen=udp:[2a01:4f8:10a:2bcd::1]:53 connect=udp:[fdeb:3a2c:4783::11]:53
incus start cdns-treble
```

```
incus create cdns-clef cdns-clef --target clef -d eth0,ipv4.address=10.6.53.12
incus config device add cdns-clef eth1 nic network=dnsbr ipv4.address=192.168.53.12 ipv6.address=fdeb:3a2c:4783::12 security.ipv4_filtering=true security.ipv6_filtering=true
incus config device add cdns-clef dns-tcp4 proxy nat=true listen=tcp:88.99.66.165:53 connect=tcp:192.168.53.12:53
incus config device add cdns-clef dns-udp4 proxy nat=true listen=udp:88.99.66.165:53 connect=udp:192.168.53.12:53
incus config device add cdns-clef dns-tcp6 proxy nat=true listen=tcp:[2a01:4f8:10a:12d3::1]:53 connect=tcp:[fdeb:3a2c:4783::12]:53
incus config device add cdns-clef dns-udp6 proxy nat=true listen=udp:[2a01:4f8:10a:12d3::1]:53 connect=udp:[fdeb:3a2c:4783::12]:53
incus start cdns-clef
```

### vpn

```
incus create cvpn cvpn -d eth0,ipv4.address=10.6.251.1 -d eth0,ipv4.routes=192.168.0.0/24,10.7.0.0/16 -d eth0,security.acls=vpn
incus network forward create default 46.225.196.59
incus network forward port add default 46.225.196.59 udp 51820 10.6.251.1
incus start cvpn
```

## ip change

```
incus config device override cina eth0 ipv4.address=10.6.0.21
```

## TODO

* auto-unset config removed from preseed (e.g. `incus project unset ingress restricted.devices.nic`)
* revisit macvlan vs. br-uplink bridge
* preservation on new vms
* ipv6
