# Shared system settings: boot, locale, nix itself, networking, the user.
{ pkgs, ... }:

{
  # --- Boot ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # NOTE: stock NixOS needs Secure Boot turned OFF in the firmware.

  # --- Locale / timezone ---
  time.timeZone = "Europe/Moscow";
  i18n.defaultLocale = "en_US.UTF-8";

  # --- Nix itself ---
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # yandex-music and a few other apps are marked unfree in nixpkgs.
  nixpkgs.config.allowUnfree = true;

  # --- Networking ---
  networking.networkmanager.enable = true;

  # --- User ---
  users.users.k1jol = {
    isNormalUser = true;
    description = "Shults Bogdan";
    extraGroups = [
      "wheel" "networkmanager" "docker" "video" "input" "audio"
    ];
    # TEMPORARY — only for first boot. Change it right away: `passwd`
    initialPassword = "changeme";
  };

  # Small always-available CLI set. The big app list lives in
  # modules/packages.nix.
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    htop
    tree
    unzip
    zip
  ];
}
