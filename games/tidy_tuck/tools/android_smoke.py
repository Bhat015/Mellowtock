#!/usr/bin/env python3
"""Play the first box of an installed Tidy Tuck build on a dedicated emulator.

Drives the real app through its accessibility tree (uiautomator) and real
touch drags. --reset clears ONLY Tidy Tuck's data on that emulator. It refuses
to run on a physical phone or on any emulator not named below.

    python3 tools/android_smoke.py --apk build/releases/ad-free/tidy-tuck-ad-free.apk --reset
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
parser.add_argument('--output-dir', type=Path)
args = parser.parse_args()


def adb(*parts, binary=False):
    return subprocess.check_output(['adb', '-s', args.serial, *parts], text=not binary)


if re.fullmatch(r'emulator-\d+', args.serial) is None:
    raise SystemExit('This test never resets or controls a physical phone.')
avd = adb('emu', 'avd', 'name').splitlines()[0].strip()
if avd not in DEDICATED:
    raise SystemExit(f'Refusing to run on {avd}: not a dedicated test emulator.')
api = int(adb('shell', 'getprop', 'ro.build.version.sdk').strip())
page_size = int(adb('shell', 'getconf', 'PAGE_SIZE').strip())
out = args.output_dir or ROOT / 'artifacts' / 'native-qa' / avd
out.mkdir(parents=True, exist_ok=True)
if args.apk:
    adb('install', '-r', str(args.apk))
if args.reset:
    adb('shell', 'pm', 'clear', PACKAGE)
level = next(l for l in json.loads((ROOT / 'assets/levels/campaign.json').read_text())['levels'] if l['id'] == 'kitchen-01')
shapes = json.loads((ROOT / 'tools/art/shapes.json').read_text())
NAMES = {'cookie': 'Cookie', 'peeler': 'Peeler', 'spatula': 'Spatula', 'spoon': 'Spoon', 'fork': 'Fork', 'egg': 'Egg'}


def orient(kind, rot):
    cells = [(x, y) for y, row in enumerate(shapes[kind]) for x, ch in enumerate(row) if ch == '#']
    for _ in range(rot):
        h = max(c[1] for c in cells) + 1
        cells = [(h - 1 - y, x) for x, y in cells]
    mx, my = min(c[0] for c in cells), min(c[1] for c in cells)
    cells = sorted((x - mx, y - my) for x, y in cells)
    return cells, max(c[0] for c in cells) + 1, max(c[1] for c in cells) + 1


def launch():
    adb('shell', 'am', 'start', '-n', f'{PACKAGE}/.MainActivity')


def nodes():
    adb('shell', 'uiautomator', 'dump', '/sdcard/tidy-tuck-smoke.xml')
    return list(ET.fromstring(adb('shell', 'cat', '/sdcard/tidy-tuck-smoke.xml')).iter('node'))


def bounds(node):
    x1, y1, x2, y2 = map(int, re.findall(r'\d+', node.get('bounds')))
    return x1, y1, x2, y2


def find_all(prefix, timeout=20):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        found = [n for n in nodes() if prefix in (n.get('content-desc', '') or n.get('text', ''))]
        if found:
            return found
        time.sleep(.4)
    raise AssertionError(f'Missing accessibility label: {prefix}')


def find(prefix, timeout=20):
    return find_all(prefix, timeout)[0]


def center(node):
    x1, y1, x2, y2 = bounds(node)
    return (x1 + x2) // 2, (y1 + y2) // 2


def tap(prefix):
    x, y = center(find(prefix))
    adb('shell', 'input', 'tap', str(x), str(y))


def screenshot(name):
    (out / name).write_bytes(adb('exec-out', 'screencap', '-p', binary=True))


def reading_order(ns):
    return sorted(ns, key=lambda n: (bounds(n)[1] // 40, bounds(n)[0]))


launch()
find('Start tidying')
screenshot('android-home.png')
tap('Start tidying')
find("Let's tidy")
screenshot('android-teach.png')
tap("Let's tidy")
box = find('The box, 3 by 3 squares, 9 empty')
bx1, by1, bx2, by2 = bounds(box)
cell = (bx2 - bx1) / 3
screenshot('android-puzzle.png')

rot = {p['id']: p.get('r', 0) for p in level['pieces']}
placed = set()
for index, (pid, x, y, r) in enumerate(level['solution']):
    piece = next(p for p in level['pieces'] if p['id'] == pid)
    name = NAMES[piece['kind']]
    same = [p['id'] for p in level['pieces'] if p['kind'] == piece['kind'] and p['id'] not in placed]
    k = same.index(pid)
    want = orient(piece['kind'], r)[0]
    turns = 0
    while orient(piece['kind'], rot[pid])[0] != want and turns < 4:
        node = reading_order(find_all(f'{name}, in the tray'))[k]
        cx, cy = center(node)
        adb('shell', 'input', 'tap', str(cx), str(cy))
        rot[pid] = (rot[pid] + 1) % 4
        turns += 1
        time.sleep(.6)
    _, w, h = orient(piece['kind'], rot[pid])
    node = reading_order(find_all(f'{name}, in the tray'))[k]
    sx, sy = center(node)
    tx = bx1 + (x + w / 2) * cell
    # Items float about 0.9 of a square above the finger so it never hides them.
    ty = by1 + (y + h / 2) * cell + .9 * cell
    adb('shell', 'input', 'swipe', str(sx), str(sy), str(int(tx)), str(int(ty)), '900')
    placed.add(pid)
    time.sleep(.9)
    if index == 1:
        screenshot('android-midway.png')
        find(f'{name}, in the box')
        # Background and resume keep the board.
        adb('shell', 'input', 'keyevent', 'KEYCODE_HOME')
        time.sleep(1)
        launch()
        find('The box, 3 by 3 squares,')
        # A real process restart restores the draft.
        adb('shell', 'am', 'force-stop', PACKAGE)
        launch()
        tap('Continue')
        restored = find('The box, 3 by 3 squares,')
        empty = int(re.search(r'(\d+) empty', restored.get('content-desc')).group(1))
        assert empty < 9, 'Draft was not restored after a process restart'

find('Next box', timeout=12)
time.sleep(1.5)
screenshot('android-tucked.png')
tap('Next box')
find('Box 2 of 20')
screenshot('android-next.png')
adb('shell', 'am', 'force-stop', PACKAGE)
launch()
find('Box 2')
report = {
    'package': PACKAGE, 'avd': avd, 'api': api, 'pageSize': page_size,
    'apk': str(args.apk) if args.apk else None,
    'passed': ['launch', 'teach card', 'tap to turn', 'touch drag with lift and snap',
               'background/resume', 'draft survives process restart', 'box finished',
               'next box', 'progress survives process restart'],
    'screenshots': str(out),
}
(out / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps(report))
