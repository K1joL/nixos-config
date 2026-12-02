# The application and tooling list — what used to be apt/snap installs.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # --- GUI apps ---
    firefox
    vscode
    obsidian
    discord
    telegram-desktop
    qbittorrent
    vlc
    onlyoffice-desktopeditors
    yandex-music
    amnezia-vpn

    # Cursor has no nixpkgs package. Download the AppImage and run:
    #   appimage-run ~/Downloads/Cursor.AppImage
    appimage-run

    # --- Desktop utilities ---
    wl-clipboard               # wl-copy / wl-paste
    grim                       # screenshots
    slurp                      # region selection
    libnotify                  # notify-send
    brightnessctl              # laptop screen brightness
    networkmanagerapplet       # nm-applet in the tray

    # --- Development ---
    nodejs
    python3
    openjdk17
    flutter
    platformio
    docker-compose

    # --- C/C++ toolchain ---
    clang
    cmake
    gdb
    ninja
    pkg-config
    sqlite
    graphviz
    opencv
  ];

  # PlatformIO needs udev rules to flash devices over USB.
  services.udev.packages = [ pkgs.platformio-core.udev ];
}
