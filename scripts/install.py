#!/usr/bin/env python3
"""Install the exported desktop onto an already installed Arch Linux system."""
import argparse
import datetime
import json
import os
from pathlib import Path
import pwd
import shutil
import subprocess
import sys

REPO = Path(__file__).resolve().parents[1]
DIRS = ['.config/hypr', '.config/quickshell/mint', '.config/quickshell/mint-auth',
        '.config/quickshell/hyprquickshot', '.config/desktop-themes', '.config/nvim',
        '.config/foot', '.config/ghostty', '.config/dunst', '.config/wofi', '.config/hypr-desktop']


def managed_paths():
    roots = [Path(p) for p in DIRS]
    for p in sorted((REPO/'home').rglob('*')):
        if p.is_file():
            rel = p.relative_to(REPO/'home')
            if not any(rel.is_relative_to(d) for d in roots): roots.append(rel)
    return roots


def packages(group):
    return [s for line in (REPO/'packages'/f'{group}.txt').read_text().splitlines()
            if (s := line.split('#')[0].strip())]


def run(args, **kwargs):
    print('+', ' '.join(map(str, args)), flush=True)
    return subprocess.run(list(map(str, args)), check=True, **kwargs)


def backup_path(home, rel, backup, records):
    dst = home/rel
    # A parent symlink could redirect writes outside the requested home.
    if not dst.parent.resolve().is_relative_to(home.resolve()):
        raise ValueError(f'Refusing destination outside target home: {dst}')
    exists = dst.exists() or dst.is_symlink()
    records.append({'path': str(rel), 'existed': exists})
    (backup/'manifest.json').write_text(json.dumps({'home': str(home), 'entries': records}, indent=2)+'\n')
    if exists:
        saved = backup/'files'/rel
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(dst), str(saved))
    dst.parent.mkdir(parents=True, exist_ok=True)


def restore(backup, dry_run):
    backup = Path(backup).expanduser().resolve()
    info = json.loads((backup/'manifest.json').read_text())
    home = Path(info['home'])
    # Restore is for this user's files, never a root filesystem operation.
    if home.stat().st_uid != os.getuid(): raise ValueError('Backup belongs to a different user.')
    for record in info['entries']:
        rel = Path(record['path'])
        if rel.is_absolute() or '..' in rel.parts: raise ValueError('Unsafe backup manifest.')
        saved = backup/'files'/rel
        if record['existed'] and not (saved.exists() or saved.is_symlink()):
            raise ValueError(f'Incomplete backup; refusing restore before moving any files: {saved}')
    print('Restore configurations into', home)
    if dry_run: return
    displaced = backup/'displaced'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    for record in reversed(info['entries']):
        rel = Path(record['path']); dst = home/rel
        if not dst.parent.resolve().is_relative_to(home.resolve()): raise ValueError('Unsafe destination parent.')
        if dst.exists() or dst.is_symlink():
            saved = displaced/rel; saved.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(dst), str(saved))
        if record['existed']:
            src = backup/'files'/rel; dst.parent.mkdir(parents=True, exist_ok=True)
            if src.is_symlink(): dst.symlink_to(os.readlink(src))
            elif src.is_dir(): shutil.copytree(src, dst, symlinks=True)
            else: shutil.copy2(src, dst)
    print('Restored. Replaced configs retained in', displaced)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--dry-run', action='store_true', help='Print the plan without writing files or installing packages')
    p.add_argument('--configs-only', action='store_true', help='Copy/generate configs only; no system, session, or package changes')
    p.add_argument('--target-home', type=Path, help='Alternate staging home (requires --configs-only)')
    p.add_argument('--with-steam', action='store_true', help='Enable multilib, install Steam, and configure silent 125%% startup')
    p.add_argument('--gdm', action='store_true', help='Install and enable GDM for next boot; never restart the current session')
    p.add_argument('--autologin', action='store_true', help='Enable GDM autologin for the installing user (requires --gdm)')
    p.add_argument('--portable', action='store_true', help='Omit the DP-3 3440x1440@180 rule; keep preferred modes at 125%%')
    p.add_argument('--keyboard', default='se', help='XKB layout (default: se)')
    p.add_argument('--theme', default='ethereal', choices=['ethereal', 'tokyo-night', 'nord'])
    p.add_argument('--sync-editor', action='store_true', help='Download the locked LazyVim plugins now')
    p.add_argument('--restore', type=Path, help='Restore the user files in a previous install backup')
    a = p.parse_args()
    if os.geteuid() == 0: p.error('Run as your regular desktop user, not root. System steps use sudo.')
    if a.restore: return restore(a.restore, a.dry_run)
    if a.autologin and not a.gdm: p.error('--autologin requires --gdm')
    if a.target_home and not a.configs_only: p.error('--target-home requires --configs-only')
    if a.configs_only and (a.gdm or a.autologin or a.sync_editor): p.error('System/editor actions cannot be combined with --configs-only')
    if not a.keyboard or any(c not in 'abcdefghijklmnopqrstuvwxyz0123456789_,-' for c in a.keyboard): p.error('Invalid XKB layout')
    home = (a.target_home or Path.home()).expanduser().absolute()
    if home == Path('/') or home == REPO or REPO.is_relative_to(home/'.config'): p.error('Unsafe target home')
    if not a.configs_only:
        if not Path('/etc/arch-release').exists(): p.error('Full installation requires Arch Linux')
        if not shutil.which('sudo'): p.error('Install sudo and grant this user sudo access first')
        dm = Path('/etc/systemd/system/display-manager.service')
        if a.gdm and dm.is_symlink() and dm.resolve().name != 'gdm.service': p.error('Another display manager is enabled; disable it before choosing --gdm')
    deps = packages('core') + (packages('steam') if a.with_steam else []) + (packages('gdm') if a.gdm else [])
    print('Target:', home, '\nTheme:', a.theme, '\nKeyboard:', a.keyboard)
    print('Monitor:', 'preferred mode at 125%' if a.portable else 'DP-3 3440x1440@180 at 125%; preferred fallback')
    if not a.configs_only: print('Packages (full Arch upgrade):', ' '.join(deps))
    print('Managed config roots:', ', '.join(map(str, managed_paths())))
    print('Steam:', a.with_steam, '| GDM:', a.gdm, '| Autologin:', a.autologin)
    if a.dry_run:
        print('Dry run: no changes made.')
        return
    if not a.configs_only:
        if a.with_steam: run(['sudo', 'python3', REPO/'scripts/system.py', '--multilib'])
        run(['sudo', 'pacman', '-Syu', '--needed', *deps])
        # The Lua config and native popups require these API generations.
        for package, minimum in [('hyprland','0.56.2'), ('quickshell','0.3.1'), ('qt6-base','6.11')]:
            version = subprocess.check_output(['pacman','-Q',package],text=True).split()[1]
            if int(subprocess.check_output(['vercmp',version,minimum],text=True)) < 0:
                raise ValueError(f'{package} {minimum}+ required; found {version}')
    home.mkdir(parents=True, exist_ok=True)
    backup = home/'.local/state/hypr-desktop/backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    backup.mkdir(parents=True, mode=0o700)
    records = []
    print('User backup:', backup, flush=True)
    for rel in managed_paths():
        backup_path(home, rel, backup, records)
        src = REPO/'home'/rel; dst = home/rel
        if src.is_dir(): shutil.copytree(src, dst)
        else: shutil.copy2(src, dst)
    # Back up generated selection and existing shell/MIME settings too.
    for rel in map(Path, ['.local/state/desktop-theme/current.json', '.config/mimeapps.list', '.bashrc', '.bash_profile']):
        backup_path(home, rel, backup, records)
        src = backup/'files'/rel
        if src.exists(): shutil.copy2(src, home/rel)
    rc = home/'.bashrc'; text = rc.read_text() if rc.exists() else '[[ $- != *i* ]] && return\n'
    hook = '[ -f "$HOME/.config/hypr-desktop/bashrc" ] && . "$HOME/.config/hypr-desktop/bashrc"'
    if hook not in text: rc.write_text(text.rstrip()+'\n\n'+hook+'\n')
    profile = home/'.bash_profile'
    if not profile.exists(): profile.write_text('[[ -f ~/.bashrc ]] && . ~/.bashrc\n')
    config = home/'.config/hypr/hyprland.lua'; text = config.read_text()
    if a.portable: text = '\n'.join(line for line in text.split('\n') if "output = 'DP-3'" not in line)
    text = text.replace("kb_layout = 'se'", "kb_layout = '"+a.keyboard+"'")
    if a.with_steam:
        text = text.replace('    -- Steam autostart is enabled by the installer with --with-steam.', "    hl.exec_cmd('env GDK_DPI_SCALE=1.25 /usr/bin/steam -silent')")
        rel = Path('.local/share/applications/steam.desktop'); backup_path(home, rel, backup, records)
        (home/rel).write_text('[Desktop Entry]\nType=Application\nName=Steam\nExec=env GDK_DPI_SCALE=1.25 /usr/bin/steam %U\nIcon=steam\nTerminal=false\nCategories=Game;\nMimeType=x-scheme-handler/steam;x-scheme-handler/steamlink;\n')
    config.write_text(text)
    env = dict(os.environ, HOME=str(home), XDG_CONFIG_HOME=str(home/'.config'), XDG_DATA_HOME=str(home/'.local/share'), XDG_STATE_HOME=str(home/'.local/state'))
    run([home/'.local/bin/desktop-theme', 'apply', a.theme, '--no-reload'], env=env)
    if not a.configs_only:
        run(['Hyprland', '--verify-config', '-c', config], env=env)
        run(['update-desktop-database', home/'.local/share/applications'], env=env)
        run([home/'.local/bin/desktop-browser', 'set', 'firefox.desktop'], env=env)
        if a.with_steam:
            for mime in ['x-scheme-handler/steam','x-scheme-handler/steamlink']: run(['xdg-mime','default','steam.desktop',mime],env=env)
        # Do this in a temporary bus if installing from a TTY.
        for key, value in [('font-name','Adwaita Sans 11'), ('text-scaling-factor','1.0'), ('color-scheme','prefer-dark')]:
            run(['dbus-run-session','gsettings','set','org.gnome.desktop.interface',key,value],env=env)
        run(['systemctl','--user','enable','pipewire.socket','pipewire-pulse.socket','wireplumber.service'])
        command = ['sudo','python3',REPO/'scripts/system.py','--services']
        if a.gdm: command += ['--gdm']
        if a.autologin: command += ['--autologin',pwd.getpwuid(os.getuid()).pw_name]
        run(command)
        if a.sync_editor: run(['nvim','--headless','+Lazy! restore','+qa'],env=env)
    print('Installed. Log into Hyprland to start the desktop. No session was restarted.')
    print('Restore user configs with:', REPO/'install.sh', '--restore', backup)


if __name__ == '__main__':
    try: main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        print('Installation failed:', error, file=sys.stderr)
        sys.exit(1)
