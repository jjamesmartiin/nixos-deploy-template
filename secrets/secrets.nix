# Secret definitions for use with agenix.
# This file maps encrypted files to the public keys that can decrypt them.
# After editing this file, run 'agenix -r' to rekey all secrets.

let
  # Import user and system public keys
  pubkeys_users = import ../modules/users/pubkeys_users.nix;
  pubkeys_systems = import ../modules/users/pubkeys_systems.nix;

  # List of all user public keys for broad access
  allUsers = [ pubkeys_users.main-user ];
  
  # List of all system public keys for system-wide access
  allSystems = [ pubkeys_systems.example-server ];
in
{
  # Example secret definition.
  # "my_secret.age".publicKeys = allUsers ++ [ pubkeys_systems.example-server ];
  
  # Hashed password for the main user (re-encrypt with your own keys)
  "main-user-password.age".publicKeys = allUsers ++ allSystems;
}
