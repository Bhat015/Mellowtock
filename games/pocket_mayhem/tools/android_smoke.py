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
parser.add_argument('--expect-api', type=int)
parser.add_argument('--expect-page-size', type=int, choices=[4096, 16384])
parser.add_argument('--output-dir', type=Path, help='Separate evidence directory for this exact build.')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
package = 'com.mellowtock.games.pocketmayhem'

def adb(*parts, binary=False):
    return subprocess.check_output(['adb', '-s', args.serial, *parts], text=not binary)

if re.fullmatch(r'emulator-\d+', args.serial) is None:
    raise SystemExit('This test never resets or controls a physical phone.')
avd = adb('emu', 'avd', 'name').splitlines()[0].strip()
if avd not in {'PocketMayhem_API34', 'PocketMayhem_API36_16K'}:
    raise SystemExit('This test only runs on an explicitly named dedicated PocketMayhem emulator.')
api = int(adb('shell', 'getprop', 'ro.build.version.sdk').strip())
page_size = int(adb('shell', 'getconf', 'PAGE_SIZE').strip())
if args.expect_api is not None and api != args.expect_api:
    raise SystemExit(f'Expected API {args.expect_api}, got {api}.')
if args.expect_page_size is not None and page_size != args.expect_page_size:
    raise SystemExit(f'Expected page size {args.expect_page_size}, got {page_size}.')
out = args.output_dir or root / 'artifacts' / 'native-qa' / avd
out.mkdir(parents=True, exist_ok=True)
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
# Native app background/resume must preserve the planning screen.
adb('shell', 'input', 'keyevent', 'KEYCODE_HOME')
adb('shell', 'am', 'start', '-n', f'{package}/.MainActivity')
# A backgrounded board deliberately stays paused until the player resumes.
find('A little breather')
tap('Keep tinkering')
find('Let it roll')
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
# Verify the successful delivery survived an actual process restart.
adb('shell', 'am', 'force-stop', package)
adb('shell', 'am', 'start', '-n', f'{package}/.MainActivity')
find('Continue tinkering')
tap('Continue tinkering')
find('The other way')
report = {'package': package, 'avd': avd, 'api': api, 'pageSize': page_size,
    'passed': ['Android launch', 'planning background/resume', 'tutorial physical delivery',
    'next puzzle', 'wrong layout fails', 'retry', 'progress survives process restart'],
    'screenshots': str(out)}
(out / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps(report))
