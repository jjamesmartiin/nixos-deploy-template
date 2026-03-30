# Generic hardware configuration for a KVM/Proxmox VM.
# You should generate a system-specific one using:
# nixos-generate-config --show-hardware-config

{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  boot.initrd.availableKernelModules = [ "ata_piix" "uhci_hcd" "virtio_pci" "virtio_scsi" "sd_mod" "sr_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  # Replace with your drive's actual UUID after install
  fileSystems."/" =
    { device = "/dev/disk/by-label/nixos"; # Use 'nixos' label by default
      fsType = "ext4";
    };

  # Optional: Swap configuration
  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
