#!/usr/bin/env python3
"""Exercise the opt-in rewarded hint on an AD-TEST build (Google sample ads only).

Uses all three starting hints on the first box, opens the out-of-hints sheet,
watches the sample rewarded video and checks that exactly two hints arrive.
Runs only on a dedicated emulator; --reset clears only Tidy Tuck's data.

    python3 tools/android_ad_smoke.py --apk build/releases/ad-test/tidy-tuck-ad-test.apk --reset
"""
import argparse
import json
import re
import subprocess
import time
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = 'com.mellowtock.games.tidytuck'
DEDICATED = {'PocketMayhem_API34', 'PocketMayhem_API36_16K', 'TidyTuck_API36'}

parser = argparse.ArgumentParser()
parser.add_argument('--serial', default='emulator-5554')
parser.add_argument('--apk', type=Path)
parser.add_argument('--reset', action='store_true')
args = parser.parse_args()


def adb(*parts, binary=False):
    return subprocess.check_output(['adb', '-s', args.serial, *parts], text=not binary)


if re.fullmatch(r'emulator-\d+', args.serial) is None:
    raise SystemExit('This test never controls a physical phone.')
avd = adb('emu', 'avd', 'name').splitlines()[0].strip()
if avd not in DEDICATED:
    raise SystemExit(f'Refusing to run on {avd}: not a dedicated test emulator.')
out = ROOT / 'artifacts' / 'native-qa' / f'{avd}-ad-test'
out.mkdir(parents=True, exist_ok=True)
if args.apk:
    adb('install', '-r', str(args.apk))
if args.reset:
    adb('shell', 'pm', 'clear', PACKAGE)


def nodes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/tidy-tuck-ads.xml')
    return list(ET.fromstring(adb('shell', 'cat', '/sdcard/tidy-tuck-ads.xml')).iter('node'))


def label(n):
    return n.get('content-desc', '') or n.get('text', '')


def find(text, timeout=25):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        for n in nodes():
            if text in label(n):
                return n
        time.sleep(.5)
    raise AssertionError(f'Missing: {text}')


def tap_node(n):
    x1, y1, x2, y2 = map(int, re.findall(r'\d+', n.get('bounds')))
    adb('shell', 'input', 'tap', str((x1 + x2) // 2), str((y1 + y2) // 2))


def tap(text, timeout=25):
    tap_node(find(text, timeout))


def shot(name):
    (out / name).write_bytes(adb('exec-out', 'screencap', '-p', binary=True))


adb('shell', 'am', 'start', '-n', f'{PACKAGE}/.MainActivity')
tap('Start tidying')
tap("Let's tidy")
for left in (3, 2, 1):
    tap(f'Hint, {left} left')
    tap('here')  # "Put the <item> here": the hint's tap-to-place target
    time.sleep(1)
tap('Hint, 0 left')
find('Out of hints for now')
ready = find('Watch an ad for 2 hints', timeout=40)
shot('ad-offer.png')
tap_node(ready)
time.sleep(6)
shot('ad-showing.png')
# Let the sample video run to the end so the reward is genuinely earned;
# closing early must (and does) grant nothing.
time.sleep(34)
shot('ad-end.png')


def ad_in_front():
    activities = adb('shell', 'dumpsys', 'activity', 'activities')
    resumed = [l for l in activities.splitlines() if 'ResumedActivity' in l]
    return any('AdActivity' in l for l in resumed)


# Close the finished sample ad (its close control, else the system Back key).
deadline = time.monotonic() + 40
while ad_in_front() and time.monotonic() < deadline:
    closer = next((n for n in nodes() if label(n).lower() in {'close', 'close ad', 'skip ad'}), None)
    if closer is not None:
        tap_node(closer)
    else:
        adb('shell', 'input', 'keyevent', 'KEYCODE_BACK')
    time.sleep(2)
find('Hint, 2 left', timeout=20)
shot('ad-rewarded.png')
report = {'avd': avd, 'passed': ['three hints used', 'out-of-hints sheet', 'sample rewarded ad offered',
                                 'ad shown', 'two hints granted after reward']}
(out / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps(report))
