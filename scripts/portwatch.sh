#!/bin/bash
# portwatch.sh: watch the three USB-C ports while someone moves a cable.
#
# On J704 each port drives its own dwc3 controller, and the xHCI host is
# registered only while a partner with a data role is attached, so watching the
# controllers is a reliable way to see which port is in use:
#
#   typec port0 -> usb@40a280000  (USB-C Left-rear, next to MagSafe)
#   typec port1 -> usb@402280000  (USB-C Left-front, next to the headphone jack)
#   typec port2 -> usb@41a280000  (USB-C Right)
#
# Run it detached so a terminal hiccup does not kill the sampler:
#   setsid nohup ./portwatch.sh </dev/null >/dev/null 2>&1 &
# Then read the log with:
#   ./portwatch.sh --summarise /tmp/portwatch.log
#
# Sampling is 1 Hz for 15 minutes.

LOG=${PORTWATCH_LOG:-/tmp/portwatch.log}

if [ "$1" = "--summarise" ]; then
    FILE=${2:-$LOG}
    python3 - "$FILE" <<'PY'
import re, sys
rows = []
for line in open(sys.argv[1]):
    m = re.match(r'(\S+)\s+40a280000\.usbp0=(\d)\s+402280000\.usbp1=(\d)\s+41a280000\.usbp2=(\d)'
                 r'\s+iphone_host=(\S+)\s+batt=(\S+)\s+cur=(\S+)', line.strip())
    if m:
        rows.append(m.groups())
if not rows:
    sys.exit("no samples")
print("samples:", len(rows), rows[0][0], "->", rows[-1][0])
prev = None
segs = []
for r in rows:
    sig = (r[1], r[2], r[3], r[4], r[5])
    if sig != prev:
        if prev:
            segs.append((start, last, prev))
        prev, start = sig, r[0]
    last = r[0]
if prev:
    segs.append((start, last, prev))
for a, b, s in segs:
    print(f"{a} -> {b}   p0={s[0]} p1={s[1]} p2={s[2]}   device_on={s[3]}   batt={s[4]}")
PY
    exit 0
fi

: > "$LOG"
end=$((SECONDS + 900))
while [ $SECONDS -lt $end ]; do
    ts=$(date +%H:%M:%S)
    line="$ts"
    for c in 40a280000.usb 402280000.usb 41a280000.usb; do
        hosts=$(ls -d /sys/bus/platform/devices/$c/xhci-hcd.*/usb* 2>/dev/null | wc -l)
        case $c in
            40a280000.usb) tag=p0 ;;
            402280000.usb) tag=p1 ;;
            *)             tag=p2 ;;
        esac
        line="$line  ${c}${tag}=${hosts}"
    done
    host=$(readlink -f /sys/bus/usb/devices/1-1 2>/dev/null | grep -oE '[0-9a-f]{9}\.usb')
    if [ -z "$host" ]; then
        if lsusb 2>/dev/null | grep -q '05ac:12a8'; then host="other-controller"; else host=none; fi
    fi
    line="$line  iphone_host=${host}"
    line="$line  batt=$(cat /sys/class/power_supply/macsmc-battery/status 2>/dev/null)"
    line="$line cur=$(cat /sys/class/power_supply/macsmc-battery/current_now 2>/dev/null)"
    printf '%s\n' "$line" >> "$LOG"
    sleep 1
done
