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

## Testing in a VM (virt-manager)

1. Create a VM: UEFI firmware, ≥30 GB disk, 8 GB RAM, video = Virtio with
   **3D acceleration checked** (Hyprland needs OpenGL). Install from the
   NixOS GNOME ISO (any ISO works — you only need it to boot the installer).
2. Boot the ISO, partition:

   ```bash
   sudo sgdisk -n 1:0:+512M -t 1:ef00 /dev/vda
   sudo sgdisk -n 2:0:0 /dev/vda
   sudo mkfs.fat -F 32 -n BOOT /dev/vda1
   sudo mkfs.ext4 -L nixos /dev/vda2
   sudo mount /dev/disk/by-label/nixos /mnt
   sudo mkdir -p /mnt/boot
   sudo mount /dev/disk/by-label/BOOT /mnt/boot
   ```

3. Get this repo onto the installer (push it to GitHub first, then):

   ```bash
   sudo nixos-install --flake github:K1joL/nixos-config#vm
   ```

   (For a private repo, clone it with a token or copy the folder in via
   virt-manager's folder sharing first, then `nixos-install --flake .#vm`.)

4. First login: user `k1jol`, password `changeme` — **run `passwd` right
   away.**

If Hyprland is unstable in the VM (virtio 3D is hit-or-miss), the VM still
validates packages, Docker and the build; Hyprland gets real testing on the
laptop.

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
