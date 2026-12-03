---
created: 2026-12-03T00:33
updated: 2026-12-03T19:33
---
# nixos-config

Shults Bogdan's NixOS configuration — one flake, two hosts:

```
nixos-config/
├── flake.nix                       # entry point: nixpkgs + home-manager pins
├── hosts/
│   ├── vm/                         # QEMU target for experimenting
│   └── laptop/                     # the HONOR MagicBook (AMD iGPU)
├── modules/
│   ├── base.nix                    # boot, locale, nix, network, user
│   ├── desktop.nix                 # Hyprland session, sound, BT, fonts
│   ├── packages.nix                # the app/tool list
│   └── docker.nix
└── home/                           # user-level (home-manager)
    ├── default.nix                 # git, bash
    └── hyprland.nix                # Hyprland, waybar, kitty, fuzzel, mako
```

## Rebuild

```bash
cd ~/nixos-config
sudo nixos-rebuild switch --flake .#vm      # or .#laptop
```

Rollback: pick the previous generation in the systemd-boot menu at power-on,
or `sudo nixos-rebuild switch --rollback`.

Free up old generations once in a while: `nix-collect-garbage -d`

## Testing in the VirtualBox VM

Your VM already runs a minimal NixOS — wire it to this flake, no reinstall:

1. Get the repo into the VM. Easiest: SSH from the host. In VirtualBox VM
   settings → Network → Advanced → **Port Forwarding**: host port `2222` →
   guest port `22` (your VM config already runs openssh). Then on the host:

   ```bash
   scp -P 2222 -r ~/nixos-config youruser@localhost:~
   ```

2. On the VM, replace the placeholder hardware file with the real one:

   ```bash
   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/hosts/vm/
   ```

3. Rebuild the running system onto the flake:

   ```bash
   sudo nixos-rebuild switch --flake ~/nixos-config#vm
   ```

   This creates user `k1jol` (password `changeme` — run `passwd` right
   away) alongside the old `youruser`; ignore or delete the old one.

4. Hyprland starts from a TTY: log in as `k1jol`, type `Hyprland`.

VirtualBox notes:

- Enable 3D acceleration (VM settings → Display → VMSVGA + 3D) — Hyprland
  needs OpenGL. VirtualBox + Wayland is the flakiest test bench there is;
  if Hyprland misbehaves in the VM, that's usually the VBox graphics stack,
  not your config. virt-manager/KVM (Virtio video + 3D) is the better
  compositor sandbox — if you switch, swap one line in `hosts/vm/default.nix`
  (comment there shows what).
- Timezone in the flake is `Europe/Moscow` (your real zone); the VM's
  default config had the ISO-guessed `Europe/Amsterdam`. The flake wins on
  rebuild; override in `hosts/vm/default.nix` if you want it different.

## Installing on the laptop

1. Back up per the list in
   `docs/superpowers/specs/2026-12-02-nixos-hyprland-migration-design.md`
   (the short version: `~/.ssh`, the 9 un-pushed `~/proj` dirs, Documents,
   ObsidianVaults, Pictures, Docker volumes, Firefox profile — ~17 GB).
2. Turn Secure Boot **off** in firmware.
3. Boot the ISO, partition as above (labels `nixos` / `BOOT`), then:

   ```bash
   sudo nixos-generate-config --dir /tmp/hw
   # copy the generated hardware-configuration.nix into hosts/laptop/
   sudo nixos-install --flake .#laptop
   ```

4. Restore the backup (reverse rsync), import Docker volumes:

   ```bash
   docker volume create <name>
   docker run --rm -v <name>:/data -v $PWD:/bak alpine tar xzf /bak/<name>.tgz -C /
   ```

## Notes

- **Cursor**: no nixpkgs package. `appimage-run ~/Downloads/Cursor.AppImage`
- **Layout switch**: Super+Space (same as GNOME used). Caps Lock is Caps Lock.
- **Not ported yet** (deliberate — kept manual): zapret-discord-youtube,
  v2rayN, Iriun webcam. Run the scripts as before; make them declarative later.
- The flake pins exact nixpkgs/home-manager commits in `flake.lock`. Update
  with `nix flake update`, review, rebuild.
