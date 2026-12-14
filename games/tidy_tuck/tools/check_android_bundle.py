#!/usr/bin/env python3
"""Check release ZIP and every packaged ELF LOAD alignment (16 KiB)."""
import argparse
from pathlib import Path
import struct
import re
import subprocess
import zipfile

UPLOAD_CERT_SHA256 = 'f5923820c8e5d6b7cc60b1a9b6a5777bfd6db6ec45d7892c6da3c61ea0649eab'

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('bundle', type=Path)
parser.add_argument('--apk', type=Path)
args = parser.parse_args()
errors = []
count = 0
with zipfile.ZipFile(args.bundle) as archive:
    if archive.testzip():
        errors.append('Corrupt ZIP entry')
    if not any(name.endswith('.RSA') and name.startswith('META-INF/') for name in archive.namelist()):
        errors.append('Bundle has no RSA signature')
    for name in archive.namelist():
        if not name.endswith('.so'):
            continue
        data = archive.read(name)
        if data[:4] != b'\x7fELF':
            errors.append(f'{name}: invalid ELF')
            continue
        bits, endian = data[4], '<' if data[5] == 1 else '>'
        if bits == 2:
            offset = struct.unpack_from(endian + 'Q', data, 32)[0]
            size, number = struct.unpack_from(endian + 'HH', data, 54)
            align_offset, align_type = 48, 'Q'
        else:
            offset = struct.unpack_from(endian + 'I', data, 28)[0]
            size, number = struct.unpack_from(endian + 'HH', data, 42)
            align_offset, align_type = 28, 'I'
        for index in range(number):
            start = offset + index * size
            if struct.unpack_from(endian + 'I', data, start)[0] != 1:
                continue
            alignment = struct.unpack_from(endian + align_type, data, start + align_offset)[0]
            # Android's16KiB device requirement concerns the64-bitABIs.
            if bits == 2 and alignment < 16384:
                errors.append(f'{name}: LOAD alignment is {alignment}')
        count += 1
if not count:
    errors.append('No native libraries found')
result = subprocess.run(['jarsigner', '-J-Duser.language=en', '-verify', str(args.bundle)], capture_output=True, text=True)
if result.returncode or 'jar verified' not in result.stdout:
    errors.append('JAR signature verification failed')
cert = subprocess.run(['keytool', '-J-Duser.language=en', '-printcert', '-jarfile', str(args.bundle)],
                      capture_output=True, text=True)
fingerprints = re.findall(r'^\s*SHA256:\s*([\dA-Fa-f:]+)\s*$', cert.stdout, re.MULTILINE)
if cert.returncode or [f.replace(':', '').lower() for f in fingerprints] != [UPLOAD_CERT_SHA256]:
    errors.append('AAB signer does not match this game’s established upload certificate')
if args.apk:
    root = Path(__file__).resolve().parents[1]
    local = dict(line.split('=', 1) for line in (root / 'android/local.properties').read_text().splitlines() if '=' in line)
    sdk = Path(local['sdk.dir'].replace('\\:', ':').replace('\\\\', '\\'))
    candidates = [p.parent for p in (sdk / 'build-tools').glob('*/zipalign')]
    if not candidates:
        errors.append('No Android build-tools zipalign available')
    else:
        build_tools = max(candidates, key=lambda p: tuple(map(int, re.findall(r'\d+', p.name))))
        checks = [([str(build_tools / 'zipalign'), '-c', '-P', '16', '4', str(args.apk)], 'APK ZIP alignment'),
                  ([str(build_tools / 'apksigner'), 'verify', '--print-certs', str(args.apk)], 'APK signature')]
        for command, label in checks:
            checked = subprocess.run(command, capture_output=True, text=True)
            if checked.returncode:
                errors.append(f'{label} failed')
            elif label == 'APK signature' and re.findall(
                    r'^Signer #\d+ certificate SHA-256 digest: ([\da-f]+)$',
                    checked.stdout, re.MULTILINE) != [UPLOAD_CERT_SHA256]:
                errors.append('APK signer does not match this game’s established upload certificate')
            else:
                print(f'{label} verified')
if errors:
    raise SystemExit('\n'.join(errors))
print(f'Bundle signature and {count} native libraries checked; 64-bit ELF LOAD alignment is at least 16 KiB.')
print('Actual device execution remains a separate check.')
