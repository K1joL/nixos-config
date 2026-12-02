{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/desktop.nix
    ../../modules/packages.nix
    ../../modules/docker.nix
  ];

  networking.hostName = "nixos-laptop";

  # AMD Phoenix3 iGPU — nothing special needed, Mesa handles it.
  # The exact laptop panel (eDP-1, 2560x1600@120) is configured in
  # home/hyprland.nix.

  # Set ONCE at first install; never change afterwards.
  system.stateVersion = "26.05";
}
