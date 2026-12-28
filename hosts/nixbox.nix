# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  microvm,
  pkgs,
  config,
  ...
}:

{
  deployment.tags = [ "personal" ];
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.consoleMode = "max";
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixbox"; # Define your hostname.

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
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

  # Enable automatic login for the user.
  services.displayManager.autoLogin.enable = true;
  services.displayManager.autoLogin.user = "willy";

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    solaar
    # TODO broken
    # streamdeck-ui
    nvtop
    nfs-utils
    wineWow64Packages.full
    winetricks
    protontricks
    qpwgraph
    gpu-screen-recorder-gtk
    jetbrains-toolbox
    firefox
    # TODO broken
    # (google-cloud-sdk.withExtraComponents (
    #   with pkgs.google-cloud-sdk.components;
    #   [
    #     gke-gcloud-auth-plugin
    #   ]
    # ))
    blender
  ];
  hardware.xone.enable = true;
  programs.kdeconnect.enable = true;
  # TODO broken / moved to non-option package
  # programs.k3b.enable = true;
  programs.partition-manager.enable = true;
  programs.ausweisapp = {
    enable = true;
    openFirewall = true;
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  virtualisation.docker = {
    enable = true;
    daemon.settings.features.containerd-snapshotter = true;
  };
  virtualisation.podman.enable = true;
  boot.binfmt = {
    emulatedSystems = [
      "aarch64-linux"
      "armv7l-linux"
    ];
    preferStaticEmulators = true;
  };
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  virtualisation.waydroid.enable = true;
  services.openssh.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 200;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };

  imports = [
    ../backups.nix
    ../playground/minecraft.nix
    microvm.nixosModules.host
    ../playground/vms.nix
  ];
  home-manager.users.willy.imports = [
    {
      jemand771.ssh = {
        enable = true;
        hostsets = {
          cloudlab.enable = true;
          d39s.enable = true;
          homelab.enable = true;
        };
      };
      jemand771.ai.enable = true;
      jemand771.incus-client.enable = true;
      jemand771.kubeconfig.enable = true;
      jemand771.plasma = {
        enable = true;
        panelScreens = [
          0
          1
        ];
        taskbarLaunchers = [
          "applications:org.kde.dolphin.desktop"
          "applications:firefox.desktop"
          "applications:org.kde.konsole.desktop"
          "applications:discord.desktop"
        ];
      };
    }
  ];
  jemand771.printer.enable = true;
  jemand771.meta.personal-system = true;
  jemand771.fancontrol = {
    enable = true;
    enableNixboxProfile = true;
  };
  # manual hardware settings
  hardware.wooting.enable = true;
  hardware.logitech.wireless.enable = true;
  boot.kernelParams = [
    "pcie_port_pm=off"
    "pcie_aspm.policy=performance"
    "video=HDMI-A-2:panel_orientation=upside_down"
    "video=DP-2:panel_orientation=upside_down"
  ];
  jemand771.nvidiagpu.enable = true;

  systemd.network.networks."50-wg0" = {
    matchConfig.Name = "wg0";
    address = [
      # TODO v6?
      "10.251.6.2/32"
    ];
    linkConfig.MTUBytes = "1282";
  };
  systemd.network.netdevs."50-wg0" = {
    netdevConfig = {
      Kind = "wireguard";
      Name = "wg0";
    };
    wireguardConfig = {
      PrivateKeyFile = config.age.secrets.nixbox-wireguard-key.path;
      RouteTable = "main";
    };
    wireguardPeers = [
      {
        PublicKey = "Q0nyJDSCKVtrYKK/HA/QHqSAwaJLuJGItjgKH//DdDY=";
        AllowedIPs = [
          "10.251.6.0/24"
          "10.6.0.0/16"
        ];
        Endpoint = "46.225.196.59:51820";
        PersistentKeepalive = 15;
      }
    ];
  };

  system.stateVersion = "23.11";
}
