# Add system host public keys here.
# These are used for agenix secret encryption so that specific machines can decrypt secrets.
# You can get the host key of a system by running:
# ssh-keyscan -t ed25519 <hostname-or-ip>

{
  # Example system entry
  example-server = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKv614fDGKATFvtLe/hHujgjWvMPZZ3o8xqt2dOZwUa+";
}
