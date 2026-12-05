#!/usr/bin/env bash
set -eu
exec python3 - "${1:?Usage: j704-scrub.sh DIRECTORY}" <<'PY'
from pathlib import Path
import re
import sys

directory = Path(sys.argv[1]).resolve(strict=True)
if not directory.is_dir():
    raise SystemExit("Expected an evidence directory")

rules = (
    (r"(?i)\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b", "<uuid-redacted>"),
    (r"(?i)(?<![0-9a-f])(?:[0-9a-f]{2}:){5}[0-9a-f]{2}(?![0-9a-f])", "<mac-redacted>"),
    (r"(?i)(?<![\w.])(?:10\.\d{1,3}|192\.168|172\.(?:1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}\b", "<private-ip-redacted>"),
    (r"(?im)^([ \t]*(?:sn|serial(?:[ \t]*number)?|ecid|udid|uniquedeviceid|"
     r"wi-fi[ \t]*address|wifiaddress|bluetoothaddress|devicename|ssid|"
     r"device[ \t]+uuid)[ \t]*[:=][ \t]*)(?![ \t<])[^\n]+", r"\1<device-id-redacted>"),
    (r"(?im)^([ \t]*(?:GENERAL\.CONNECTION|CONNECTED TO|SSID)[ \t]*:[ \t]*)(?![ \t<])[^\n]+", r"\1<network-redacted>"),
    (r"(?i)\bCU_[0-9A-Z_]+\b", "<ssid-redacted>"),
    (r"(?m)^(\s*/dev/nvme\d+n\d+(?:p\d+)?[ \t]+)(?!<)([A-Z0-9]{8,})(?=[ \t]+)", r"\1<ssd-serial-redacted>"),
    (r"(?m)^([ \t]*(?:wld|wlan)\d+[ \t]+wifi[ \t]+connected[ \t]+)(?![ \t<])[^\n]+", r"\1<connection-redacted>"),
    (r"/home/(?!<)[a-zA-Z0-9_.-]+(?=/|\s|$)", "/home/<user-redacted>"),
    (r"(?m)(\bfprintd-list[ \t]+)(?![<$])[a-zA-Z0-9_.-]+", r"\1<user-redacted>"),
)

changed = 0
for path in directory.rglob("*"):
    if path.is_symlink() or not path.is_file() or path.suffix not in {".txt", ".log", ".conf", ".md"}:
        continue
    if ".git" in path.relative_to(directory).parts:
        continue
    old = path.read_text(encoding="utf-8", errors="surrogateescape")
    new = old
    for pattern, replacement in rules:
        new = re.sub(pattern, replacement, new)
    if new != old:
        path.write_text(new, encoding="utf-8", errors="surrogateescape")
        changed += 1
print(f"Redacted {changed} text files. Review screenshots and other binary files separately.")
PY
