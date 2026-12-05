#!/bin/bash
# Scrub personal identifiers out of collected evidence before publishing.
# Usage: ./scrub.sh <dir>
set -e
D=${1:?dir}
cd "$D"

find . -type f \( -name '*.txt' -o -name '*.log' -o -name '*.conf' \) -print0 |
while IFS= read -r -d '' f; do
  sed -i -E \
    -e 's/0521e1220ae9a02e/<nvme-serial-redacted>/g' \
    -e 's/\b([0-9a-f]{2}:){5}[0-9a-f]{2}\b/<mac-redacted>/g' \
    -e 's/CU_[A-Za-z0-9_]+/<ssid-redacted>/g' \
    -e 's/192\.168\.[0-9]+\.[0-9]+/192.168.x.x/g' \
    -e 's/eca9d217-a4eb-4f08-ae03-481981008eaa/<root-uuid-redacted>/g' \
    -e 's/(sn *: *)<mac-redacted>/\1<nvme-serial-redacted>/g' \
    "$f"
done

# bluetoothctl device lines: keep the class, drop the address
find . -type f -name '*.txt' -print0 | while IFS= read -r -d '' f; do
  sed -i -E 's/^Device ([0-9A-F]{2}:){5}[0-9A-F]{2} /Device <bt-mac-redacted> /' "$f"
done

echo "scrubbed: $(grep -rIl 'redacted' . | wc -l) files touched"
