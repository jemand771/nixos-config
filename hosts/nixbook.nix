# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  deployment.tags = [ "personal" ];
  # framework specific stuff
  services.fprintd.enable = true;
  hardware.keyboard.qmk.enable = true;
  services.fwupd.enable = true;
  services.power-profiles-daemon.enable = true;
  boot.kernelParams = [
    # disable panel self-refresh (0x10) and panel replay (0x400) to avoid flickering/artifacts
    "amdgpu.dcdebugmask=0x410"
  ];
  # TODO move me
  environment.systemPackages = with pkgs; [ blender ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixbook"; # Define your hostname.

  # Enable networking
  networking.networkmanager = {
    enable = true;
    ensureProfiles.environmentFiles = [ config.age.secrets.nixbook-wireguard-key.path ];
    ensureProfiles.profiles.cvpn = {
      connection = {
        id = "cvpn";
        uuid = "479e7609-aa7b-4c1f-8600-5b7ec4f67a00";
        type = "wireguard";
        interface-name = "cvpn";
        autoconnect = false;
      };
      wireguard = {
        private-key = "$NIXBOOK_WIREGUARD_KEY";
        mtu = 1280;
      };
      "wireguard-peer.Q0nyJDSCKVtrYKK/HA/QHqSAwaJLuJGItjgKH//DdDY=" = {
        # TODO dns
        endpoint = "46.225.196.59:51820";
        allowed-ips = "10.6.0.0/16;192.168.0.0/24;10.7.0.0/16;";
        persistent-keepalive = 15;
      };
      ipv4 = {
        method = "manual";
        address1 = "10.251.6.2/32";
      };
      ipv6.method = "disabled";
    };
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Install firefox.
  programs.firefox.enable = true;

  services.openssh.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };
  programs.kdeconnect.enable = true;

  jemand771.printer.enable = true;
  hardware.logitech.wireless.enable = true;
  jemand771.meta.personal-system = true;
  home-manager.users.willy.imports = [
    {
      jemand771.ssh = {
        enable = true;
        hostsets = {
          cloudlab.enable = true;
          d39s.enable = true;
          homelab.enable = true;
          personal.enable = true;
        };
      };
      jemand771.ai.enable = true;
    }
  ];
  system.stateVersion = "24.05";
}
