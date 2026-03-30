# This module configures basic SSH settings.
# It prioritizes key-based authentication for security.

{ ... }:
{
  services.openssh = {
    enable = true;
    
    # Permit root login only with SSH keys for remote deployment.
    settings.PermitRootLogin = "prohibit-password"; 
    
    # Disable password-based authentication for improved security.
    settings.PasswordAuthentication = false; 
    
    # Ensure public key authentication is explicitly enabled.
    settings.KbdInteractiveAuthentication = false;
  };
}
