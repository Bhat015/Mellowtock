"""Exercise the preview on its dedicated emulator; --reset clears TEST progress."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import time
import xml.etree.ElementTree as ET

parser = argparse.ArgumentParser()
parser.add_argument('--serial', default='emulator-5554')
parser.add_argument('--reset', action='store_true')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
out = root / 'artifacts' / 'screenshots'
out.mkdir(parents=True, exist_ok=True)
package = 'com.pocketmayhem.pocket_mayhem'

def adb(*parts, binary=False):
    return subprocess.check_output(['adb', '-s', args.serial, *parts], text=not binary)

avd = adb('emu', 'avd', 'name')
if 'PocketMayhem_API34' not in avd:
    raise SystemExit('This test only runs on the dedicated PocketMayhem emulator.')
if args.reset:
    adb('shell', 'pm', 'clear', package)
adb('shell', 'am', 'force-stop', package)
adb('shell', 'am', 'start', '-n', f'{package}/.MainActivity')

def nodes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/pocket-mayhem-smoke.xml')
    return list(ET.fromstring(adb('shell', 'cat', '/sdcard/pocket-mayhem-smoke.xml')).iter('node'))

def find(label, timeout=20):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        for node in nodes():
            text = node.get('content-desc', '') or node.get('text', '')
            if text == label:
                return node
        time.sleep(.4)
    raise AssertionError(f'Missing accessibility label: {label}')

def tap(label):
    node = find(label)
    x1, y1, x2, y2 = map(int, re.findall(r'\d+', node.get('bounds')))
    adb('shell', 'input', 'tap', str((x1+x2)//2), str((y1+y2)//2))

def screenshot(name):
    (out / name).write_bytes(adb('exec-out', 'screencap', '-p', binary=True))

find('Let’s make a little mayhem')
screenshot('android-home.png')
tap('Let’s make a little mayhem')
find('Let it roll')
screenshot('android-puzzle.png')
tap('Let it roll')
find('Delightfully delivered!')
screenshot('android-delivery.png')
tap('Next puzzle')
find('The other way')
tap('Let it roll')
find('A little adjustment?')
tap('Tweak & try again')
find('Let it roll')
tap('Back to workshop')
find('Continue tinkering')
print(json.dumps({'passed': ['Android launch', 'tutorial physical delivery',
    'next puzzle', 'wrong layout fails', 'retry', 'progress retained'],
    'screenshots': str(out)}))
