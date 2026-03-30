{ config, lib, pkgs, ... }:
let
  cfg = config.my.basic;
in
{
  imports = [
    ../networking
    ../ssh
    ../users
  ];

  options = {
    my.basic.nixpkgs = lib.mkOption {
      description = ''
        Setting the custom nixpkgs location. This is usually set automatically in the system file.
      '';      
      type = lib.types.str;
      readOnly = true;
    };
  };

  config = {
    # Set the NixPath to use the pinned nixpkgs
    nix.nixPath = [ "nixpkgs=${cfg.nixpkgs}" ];

    # Allow unfree packages by default
    nixpkgs.config.allowUnfree = true;

    # Essential packages for every system
    environment.systemPackages = with pkgs; [
      htop # system monitoring
      vim # text editor
      wget # downloader
      curl # downloader
      nmap # network scanner
      traceroute # network diagnostics
      gdu # disk usage analyzer
      killall # process management
    ];

    # Experimental features (needed for nix-command and flakes)
    nix.settings = {
      trusted-users = [ "jamesm" "root" ]; # Add your username here
      experimental-features = [ "nix-command" "flakes" ];
    };
  };
}
