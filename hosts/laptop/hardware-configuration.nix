# PLACEHOLDER for the real laptop. It assumes the same labels as the VM
# (root ext4 "nixos", EFI vfat "BOOT") and works if you partition that way.
# On install day, regenerate the real one:
#   sudo nixos-generate-config --dir /tmp/hw
#   sudo cp /tmp/hw/hardware-configuration.nix ~/nixos-config/hosts/laptop/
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
    "nvme" "xhci_pci" "ahci" "usbhid"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
