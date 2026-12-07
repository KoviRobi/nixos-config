# vim: set ts=2 sts=2 sw=2 et :
{
  lib,
  pkgs,
  config,
  ...
}:

{
  imports = [
    ./base-configuration.nix
    ./carallon.nix
    ../modules/graphical.nix
    (import ../modules/default-user.nix { })
    ../modules/ssh.nix
    ../modules/graphical.nix
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "saleae-logic-2"
      "saleae-logic"
    ];

  boot = {
    initrd = {
      kernelModules = [ "8021q" ];
      network.ssh = {
        enable = true;
        authorizedKeys = builtins.attrValues (import ../pubkeys.nix);
        hostKeys = [ "/etc/secrets/initrd/ssh_host_ed25519_key" ];
      };
      systemd.network = {
        enable = true;
        netdevs = {
          "carallon-vlan" = {
            netdevConfig = {
              Kind = "vlan";
              Name = "carallon-vlan";
            };
            vlanConfig.Id = 2;
          };
        };
        networks = {
          "carallon-phy" = {
            matchConfig.Name = "enp0s31f6";
            networkConfig.VLAN = "carallon-vlan";
          };
          "carallon-dhcp" = {
            matchConfig.Name = "carallon-vlan";
            networkConfig.DHCP = "yes";
            dhcpV4Config.ClientIdentifier = "mac";
          };
        };
      };
    };
    # For PCIe passhtrough
    kernelParams = [ "intel_iommu=on" ];
  };

  systemd.targets.emergency.wants = [ "sshd.service" ];

  services = {
    nixseparatedebuginfod2.enable = true;
    lldpd.enable = true;
    xserver.dpi = 93;
    udev.packages = with pkgs; [
      saleae-logic-2
      open_dp100
    ];
  };

  virtualisation = {
    lxc.enable = true;
    docker = {
      enable = true;
    };
    podman = {
      enable = true;
    };
    libvirtd = {
      enable = true;
      nss.enableGuest = true;
      qemu = {
        vhostUserPackages = [ pkgs.virtiofsd ];
        swtpm = {
          enable = true;
        };
      };
    };
  };
  users.users.default-user.extraGroups = [
    "scanner"
    "lp"
    "docker"
    "libvirtd"
    "lxd"
    "_lldpd"
  ];

  environment.unixODBCDrivers = [
    pkgs.unixodbcDrivers.sqlite
    pkgs.unixodbcDrivers.psql
  ];

  nixpkgs.config.allowUnfree = true; # For chrome
  environment.systemPackages = with pkgs; [
    sigrok-cli
    saleae-logic-2
    open_dp100
    google-chrome
    mcuxpresso
    (pkgs.writeShellScriptBin "resus" ''systemctl reboot --boot-loader-entry=opensuse.conf'')
  ];

  networking.firewall.interfaces = {
    private-bridge.allowedUDPPorts = [
      67 # bootps
    ];
    pi-bridge.allowedUDPPorts = [
      67 # bootps
    ];
    rnd-bridge.allowedUDPPorts = [
      67 # bootps
    ];
    manatee-bridge.allowedUDPPorts = [
      67 # bootps
      69 # tftp
    ];
    rnd-bridge.allowedTCPPorts = [
      139 # netbios-ssn
      445 # microsoft-ds
    ];
  };
}
