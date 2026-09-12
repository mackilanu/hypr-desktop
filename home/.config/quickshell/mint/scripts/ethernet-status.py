#!/usr/bin/env python3
"""Read Ethernet status without changing networking or exposing saved secrets."""
import json, os, subprocess
from pathlib import Path

def nm(*args):
    return subprocess.run(['nmcli', '-t', '-e', 'no', *args], env=dict(os.environ, LC_ALL='C'), capture_output=True, text=True, timeout=8)

try:
    result = nm('-f', 'GENERAL.DEVICE,GENERAL.TYPE,GENERAL.STATE,GENERAL.CONNECTION,GENERAL.HWADDR,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,IP6.ADDRESS,WIRED-PROPERTIES.CARRIER', 'device', 'show')
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or 'NetworkManager is unavailable')
    blocks = []
    current = None
    for line in result.stdout.splitlines():
        key, sep, value = line.partition(':')
        if not sep:
            continue
        if key == 'GENERAL.DEVICE':
            current = {}
            blocks.append(current)
        if current is not None:
            current.setdefault(key.split('[')[0], []).append(value)
    devices = []
    for block in blocks:
        def get(key, default=''):
            return ', '.join(block.get(key, [default]))
        if get('GENERAL.TYPE') != 'ethernet':
            continue
        name = get('GENERAL.DEVICE')
        speed = ''
        try:
            raw = int((Path('/sys/class/net') / name / 'speed').read_text())
            if raw > 0: speed = f'{raw / 1000:g} Gbps' if raw >= 1000 else f'{raw} Mbps'
        except (OSError, ValueError):
            pass
        state = get('GENERAL.STATE')
        devices.append(dict(name=name, connected=state.startswith('100 '), state=state.partition('(')[2].rstrip(')') or state,
                            connection=get('GENERAL.CONNECTION'), mac=get('GENERAL.HWADDR'),
                            ipv4=get('IP4.ADDRESS'), ipv6=get('IP6.ADDRESS'), gateway=get('IP4.GATEWAY'), dns=get('IP4.DNS'),
                            carrier=get('WIRED-PROPERTIES.CARRIER') == 'on', speed=speed))
    status = nm('-f', 'CONNECTIVITY', 'general')
    print(json.dumps(dict(devices=devices, connectivity=status.stdout.strip() if status.returncode == 0 else 'unknown', error='')))
except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
    print(json.dumps(dict(devices=[], connectivity='unknown', error=str(error))))
