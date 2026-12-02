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

  # QEMU guest agent: clean shutdown from virt-manager.
  # spice-vdagent: clipboard sharing between host and guest.
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  # Set ONCE at first install; never change afterwards.
  system.stateVersion = "26.05";
}
