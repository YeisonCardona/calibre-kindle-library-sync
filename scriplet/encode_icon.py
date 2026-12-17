from base64 import b64encode
from pathlib import Path
import sys


script_dir = Path(__file__).resolve().parent
icon_path = script_dir / "icon.png"
base64_path = script_dir / "icon.base64"
scriptlet_path = script_dir / "calibre_kindle_metadata_sync.sh"

if not icon_path.is_file():
    sys.exit(f"Icon file not found: {icon_path}")
if not scriptlet_path.is_file():
    sys.exit(f"Scriptlet not found: {scriptlet_path}")

lines = scriptlet_path.read_bytes().splitlines(keepends=True)
icon_lines = [i for i, line in enumerate(lines) if line.startswith(b"# Icon:")]
if len(icon_lines) != 1:
    sys.exit(f"Expected one '# Icon:' line in {scriptlet_path}; found {len(icon_lines)}.")

index = icon_lines[0]
newline = b"\r\n" if lines[index].endswith(b"\r\n") else b"\n"
encoded_icon = b64encode(icon_path.read_bytes())
base64_path.write_bytes(encoded_icon)
lines[index] = b"# Icon: data:image/png;base64," + encoded_icon + newline
scriptlet_path.write_bytes(b"".join(lines))

print(f"Wrote {base64_path}")
print(f"Updated the icon in {scriptlet_path}")
