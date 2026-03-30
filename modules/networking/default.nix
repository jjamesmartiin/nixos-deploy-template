# This module manages basic networking settings for NixOS.
# It supports both DHCP and static IP configurations.

{ config, lib, ... }:
let
  cfg = config.my.networking;
in
{
  options.my.networking = {
    dhcp = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use DHCP for network configuration. If false, static IP settings below are required.";
    };
    
    domain = lib.mkOption {
      type = lib.types.str;
      default = "example.com";
      description = "Default search domain for DNS resolution.";
    };    

    staticIP = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Static IP address (e.g., 10.1.1.10). Required if dhcp is false.";
    };

    prefixLength = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Subnet mask prefix (e.g., 24 for 255.255.255.0).";
    };

    hostName = lib.mkOption {
      type = lib.types.str;
      default = "nixos-system";
      description = "The hostname for the system.";
    }; 
    
    interfaceName = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Network interface name (e.g., eth0, ens18).";
    }; 

    routerIP = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Default gateway IP address. Required if dhcp is false.";
    }; 

    dnsServers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "8.8.8.8" "1.1.1.1" ];
      description = "List of upstream DNS servers.";
    };
  };

  config = {
    assertions = [ 
      { 
        assertion = !cfg.dhcp -> (cfg.interfaceName != "" && cfg.staticIP != "" && cfg.routerIP != "");
        message = "If DHCP is disabled, you must provide interfaceName, staticIP, and routerIP.";
      }
    ];

    networking = {
      hostName = cfg.hostName;
      search = [ cfg.domain ];
      nameservers = cfg.dnsServers;

      # Static IP configuration
      interfaces = lib.mkIf (!cfg.dhcp) {
        "${cfg.interfaceName}".ipv4.addresses = [
          { address = cfg.staticIP; prefixLength = cfg.prefixLength; }
        ];
      };

      # Default gateway configuration
      defaultGateway = lib.mkIf (!cfg.dhcp) {
        address = cfg.routerIP;
        interface = cfg.interfaceName;
      };
    };
  };
}
