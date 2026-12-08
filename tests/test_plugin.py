import json
import os
from pathlib import Path
import re
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
QML = (ROOT / 'BarWidget.qml').read_text()

class PluginTests(unittest.TestCase):
    def test_manifest_contract(self):
        m = json.loads((ROOT / 'manifest.json').read_text())
        self.assertEqual(m['schemaVersion'], 1)
        self.assertEqual(m['kinds'], ['bar-widget'])
        self.assertEqual(m['entryPoints']['barWidget'], 'BarWidget.qml')
        self.assertIn(f'moduleName: "{m["id"]}"', QML)
        self.assertFalse(m['barWidget']['allowMultiple'])
        self.assertIn(m['barWidget']['defaultSection'], ['left', 'center', 'right'])

    def test_orientation_layout(self):
        self.assertIn('text: root.vertical ? "✓✓" : "✓ Copied!"', QML)
        self.assertNotIn('horizontalMargin:', QML)
        self.assertIn('verticalPadding: root.vertical ? 3 : 6', QML)
        self.assertNotIn('textRotation:', QML)
        self.assertNotIn('fixedHeight:', QML)
        self.assertIn('implicitWidth: root.vertical || flash ? indicator.implicitWidth : 0', QML)
        self.assertIn('implicitHeight: !root.vertical || flash ? indicator.implicitHeight : 0', QML)

    def test_event_markers(self):
        command = json.loads(re.search(r'eventCommand: (".*")', QML).group(1))
        for state, expected in [('data', 'copy'), ('sensitive', 'copy'), ('nil', 'empty'), ('clear', 'empty'), ('unknown', 'empty'), (None, 'copy')]:
            with self.subTest(state=state):
                env = os.environ.copy()
                env.pop('CLIPBOARD_STATE', None)
                if state is not None:
                    env['CLIPBOARD_STATE'] = state
                result = subprocess.run(['sh', '-c', command], input=b'secret\x00\xff\n$(touch /tmp/should-not-exist)', capture_output=True, env=env, check=True)
                self.assertEqual(result.stdout, (expected + '\n').encode())
                self.assertEqual(result.stderr, b'')

if __name__ == '__main__':
    unittest.main()
