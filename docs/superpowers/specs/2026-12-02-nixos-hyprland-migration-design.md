# NixOS + Hyprland Migration — Design

Date: 2026-12-02
Status: draft (pending builder check)

## Intent and why

Shults Bogdan (user `k1jol`) is moving from Ubuntu 24.04 (GNOME/Wayland) on a
laptop to NixOS. Motivations, in their own words:

1. **Experimentation** — they want to learn NixOS by trying it.
2. **The store filesystem model** — they like that each app lives in its own
   isolated directory (`/nix/store/...`).
3. **Reproducibility** — the whole system described in files, rollback-able.

They do **not** want to reproduce GNOME. The desktop target is **Hyprland**.
Strategy: build and validate the config in a VM on the current Ubuntu system;
afterwards the user wipes and installs NixOS themselves. **The wipe, backup
execution, and OS install are the user's job — this design's deliverables
are the flake, the investigated backup list, and docs** (README with
rebuild/restore instructions).

## Goals

- One git repo at `~/nixos-config` containing the whole system.
- **Flake with home-manager embedded as a NixOS module** (approach A, chosen
  by the user — see Approaches).
- Two hosts in the flake:
  - `vm` — QEMU/KVM target for the experiment phase (no real hardware
    dependency, works without GPU passthrough).
  - `laptop` — the real machine (AMD iGPU, BOE 2560×1600 panel).
- Hyprland desktop with:
  - waybar (workspaces, tray, clock), kitty terminal, fuzzel launcher,
    mako notifications
  - fcitx5 for `us` / `ru` layout switching (Caps Lock toggle, matching
    their current GNOME behavior)
  - a sane keybinding set for a tiling workflow
- Same daily apps as today (see App inventory).
- Development stacks working: docker, node/npm, python (with venvs), OpenJDK
  17, Flutter, PlatformIO, OpenCV, Arduino, C/C++ toolchain (clang, cmake,
  gdb, ninja).
- Git with SSH-signed commits using key `~/.ssh/git_k1jol` (keys are copied
  manually; the config only declares the git settings).
- Locale `en_US.UTF-8`; fonts incl. Cyrillic coverage (Noto, DejaVu,
  JetBrains Mono) plus Liberation as MS-font substitute.
- The flake lives in a **private GitHub repo** (user's account `K1joL`,
  same account as their existing projects) so it survives the wipe.

### App inventory (from the current system)

In nixpkgs (expected — builder verifies exact attribute names / stability):

| Today (apt/snap) | NixOS |
|---|---|
| code (VS Code) | `vscode` |
| Cursor | AppImage — no Cursor package exists in nixpkgs (verified) |
| obsidian | `obsidian` |
| discord | `discord` |
| qbittorrent | `qbittorrent` |
| vlc | `vlc` |
| OnlyOffice | `onlyoffice-desktopeditors` (in nixpkgs, verified) |
| Yandex Music | `yandex-music` (in nixpkgs, unfree, verified) |
| docker | `virtualisation.docker` |
| Firefox (snap) | `firefox` (native) |
| build-essential/clang/cmake/gdb/ninja | compiler/toolchain packages |
| openjdk-17-jdk | `openjdk17` |
| flutter | `flutter` |
| platformio | `platformio` (used via VS Code — covers Arduino work; user dropped Arduino IDE) |
| python3 + pip | `python3` (+ `python3.withPackages` / venvs) |

Known-tricky, deliberately **not** in the initial declarative config:

- **zapret-discord-youtube** — DPI-circumvention script set. Runs as plain
  scripts from `~/scripts` (NixOS runs them fine); nftables integration can
  be made declarative later. Network context is Russia — Discord reachability
  depends on it.
- **v2rayN** — manual install or replace with `sing-box` (in nixpkgs) later.
- **AmneziaVPN** — `amnezia-vpn` **is** in nixpkgs (verified): declare it.
- **Iriun webcam** — needs a kernel driver + phone app; manual setup.
- **MS core fonts** — `ttf-mscorefonts` isn't redistributable; Liberation
  Fonts is the substitute.

## Non-goals and anti-goals

- **Not** migrating GNOME state (dconf, extensions: tiling-assistant, window
  session manager). Hyprland replaces this workflow.
- **No dual-boot.** The user wipes the laptop and installs NixOS
  themselves — partitioning and installer steps are out of scope here.
- **Not** recreating every `apt-mark showmanual` package verbatim — a curated
  subset that covers daily use.
- **Anti-goal:** a config that works only by manual tinkering outside the
  repo (defeats reproducibility).
- **Anti-goal:** imperative package installs (`nix profile install` outside
  the flake) accumulating outside the config.

## Constraints

- Hardware: single NVMe **953.9 GB**. Current layout: 1 GB EFI (vfat),
  488.3 GB ext4 `/` (~280 GB used), 16 MB MSR, **463.8 GB NTFS (Windows
  partition)**, 735 MB NTFS recovery. The machine is an HONOR MagicBook;
  AMD Phoenix3 iGPU (Ryzen 7040-series) → Mesa/AMD driver, **no NVIDIA**.
  BOE eDP-1 2560×1600@120 Hz at scale 1.0, optional HDMI-1 external
  monitor (1920×1080). Whether the Windows partition is wiped is pending a
  user decision.
- Secure Boot is **ON** (checked via mokutil); current fs unencrypted ext4,
  8 GB swapfile, 30 GB RAM, no hibernation today (S3 sleep only).
- Bluetooth in daily use (JBL and FIIO BTR15 audio devices).
- Timezone `Europe/Moscow`.
- Input: `us` + `ru` xkb layouts. Today's layout toggle is GNOME's default
  **Super+Space** (no xkb-options are set — the doc originally assumed Caps
  Lock, which was wrong). New system defaults to Super+Space to match
  muscle memory; user may override.
- Locale `en_US.UTF-8`.
- User: `k1jol`, hostname currently `k1jol-BRI-XX` (new hostname in the
  flake: `nixos-laptop`).
- Data: 280 GB on `/` incl. home. Must be backed up before the wipe.
- Today's date: 2026 — use a recent nixpkgs release; Hyprland should come
  from the same nixpkgs rev as everything else (pinned in `flake.lock`).

## Approaches considered

**A. Single flake, home-manager embedded as NixOS module — CHOSEN.**
One repo, one command (`sudo nixos-rebuild switch --flake .#vm` or
`.#laptop`), one generation per rebuild, atomic rollback from the boot menu.
Tradeoff: a syntax error in user config fails the whole build; system and
user config share a repo. Chosen for: simplest mental model while learning
NixOS, full rollback, least moving parts. Splitting to standalone
home-manager later is a small refactor.

**B. Flake + standalone home-manager.** `nixos-rebuild` for the system,
`home-manager switch` for the user env; user config portable to non-NixOS
hosts. Rejected for now: two commands and two generations to keep in sync is
more overhead for a single laptop.

**C. Classic channels, no flake.** Pre-2023 style, matches old tutorials.
Rejected: no lockfile, weaker reproducibility — directly against the stated
motivation.

## Decided (user + me, during brainstorming)

1. Structure: approach A (single flake, embedded home-manager).
2. Install path: VM first (QEMU/KVM on Ubuntu), then wipe the laptop and
   install for real. The flake carries both targets.
3. Desktop: Hyprland + waybar + kitty + fuzzel + mako; fcitx5 for en/ru.
4. GNOME is not migrated; Hyprland workflow is built fresh.
5. App inventory per the table above; tricky apps (zapret, v2rayN, Amnezia,
   Iriun) start as manual/script installs, made declarative later.
6. Repo location: `~/nixos-config`, git-initialized.
7. Data protection: investigated 2026-12-03 (numbers below). The user asked
   "what do I actually need to back up?" — the answer: **~17 GB of real
   data**, not 280 GB. The plan is a plain `rsync -a` of the list below to
   any destination the user picks (external drive, cloud, another machine);
   NixOS-side restore is a reverse rsync after install.
8. Disk encryption: **no LUKS — plain ext4** (user's choice).
9. Adopted old state: **Firefox profile only** (819 MB). Keyring, proxy/VPN
   configs, browser-independent state: clean start.
10. Arduino IDE: **dropped** — Arduino work goes through PlatformIO in VS
    Code.
11. The flake goes to a **private GitHub repo** under the user's `K1joL`
    account; install-day transfer = `git clone` (requires the backed-up
    `~/.ssh` keys restored first).
12. The 169 GB Trash (`~/.local/share/Trash`) is the reason the disk looks
    full; recommend emptying it before the wipe — not backed up.

### Backup list (investigated 2026-12-03)

**Must back up (~16.5 GB):**

| What | Size | Why |
|---|---|---|
| `~/.ssh` | 20 KB | keys — gates everything (git sign, clone) |
| `~/proj` minus pushed repos | ~13 GB | 9 of 11 project dirs are not on any remote: `iot`, `ioteye`, `ioteye_work`, `PingNativeAndroid`, `PlatformIO`, `poetika`, `svtest`, `vuz`, `work_nav` |
| `~/Documents` | 158 MB | |
| `~/ObsidianVaults` | 28 MB | |
| `~/Pictures` | 9 MB | |
| Docker named volumes (metrics + Grafana) | ~60 MB | 12-month monitoring data; `docker run --rm -v <vol>:/data -v $PWD:/bak alpine tar czf /bak/<vol>.tgz /data` |
| Firefox profile `~/snap/firefox/common/.mozilla` | 819 MB | user chose to adopt it |
| `~/.gitconfig` | <1 KB | reference for the declarative version |

**Optional (user's call):** `~/Downloads` (2.4 GB), Telegram media
`~/.local/share/TelegramDesktop` (534 MB — re-downloadable from Telegram).

**Do not back up (re-downloadable / regenerable):** `~/Android/Sdk` (16 GB),
`~/develop/flutter` (2.4 GB), `~/Apps/android-studio` (3.5 GB), `~/.cache`
(13 GB), `~/.config` app caches (Code 1.1 GB, discord 691 MB — the config
parts get re-declared), `~/snap` (3.4 GB), Trash (169 GB — empty it).

### Builder check (2026-12-03) — verified facts and settled calls

The builder review verified the following; these are now settled unless the
user says otherwise (marked **my call**):

- Disk is 953.9 GB with a 463.8 GB NTFS Windows partition (see Constraints).
- Docker uses **two named volumes** (~60 MB, 12-month metrics + Grafana
  dashboards in `~/proj/iot/monitoring_configs`) — **my call:** export with
  `docker volume` tar backup before the wipe; restore on NixOS.
- **My call:** layout toggle = Super+Space (matches today), Caps Lock stays
  Caps Lock.
- **My call:** VM phase uses virt-manager/QEMU/KVM on the current Ubuntu.
- **My call:** bluetooth enabled, no printers, no hibernation (matches
  today), timezone `Europe/Moscow`, GNOME scale 1.0 preserved in Hyprland.
- Package availability verified against nixpkgs (master/26.05/26.11):
  `yandex-music` ✅ (unfree), `amnezia-vpn` ✅, `onlyoffice-desktopeditors`
  ✅, `arduino-ide` (2.x) ✅, `cursor` ❌ (AppImage), `arduino` 1.x ❌.

## What's left to the builder

- Exact nixpkgs attribute names and release choice (stable vs unstable) for
  every app; AppImage fallbacks where a package doesn't exist.
- `hardware-configuration.nix` for both hosts (VM: virtio; laptop: AMD,
  generated at install time).
- Hyprland/waybar/fuzzel/mako option details and keybinding map.
- fcitx5 + Hyprland integration details (env vars, layout toggle).
- Whether docker users group, `virtualisation.docker.enable`, etc. need
  platformio/arduino udev rules (yes — `users.users.k1jol.extraGroups`).
- Git repo initialization, private GitHub remote, first commit, and README
  with rebuild commands.
- The VM experiment workflow (virt-manager run-through) and a short
  install-day checklist for the user (boot USB, `nixos-rebuild --flake`,
  reverse-rsync restore).
