# Hyprland and the desktop it drives. All user-level config.
{ pkgs, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    settings = {
      # Any monitor: preferred mode, auto position, scale 1 (same as GNOME
      # on this machine). For the exact laptop panel, swap in:
      #   monitor = "eDP-1,2560x1600@120,0x0,1";
      monitor = ",preferred,auto,1";

      "$mod" = "SUPER";

      env = [
        # Electron apps (VS Code, Discord, Obsidian) run native Wayland.
        "NIXOS_OZONE_WL,1"
      ];

      input = {
        kb_layout = "us,ru";
        # Super+Space switches layout — same keystroke GNOME used.
        kb_options = "grp:win_space_toggle";
        touchpad.natural_scroll = true;
      };

      # Started once, with the session.
      exec-once = [
        "waybar"
        "nm-applet"
      ];

      bind =
        let
          workspaces = map toString [ 1 2 3 4 5 6 7 8 9 ];
        in
        [
          "$mod, Return, exec, kitty"
          "$mod, D, exec, fuzzel"
          "$mod, Q, killactive"
          "$mod, M, exit"
          "$mod, F, fullscreen"
          "$mod, V, togglefloating"

          # Focus: arrows and vim keys
          "$mod, left, movefocus, l"
          "$mod, right, movefocus, r"
          "$mod, up, movefocus, u"
          "$mod, down, movefocus, d"
          "$mod, H, movefocus, l"
          "$mod, L, movefocus, r"
          "$mod, K, movefocus, u"
          "$mod, J, movefocus, d"

          # Screenshot a selected region to the clipboard
          ''      , Print, exec, grim -g "$(slurp)" - | wl-copy''
        ]
        # Super+N switches to workspace N, Super+Shift+N moves the window
        ++ map (n: "$mod, ${n}, workspace, ${n}") workspaces
        ++ map (n: "$mod SHIFT, ${n}, movetoworkspace, ${n}") workspaces;

      # Move/resize windows with the mouse
      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];

      # Media/brightness keys (don't repeat while held)
      bindl = [
        ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86MonBrightnessUp, exec, brightnessctl set +5%"
        ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
      ];
    };
  };

  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [ "tray" "network" "pulseaudio" "battery" ];

      clock.format = "%H:%M  %d.%m";
      network.format-wifi = "";
      network.format-ethernet = "";
      network.format-disconnected = "⚠";
      battery.format = "{capacity}%";
      battery.format-charging = " {capacity}%";
    };
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", sans-serif;
        font-size: 13px;
      }
    '';
  };

  services.mako.enable = true;   # notifications (systemd user service)
  programs.fuzzel.enable = true;  # app launcher
  programs.kitty.enable = true;   # terminal
}
