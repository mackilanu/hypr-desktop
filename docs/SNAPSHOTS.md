# Bootable Btrfs snapshots

The current workstation uses the existing Snapper `root` configuration plus
`snap-pac`, `limine-snapper-sync`, and `limine-mkinitcpio-hook`.

- Pacman package transactions create pre/post root snapshots, including `pacman -Syu`.
- Limine's **Arch Linux → Snapshots** menu offers snapshots created after integration.
- Boot files are retained on the EFI partition, with matching kernel versions.
- `btrfs-overlayfs` follows `filesystems` in mkinitcpio's non-systemd HOOKS.
- Snapshot boots use a temporary writable overlay. To keep a selected system state,
  use `sudo limine-snapper-restore` and review the snapshot selected for restoration.
- `/home`, package cache, and logs are separate subvolumes on this machine and are
  not reverted by a root snapshot. These snapshots are not an off-disk backup.

Useful checks:

```sh
sudo snapper -c root list
sudo limine-snapper-list
sudo limine-snapper-info
systemctl status limine-snapper-sync.service
```

This disk/boot integration was configured on the existing workstation. The main
installer does not yet partition disks or automatically configure boot snapshots.
Do not copy a workstation's encryption identifiers or kernel command line to a
fresh machine. Configure `/etc/default/limine` for that machine's layout.

Upstream instructions:
- https://gitlab.com/Zesko/limine-snapper-sync
- https://gitlab.com/Zesko/limine-entry-tool
