# VirtualBox VM hardware. This is a PLACEHOLDER — replace it with the file
# the VM itself generated at install: /etc/nixos/hardware-configuration.nix.
# On the VM:
#   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/hosts/vm/
# (The VM's own file knows its real disk, UUIDs and kernel modules.)
{ config, lib, pkgs, modulesPath, ... }:

{
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/BOOT";
    fsType = "vfat";
  };

  swapDevices = [ ];

  boot.initrd.availableKernelModules = [
    "ahci" "xhci_pci" "ehci_pci" "ata_piix" "usbhid" "sd_mod" "sr_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
