# Root Nix expression for building and deploying NixOS configurations.
# This builds the configuration locally and bundles it with nixpkgs for deployment.

let
  # Import nixpkgs pinning and basic pkgs
  inherit (import ./defs) nixpkgs pkgs;

  # Load agenix for secret management
  agenix = (import ./deps/agenix.nix);

  # The system to build is passed from the environment (see build-and-deploy.sh)
  system = builtins.getEnv "SYSTEM"; 

  # The main derivation that represents the final configuration
  configuration = pkgs.stdenvNoCC.mkDerivation rec {
    name = "configuration";
    builder = "${pkgs.bash}/bin/bash";
    args = [ build-script ];

    # These folders will be available during the build phase
    src = ./systems + "/${system}";
    modules = ./modules;
    secrets = ./secrets;
    defs = ./defs;
    deps = ./deps;

    build-script =
      pkgs.writeScript "builder.sh" ''
      source $stdenv/setup
      set -xe

      # Copy definitions and common components
      cp -r $defs $TMP/defs
      cp -r $modules $TMP/modules
      cp -r $secrets $TMP/secrets
      cp -r $deps $TMP/deps

      # Copy the specific system's configuration
      mkdir -p $TMP/systems
      cp -r --no-preserve=mode $src $TMP/systems/${system}
      
      # Copy the system folder to the build output
      cp -r --dereference --no-preserve=mode $TMP/systems/${system} $out
    '';
  };

  # Local build of the system configuration
  # This builds the "toplevel" NixOS derivation
  profile = (import "${nixpkgs}/nixos" { configuration="${configuration}"; }).config.system.build.toplevel;

  # A shell script used on the target system to activate the configuration.
  rebuild-command = pkgs.writeShellScript "switch" ''
    store_path="$(dirname "$0")"
    cd $store_path
    echo "Rebuilding/switching to $store_path/configuration on $(hostname)."
    
    mkdir -p /var/log/nixos-deploy
    (
      date
      echo "$1" # User
      echo "$2" # Version
    ) > "/var/log/nixos-deploy/$(date +%Y%m%d-%H%M%S)"

    export NIXPKGS_ALLOW_UNFREE=1

    # Link the new configuration as the current one for GC root and reference
    sudo rm -f /etc/nixos/current-configuration
    sudo -E HOME=/root nix-store --add-root /etc/nixos/current-configuration --realize $store_path
    
    # Run the official NixOS rebuild switch
    sudo -E HOME=/root NIX_PATH=nixpkgs=./nixpkgs:nixos-config=${configuration}/default.nix nixos-rebuild switch
  '';
in
  assert system != "";

  # The final output derivation for the deployment package
  pkgs.stdenvNoCC.mkDerivation rec {
    name = "nixos-deploy";

    builder = "${pkgs.bash}/bin/bash";
    args = [ build-script ];
    src = configuration;

    inherit agenix;

    build-script = pkgs.writeScript "builder.sh" ''
      source $stdenv/setup
      set -xe

      mkdir $out
      cp -r --no-preserve=mode $src $out/configuration
      ln -s ${nixpkgs} $out/nixpkgs
      ln -s ${profile} $out/profile

      cp -a ${rebuild-command} $out/nixos-rebuild-switch
    '';
  }
