# This file pins nixpkgs to a specific version for reproducibility.
# Update the commit and hash to use a different version of nixpkgs.

let
  # Pin to a specific version of nixpkgs (NixOS 24.11 branch)
  commit = "71caefce12ba78d84fe618cf61644dce01cf3a96";
  hash   = "sha256:1v4f4p1v444r56m6n4jdjc6i1wg3gx724l0rnr45j6cvn5hf5zf9"; 
  branch = "nixos-24.11";

in rec {
  # The nixpkgs source fetched from GitHub
  nixpkgs = fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/${commit}.tar.gz";
    sha256 = hash;
    name = "${branch}-${commit}";
  };

  # The imported packages from pinned nixpkgs
  pkgs = (import nixpkgs { config.allowUnfree = true; }).pkgs; 
}
