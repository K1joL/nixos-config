# VM hardware. Assumes the partitioning from README.md:
#   EFI partition labeled BOOT, root ext4 labeled nixos.
# If your VM differs, regenerate with `nixos-generate-config` and merge.
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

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
    "xhci_pci" "virtio_pci" "virtio_blk" "sr_mod" "ahci"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
