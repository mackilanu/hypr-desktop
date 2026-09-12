#!/usr/bin/env python3
"""Read-only checks for the distributable snapshot."""
import ast
import json
from pathlib import Path
import subprocess

root=Path(__file__).resolve().parents[1]
count=0
for path in (root/'home').rglob('*'):
    if not path.is_file(): continue
    assert '.before-' not in path.name and '.bak-' not in path.name, path
    if path.suffix in ('.webp','.qsb'): continue
    text=path.read_text()
    assert '/home/marcus' not in text, path
    if path.suffix=='.json': json.loads(text)
    if path.suffix=='.py' or text.startswith('#!/usr/bin/env python3'): ast.parse(text,filename=str(path))
    count+=1
for path in (root/'scripts').glob('*.py'): ast.parse(path.read_text(),filename=str(path))
subprocess.run(['bash','-n',str(root/'install.sh')],check=True)
print(f'Checked {count} text/config files; no source-machine home paths or old backups.')
