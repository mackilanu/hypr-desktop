import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]
INSTALL = REPO/'install.sh'


class InstallTests(unittest.TestCase):
    def run_install(self, home, *extra):
        return subprocess.run([str(INSTALL), '--configs-only', '--target-home', str(home), *extra],
                              capture_output=True, text=True, check=True)

    def test_dry_run_has_no_writes(self):
        with tempfile.TemporaryDirectory() as d:
            target = Path(d)/'absent'
            result = self.run_install(target, '--dry-run')
            self.assertIn('no changes', result.stdout)
            self.assertFalse(target.exists())

    def test_install_reinstall_and_restore(self):
        with tempfile.TemporaryDirectory(prefix='desktop install ') as d:
            home = Path(d)
            original = home/'.config/hypr'
            original.mkdir(parents=True)
            (original/'personal.lua').write_text('personal configuration\n')
            (home/'.bashrc').write_text('export PERSONAL=kept\n')
            self.run_install(home, '--portable', '--keyboard', 'us', '--with-steam')
            backup = next((home/'.local/state/hypr-desktop/backups').iterdir())
            self.assertEqual((backup/'files/.config/hypr/personal.lua').read_text(), 'personal configuration\n')
            cfg = (home/'.config/hypr/hyprland.lua').read_text()
            self.assertNotIn("output = 'DP-3'", cfg)
            self.assertIn("kb_layout = 'us'", cfg)
            self.assertIn('GDK_DPI_SCALE=1.25', cfg)
            palette = json.loads((home/'.config/quickshell/mint/palette.json').read_text())
            self.assertEqual(palette['terminal'], '#060b1e')
            self.assertIn(str(home).replace(' ', '%20'), palette['wallpaper'])
            self.assertNotIn('/home/marcus', palette['wallpaper'])
            self.assertFalse((home/'.local/state/clipboard-history').exists())
            self.assertFalse(json.loads((home/'.config/quickshell/mint/dock/preferences.json').read_text())['enabled'])
            self.assertIn('GDK_DPI_SCALE', (home/'.local/share/applications/steam.desktop').read_text())
            self.run_install(home, '--portable', '--keyboard', 'us', '--with-steam')
            self.assertEqual((home/'.bashrc').read_text().count('.config/hypr-desktop/bashrc'), 2)
            subprocess.run([str(INSTALL),'--restore',str(backup)],check=True,capture_output=True,text=True)
            self.assertEqual((home/'.bashrc').read_text(), 'export PERSONAL=kept\n')
            self.assertEqual((original/'personal.lua').read_text(), 'personal configuration\n')
            self.assertFalse((original/'hyprland.lua').exists())
            self.assertFalse((home/'.local/share/applications/steam.desktop').exists())

    def test_rejects_unsafe_layout(self):
        result = subprocess.run([str(INSTALL),'--dry-run','--keyboard',"us'; os.execute('bad')"],capture_output=True)
        self.assertNotEqual(result.returncode,0)

    def test_rejects_parent_symlink_escape(self):
        with tempfile.TemporaryDirectory() as d:
            home=Path(d)/'home';outside=Path(d)/'outside'
            home.mkdir();outside.mkdir();(home/'.config').symlink_to(outside)
            result=subprocess.run([str(INSTALL),'--configs-only','--target-home',str(home)],capture_output=True,text=True)
            self.assertNotEqual(result.returncode,0)
            self.assertEqual(list(outside.iterdir()),[])

    def test_system_ini_preserves_other_values(self):
        spec=importlib.util.spec_from_file_location('system_setup',REPO/'scripts/system.py')
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'custom.conf';p.write_text('[daemon]\nWaylandEnable=true\n[security]\nDisallowTCP=true\n')
            module.update_ini(p,'daemon',{'AutomaticLogin':'demo'},Path(d)/'backups')
            self.assertIn('WaylandEnable=true',p.read_text())
            self.assertIn('DisallowTCP=true',p.read_text())
            self.assertIn('AutomaticLogin=demo',p.read_text())


if __name__ == '__main__': unittest.main()
