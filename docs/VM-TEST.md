# Clean Arch VM acceptance

Status: pending. Staged config installation is not a substitute for a boot test.

1. Install x86_64 Arch with networking, a regular sudo user, and working VM graphics.
2. Copy/clone this repo. Run the dry run and then `./install.sh --portable --keyboard us --gdm`.
3. Reboot, select Hyprland, verify bar, background, authentication agent, sound,
   networking, default browser/private mode, screenshot, and terminal startup.
4. Select each theme; check wallpaper previews, open Foot recoloring, notifications,
   authentication prompt, and LazyVim startup/theme switching.
5. Test launcher empty/search/calculator states, clipboard capture/copy/clear, tray
   context menus/outside-click dismissal, dock toggle/pins/focus/fullscreen behavior.
6. Reinstall; verify backups and that shell hooks and autostarts are not duplicated.
7. Restore a user backup and verify the earlier configs return.
8. On another VM snapshot, test `--with-steam --gdm --autologin`; reboot and check
   login target and Steam silent startup/scaling. The VM needs compatible graphics.
9. Record package versions and results before tagging a release.

For an ISO later: automate these tests, establish package repository snapshots,
choose a license/name, and add an archiso profile with an installer. Keep storage,
bootloader, GPU selection and desktop configuration as separate installation steps.
