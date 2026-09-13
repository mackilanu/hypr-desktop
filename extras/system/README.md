# System configuration references

These files preserve the workstation's boot/snapshot settings. They are references,
not files copied by the desktop installer. Root and home Snapper configurations
already exist on the source machine. See `../../docs/SNAPSHOTS.md` for usage.

Review and adapt these to the target machine before applying them. The mkinitcpio
configuration uses a udev-based initramfs, Plymouth, LUKS encryption and the
`btrfs-overlayfs` hook supplied by `limine-mkinitcpio-hook`. Do not replace a
systemd-based initramfs configuration with this example blindly. The Zen preset
is the original preset; `limine-mkinitcpio-hook` manages subsequent kernel builds.

No encryption keys, device UUIDs, account records, or disk partition tables ship.
