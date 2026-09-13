# Export notes — 2026-09-13

Copied current active desktop configuration, not historical backups or a home-directory dump.

Portable adaptations made **only in this repository**, without changing the live desktop:

- Replace the old fullscreen dispatcher with the current Hyprland Lua API.
- Generate wallpaper paths for the destination user's home.
- Explicitly expose ~/.local/bin in the Hyprland session's PATH.
- Gate Steam startup and a clean desktop launcher behind --with-steam. All Steam
  launches use the user's working GDK_DPI_SCALE=1.25 method; obsolete desktop-action
  scaling flags are not copied.
- Provide optional monitor/layout settings and parameterized GDM autologin.
- Provide a portal preference file for Hyprland screen capture and GTK file pickers.
- Add user shell defaults through a managed source hook, not a copy of personal .bashrc.
- Preserve dock-off preference, current pins, opacity, fonts and Ethereal theme.

Not included: system passwords, GDM account records, SSH keys, browser profiles,
clipboard history, notifications/history, network credentials, Steam libraries or
game launchers, personal files, Codex settings, hardware drivers, disk contents/boot binaries,
and packages unrelated to the configured desktop.

The source fonts are Adwaita Sans and JetBrainsMono Nerd Font. qt6-imageformats is
explicitly required so WebP wallpaper previews work on a fresh machine.

The refreshed export includes Hyprlock, Cava/btop/Herdr theme integration, floating
utility shortcuts, flat pointer acceleration at -0.15, and EasyEffects/CS2 audio
configuration. Boot and Snapper examples live under extras/system; Limine styling
is under extras/limine. These are reviewed separately from desktop installation.
