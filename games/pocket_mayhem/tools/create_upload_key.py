#!/usr/bin/env python3
"""Create a private upload key once. Never overwrite or print secret material."""
import os
from pathlib import Path
import secrets
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
location = Path.home() / '.mellowtock' / 'signing'
key = location / 'pocket-mayhem-upload.jks'
password_file = location / 'pocket-mayhem-upload.password'
properties = ROOT / 'android/key.properties'
if any(path.exists() for path in (key, password_file, properties)):
    raise SystemExit('Signing material already exists. Reuse and back up it; nothing was overwritten.')
location.mkdir(mode=0o700, parents=True, exist_ok=True)
os.chmod(location, 0o700)
keytool = shutil.which('keytool')
if not keytool:
    raise SystemExit('Install a JDK with keytool before creating the upload key.')
password = secrets.token_urlsafe(36)
env = dict(os.environ, POCKET_UPLOAD_PASSWORD=password)
subprocess.run([keytool, '-genkeypair', '-keystore', str(key), '-storetype', 'JKS',
                '-alias', 'pocket-mayhem-upload', '-keyalg', 'RSA', '-keysize', '4096',
                '-validity', '10000', '-storepass:env', 'POCKET_UPLOAD_PASSWORD',
                '-keypass:env', 'POCKET_UPLOAD_PASSWORD',
                '-dname', 'CN=Pocket Mayhem Upload, OU=Mellowtock Games, C=IN'], env=env, check=True)
os.chmod(key, 0o600)
# Open with restrictive permissions from creation; respect an existing file race.
for path, content in [(password_file, password + '\n'), (properties,
    f'storeFile={key}\nstorePassword={password}\nkeyAlias=pocket-mayhem-upload\nkeyPassword={password}\n')]:
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, 'w') as out:
        out.write(content)
print('Created the private upload key and local signing configuration.')
print(f'Back up this private directory securely: {location}')
print('No password or keystore is stored in Git.')
