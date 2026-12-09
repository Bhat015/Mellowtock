"""Create checkout-local Android SDK properties without changing global tools."""

import os
from pathlib import Path
import shutil
import re


def main():
    root = Path(__file__).resolve().parents[1]
    flutter_command = shutil.which("flutter")
    explicit_flutter = os.environ.get("POCKET_MAYHEM_FLUTTER_ROOT")
    if explicit_flutter:
        flutter = Path(explicit_flutter).expanduser().resolve()
    elif flutter_command:
        flutter = Path(flutter_command).resolve().parents[1]
    else:
        raise SystemExit("Put Flutter on PATH or set POCKET_MAYHEM_FLUTTER_ROOT.")
    if not (flutter / "packages/flutter_tools/gradle").is_dir():
        raise SystemExit("Set POCKET_MAYHEM_FLUTTER_ROOT to the Flutter SDK directory.")

    explicit_android = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    candidates = ([Path(explicit_android).expanduser()] if explicit_android else [
        Path.home() / "Library/Android/sdk",
        Path.home() / "Android/Sdk",
    ])
    android = next((path.resolve() for path in candidates if (path / "platform-tools").is_dir()), None)
    if android is None:
        raise SystemExit("Set ANDROID_HOME to your installed Android SDK directory.")

    target = root / "android/local.properties"
    existing = target.read_text().splitlines() if target.exists() else []
    lines = [line for line in existing if line.split("=", 1)[0].strip() not in {"sdk.dir", "flutter.sdk", "flutter.versionName", "flutter.versionCode"}]
    # Java Properties uses backslashes for escapes, including on Windows.
    def escaped(path):
        return str(path).replace("\\", "\\\\").replace(":", "\\:")
    version = re.search(r"^version:\s*([^\s+]+)\+(\d+)\s*$", (root / "pubspec.yaml").read_text(), re.MULTILINE)
    if version is None:
        raise SystemExit("pubspec.yaml needs a version name and numeric +build number.")
    lines.extend([f"sdk.dir={escaped(android)}", f"flutter.sdk={escaped(flutter)}",
                  f"flutter.versionName={version[1]}", f"flutter.versionCode={version[2]}"])
    target.write_text("\n".join(lines) + "\n")
    print("Configured ignored android/local.properties for this checkout.")


if __name__ == "__main__":
    main()
