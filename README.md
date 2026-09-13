# hypr-desktop

An Arch Linux desktop built around Hyprland and Quickshell. Exported from the
working desktop on 2026-09-13. This installs the desktop **after Arch is installed**;
it does not partition disks, install a kernel/bootloader, configure encryption,
or select GPU drivers. It is a starting point for a future distribution.

## Included

- Compact top bar: workspaces, clock/calendar, tray, Ethernet, audio, notifications.
- Search-first application launcher with automatic calculator results.
- Session menu, themed Polkit authentication, sound OSD, system settings.
- Persistent, searchable text/PNG clipboard history.
- Optional macOS-inspired dock with saved pins, magnification and context menus.
- Ethereal, Tokyo Night, Nord, and their wallpapers; themes apply live to the shell,
  Foot, Ghostty, Dunst, Hyprland, Hyprlock, Cava, btop, Herdr, and LazyVim.
- Foot default terminal; Adwaita Sans UI font; JetBrains Mono Nerd terminal font.
- HyprQuickshot screenshots on Super+Shift+S.
- 125% display scaling, unscaled XWayland, subtle window transparency.
- Optional Steam with `GDK_DPI_SCALE=1.25` and silent startup.
- Optional GDM with automatic login to Hyprland.
- EasyEffects headset presets and CS2 audio routing; see [audio notes](docs/AUDIO.md).
- Limine appearance and boot/snapshot configuration references in `extras/`; see
  [snapshot setup](docs/SNAPSHOTS.md). These boot changes are not applied by the desktop installer.

The initial appearance matches the exported setup: **Ethereal / Cosmic**, Swedish
keyboard, flat mouse acceleration and sensitivity -0.15, and the dock disabled (toggle in System Settings).
The removed hyprbars/title-bar plugin is not included.

## Install on fresh Arch

Prerequisites: bootable x86_64 Arch, working graphics drivers and networking,
a regular user with a home directory and sudo access. Log in as that user.
Clone the repository, then run:

```sh
sudo pacman -Syu --needed git python sudo
git clone https://github.com/mackilanu/hypr-desktop.git
cd hypr-desktop
./install.sh --dry-run --with-steam --gdm --autologin
./install.sh --with-steam --gdm --autologin
```

The final command installs the complete exported desktop including Steam and
GDM autologin. Pacman will ask about package changes; sudo may ask for a password.
Steam enables Arch's multilib repository. The installer uses a full `pacman -Syu`
upgrade, never a partial upgrade. Required packages are in `packages/` and use
Arch's official repositories; no AUR helper is needed.

GDM and NetworkManager are **enabled for future boots**, not restarted. The installer
does not log you out or reboot. After it finishes, reboot or choose Hyprland at
login. Without GDM, start the session with `start-hyprland` from a TTY.

For other monitors/layouts, omit the monitor-specific 180 Hz rule:

```sh
./install.sh --portable --keyboard us --gdm
```

This uses each monitor's preferred mode at 125%. Without `--portable`, DP-3 uses
3440×1440@180 and other outputs use preferred mode. Change monitor rules in
`~/.config/hypr/hyprland.lua` if your hardware differs.

Other options:

```sh
./install.sh --help
./install.sh --theme nord
./install.sh --sync-editor                 # fetch the locked LazyVim plugins now
./install.sh --configs-only                # existing dependencies; no system changes
./install.sh --configs-only --target-home /tmp/desktop-preview
```

LazyVim otherwise downloads its plugins on first launch. Its lockfile is included.
`--configs-only` writes config files and generates the selected theme, but does not
install packages, enable services, set live GSettings/MIME defaults, or sync plugins.
An alternate home is allowed only in this mode. Run as a regular user, never root.

## Backups and restore

Existing managed directories/files are moved into a dated backup before copying.
The installer prints its location:

```text
~/.local/state/hypr-desktop/backups/<timestamp>/
```

Reinstalling creates another backup. It replaces managed config directories rather
than merging unknown old QML or Neovim files. The user's `.bashrc` is preserved,
with one hook to the supplied shell defaults. Existing browser MIME settings are
backed up before selecting Firefox. No browser profile or clipboard database ships.

To restore the user files from an install:

```sh
./install.sh --restore ~/.local/state/hypr-desktop/backups/<timestamp> --dry-run
./install.sh --restore ~/.local/state/hypr-desktop/backups/<timestamp>
```

Files displaced by restoration are retained inside that backup's `displaced/`
directory. Restore does **not** uninstall packages, revert Arch upgrades, change
GSettings, or disable services. System-file backups (pacman/GDM/AccountsService)
are separately stored under `/var/backups/hypr-desktop/<timestamp>/`; restore those
with administrator privileges if needed. Service choices can be reverted with
`systemctl disable gdm` / `systemctl disable NetworkManager` when appropriate.

Autologin is opt-in. An encrypted login keyring may still request its password
when apps access saved secrets. The themed Polkit agent handles privilege prompts.

## Daily controls

| Shortcut | Action |
| --- | --- |
| Super+Enter | Foot |
| Super+Space | Apps / calculator |
| Super+Esc | Log out, restart, shut down |
| Super+Shift+T | Themes and wallpapers |
| Super+Shift+V | Clipboard history |
| Super+Shift+S | Screenshot |
| Super+Shift+Enter | Default browser |
| Ctrl+Super+Q | Lock with Hyprlock |
| Super+Shift+B | Floating btop in Foot |
| Super+Shift+F | Floating GNOME Files |
| Super+Ctrl+B | Private browser window |
| Super+T | Float/tile |
| Super+F | Fullscreen |
| Alt+Tab / Alt+Shift+Tab | Focus/cycle windows |
| Super+1…0 | Workspace |
| Super+Shift+1…0 | Move window to workspace |

Right-click the app icon in the top bar for System Settings, including the dock
toggle and default browser. Dock pins live in `~/.config/quickshell/mint/dock/`.
Use `desktop-dock on|off|toggle` or `mouse-speed -0.15` from the terminal.
Themes live in `~/.config/desktop-themes/`; each includes a JSON palette and wallpapers.

## Repository layout

- `home/`: curated files installed relative to the target home; edit these as source.
- `install.sh`, `scripts/install.py`: user installer, dry run, staging and restoration.
- `scripts/system.py`: explicit privileged package-repository/service/login changes.
- `packages/`: package lists and observed versions from the original machine.
- `tests/`: installer staging and restore tests.
- `docs/`: provenance, differences from the live snapshot, VM validation checklist.

Changes in this repository do not automatically change the current desktop.
Runtime settings, history, caches, logs, browser profiles, accounts, games and keys
are not tracked. The installer's generated wallpaper URI uses the destination home.

## Validation and compatibility

```sh
python3 scripts/check.py
python3 -m unittest discover -s tests -v
```

The exported desktop runs with Hyprland 0.56.2, Quickshell 0.3.1, Qt 6.11.2,
Foot 1.28 and Neovim 0.12.5. The installer rejects older required compositor/shell APIs.
Arch is rolling release: `packages/tested-versions.txt` records the source system,
but **does not pin package downloads**. A future distribution needs a tested package
repository/snapshot and image build pipeline.

Staging, reinstall/restore, path handling and config checks have been tested locally.
A complete clean-Arch install and reboot has **not yet been verified in a VM**.
See [the VM checklist](docs/VM-TEST.md) before calling this release-ready.

## Sources

[Arch GDM documentation](https://wiki.archlinux.org/title/GDM),
[Quickshell](https://quickshell.org),
[Hyprland](https://wiki.hypr.land).
See [third-party notices](docs/THIRD-PARTY.md) for bundled code and wallpaper sources.
