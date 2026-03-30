# Template system configuration for a generic server.
# Based on the custom nixos-deploy approach.

{ config, lib, ... }:
let 
  # Import pinning and pkgs from the root defs/ directory
  inherit (import ./defs) nixpkgs pkgs;
in
{
  # Imports define the modules and configuration files used by this system
  imports = [
    ./modules/basic
    ./hardware-configuration.nix # Specific hardware for this machine
  ];

  # Networking configuration
  my.networking = {
    dhcp = false; # Set to false for static IP
    hostName = "example-server";
    staticIP = "10.1.1.20"; # Replace with your target IP
    interfaceName = "eth0"; # Replace with your target interface (e.g., eth0, ens18)
    routerIP = "10.1.1.1"; # Replace with your gateway IP
  };

  # Set the nixpkgs location for use in modules
  my.basic.nixpkgs = nixpkgs;

  # DO NOT change this value unless you have a specific reason to.
  # This corresponds to the NixOS release version that this system was initially installed with.
  system.stateVersion = "24.11";
}
