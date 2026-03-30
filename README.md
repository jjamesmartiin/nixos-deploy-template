# NixOS Deploy Template
A simple, robust framework for deploying NixOS to remote systems using a custom local-build approach.

This repository provides a template for managing multiple NixOS systems from a single source of truth. It uses a custom `build-and-deploy.sh` script to build the system locally and then pushes it to the target system over SSH. This is simpler than full-blown tools like NixOps but more flexible than standard `nixos-rebuild`.

## Why this exists?
- **Simplicity**: No complex state files or databases; just standard Nix and a shell script.
- **Local Control**: Modify and build configurations on your powerful workstation, then deploy to smaller systems.
- **Remote Editing**: Even after deployment, the system is configured such that you can still make local edits if needed.
- **Consistency**: Share common modules (like users, SSH, and networking) across all your servers.

---

## 1. Fresh NixOS Installation
Follow the [NixOS Installation Manual](https://nixos.org/manual/nixos/stable/#sec-installation) for your hardware or VM.

**Critical Steps during installation:**
1.  **Network**: Ensure you have a working network connection.
2.  **SSH**: Enable the SSH daemon in your initial `configuration.nix`.
    ```nix
    services.openssh.enable = true;
    services.openssh.settings.PermitRootLogin = "yes";
    ```
3.  **User**: Add your user to the `wheel` group for sudo access.
4.  **Hardware Config**: Copy the generated `/etc/nixos/hardware-configuration.nix` for later.

---

## 2. Setting Up this Repository
Once NixOS is installed and reachable via SSH:

### A. Clone the Template
Clone this repository to your local workstation.

### B. Configure Users and Keys
1.  Edit `modules/users/pubkeys_users.nix` and add your public SSH key.
2.  Edit `modules/users/default.nix` and set the `username` to your preferred account name.
3.  Edit `modules/users/pubkeys_systems.nix` and add the host key for your new system:
    ```bash
    ssh-keyscan -t ed25519 <target-ip-address>
    ```

### C. Create Your System File
1.  Duplicate the `systems/example-server` folder and name it after your host.
2.  Edit `systems/<your-host>/default.nix`:
    - Set the `hostName`.
    - Set the `staticIP` and `routerIP` if not using DHCP.
    - Set the `interfaceName` (e.g., `eth0` or `ens18`).
3.  Replace `systems/<your-host>/hardware-configuration.nix` with the one you copied from the target system during install.

---

## 3. Managing Secrets (Optional but Recommended)
This repository uses `agenix` for secret management (passwords, tokens, keys).

1.  Edit `secrets/secrets.nix` and map your new system to its host key.
2.  To create a secret:
    ```bash
    # Create an encrypted password for your user
    echo "your-hashed-password" > secrets/main-user-password.age.tmp
    agenix -e secrets/main-user-password.age -i ~/.ssh/id_ed25519 < secrets/main-user-password.age.tmp
    rm secrets/main-user-password.age.tmp
    ```
3.  To update secrets (after adding new system keys):
    ```bash
    cd secrets/
    agenix -r # Rekey all secrets
    ```

---

## 4. Deploying Your System
Run the deploy script from the root of the repository.

```bash
# Basic deployment (uses hostname as target IP and 'root' as user)
./build-and-deploy.sh --system <your-system-name>

# Advanced deployment specifying target IP and user
./build-and-deploy.sh -s <system-name> -t <target-ip> -u root
```

### What happens during a deploy?
1.  **Local Build**: Your system is built locally on your machine using `nix-build`.
2.  **Copy**: The resulting derivation is copied to the target system via `nix-copy-closure`.
3.  **Activation**: The script SSHes into the target and executes the switch command, making the new configuration active.

---

## Architecture and Structure

- **`build-and-deploy.sh`**: The main interface for deployment.
- **`default.nix`**: The root Nix file that defines the build process.
- **`defs/`**: Pinned versions of `nixpkgs` for reproducibility.
- **`modules/`**: Shared configuration modules (basic, networking, ssh, users).
- **`systems/`**: System-specific configurations.
- **`secrets/`**: Encrypted secrets managed by agenix.
- **`deps/`**: External dependencies like agenix.

## License
MIT
