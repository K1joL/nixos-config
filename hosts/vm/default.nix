{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/docker.nix
  ];

  networking.hostName = "nixos-vm";

  # VirtualBox guest integration: shared clipboard, guest display driver,
  # vboxsf (shared folders). This host is the VirtualBox test bench.
  # If the test VM ever moves to virt-manager/QEMU, swap this line for:
  #   services.qemuGuest.enable = true;
  #   services.spice-vdagentd.enable = true;
  virtualisation.virtualbox.guest.enable = true;

  # Set ONCE at first install; never change afterwards.
  system.stateVersion = "26.05";
}
