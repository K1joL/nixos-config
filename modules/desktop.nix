# Desktop plumbing: the Hyprland session, graphics, sound, bluetooth, fonts.
{ pkgs, ... }:

{
  # The Hyprland session itself. The window manager *config* lives in
  # home/hyprland.nix (user-level).
  programs.hyprland.enable = true;

  # AMD iGPU on the laptop, virtio-gpu in the VM — Mesa covers both.
  hardware.graphics.enable = true;

  # Wayland portals: screen sharing, file chooser dialogs.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Sound: PipeWire (same stack modern Ubuntu uses).
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth (JBL + FIIO BTR15), with a tray applet.
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Firmware updates for laptop hardware.
  services.fwupd.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-emoji
    dejavu_fonts
    jetbrains-mono
    nerd-fonts.jetbrains-mono   # icons for waybar
    liberation_ttf              # substitute for MS core fonts
  ];
}
