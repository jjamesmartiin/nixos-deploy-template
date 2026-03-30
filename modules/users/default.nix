# This module defines the primary user account and SSH access.
# It uses public keys from external files for easy maintenance.

{ config, pkgs, lib, ... }:
let
  # Import user and system public keys
  pubkeys_users = import ./pubkeys_users.nix;
  
  # Replace with your actual username
  username = "main-user"; 
in
{
  # Allow the main user to run sudo without a password
  nix.settings.trusted-users = [ username "root" ];
  security.sudo.enable = true;

  # Define the main user account
  users.users.${username} = {
    isNormalUser  = true;
    home  = "/home/${username}";
    description  = "Primary System User";
    extraGroups  = [ "wheel" "networkmanager" ]; # wheel allows sudo access
    
    # Authorized SSH keys for this user
    openssh.authorizedKeys.keys  = [ pubkeys_users.main-user ];
  };

  # SSH access for the root account
  users.users.root.openssh.authorizedKeys.keys = [ pubkeys_users.main-user ];
  
  # Optional: Disable password-based mutable users for stricter security
  users.mutableUsers = false; 
}
