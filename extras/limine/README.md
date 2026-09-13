# Limine appearance

Solid Ethereal styling: deep navy background, warm text, and violet accents.
Configured for the workstation’s 3440×1440 display.

`style.conf` contains global appearance settings only. Merge these into the
header of `/boot/limine.conf`, before the first boot entry, preserving the timeout
and every boot/snapshot entry. Administrator access is required.

The installed Limine entry and snapshot tools preserve these global settings.
The main desktop installer does not apply this boot styling automatically.
Desktop theme changes do not write to the EFI partition automatically.

The workstation boots `Arch Linux/linux-zen` automatically after five seconds.
Set these global options alongside the appearance header:

```ini
default_entry: Arch Linux/linux-zen
timeout: 5
remember_last_entry: no
```
