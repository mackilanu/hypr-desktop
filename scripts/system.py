#!/usr/bin/env python3
"""Privileged, explicit system changes; never stops/restarts a running service."""
import argparse
import configparser
import datetime
import os
from pathlib import Path
import pwd
import shutil
import subprocess


def update_ini(path, section, values, backup):
    p = Path(path)
    backup_file(p, backup)
    cfg = configparser.ConfigParser(interpolation=None, strict=False)
    cfg.optionxform = str
    if p.exists(): cfg.read(p)
    if not cfg.has_section(section): cfg.add_section(section)
    for key, value in values.items(): cfg[section][key] = value
    p.parent.mkdir(parents=True, exist_ok=True)
    with p.open('w') as stream: cfg.write(stream, space_around_delimiters=False)


def backup_file(p, backup):
    if p.exists():
        dst = backup / str(p).lstrip('/')
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, dst)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--multilib', action='store_true')
    parser.add_argument('--services', action='store_true')
    parser.add_argument('--gdm', action='store_true')
    parser.add_argument('--autologin')
    args = parser.parse_args()
    if os.geteuid() != 0: parser.error('Run this helper through sudo.')
    if args.autologin:
        account = pwd.getpwnam(args.autologin)
        if account.pw_uid < 1000: parser.error('Autologin requires a regular user.')
        if not args.gdm: parser.error('--autologin requires --gdm')
    backup = Path('/var/backups/hypr-desktop') / datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    backup.mkdir(parents=True, mode=0o700)
    if args.multilib:
        p = Path('/etc/pacman.conf')
        text = p.read_text()
        if not any(line.strip() == '[multilib]' for line in text.splitlines()):
            backup_file(p, backup)
            p.write_text(text.rstrip() + '\n\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n')
    if args.services:
        subprocess.run(['systemctl', 'enable', 'NetworkManager.service'], check=True)
    if args.gdm:
        dm = Path('/etc/systemd/system/display-manager.service')
        if dm.is_symlink() and dm.resolve().name != 'gdm.service':
            raise SystemExit('Another display manager is enabled. Disable it explicitly before choosing --gdm.')
        subprocess.run(['systemctl', 'enable', 'gdm.service'], check=True)
    if args.autologin:
        update_ini('/etc/gdm/custom.conf', 'daemon', {'AutomaticLoginEnable': 'True', 'AutomaticLogin': args.autologin}, backup)
        account_path = Path('/var/lib/AccountsService/users') / args.autologin
        update_ini(account_path, 'User', {'Session': 'hyprland', 'XSession': 'hyprland', 'SessionType': 'wayland'}, backup)
        account_path.chmod(0o600)
    print('System file backups:', backup)


if __name__ == '__main__': main()
