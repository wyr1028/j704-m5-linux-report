#!/bin/bash
# sleep-test.sh: measure one s2idle cycle on this Mac.
#
# What it does:
#   1. records the wall clock, battery charge and battery current
#   2. suspends to idle (s2idle) and asks the RTC to wake it after N seconds
#   3. on resume, prints how long it slept, how much charge was lost, the
#      estimated drain per hour, and whether the kernel logged any failure
#
# Usage:
#   ./sleep-test.sh              # 120 s
#   ./sleep-test.sh 300          # 5 minutes
#   ./sleep-test.sh 120 2        # 2 s of margin after wake for the kernel to settle
#
# Notes:
#   - The screen locks; unlock with the password or the enrolled fingerprint.
#   - If it does not come back, hold the power button ~10 s and boot again
#     (the default entry is the working one).
#   - Only s2idle exists on this kernel: /sys/power/mem_sleep shows [s2idle]
#     and nothing else, so "deep sleep" (SoC powered off) cannot be tested here.
set -u
SECS=${1:-120}
SETTLE=${2:-3}
BAT=/sys/class/power_supply/macsmc-battery

cap() { cat "$BAT/capacity" 2>/dev/null; }
chg() { cat "$BAT/charge_now" 2>/dev/null; }
cur() { cat "$BAT/current_now" 2>/dev/null; }
sp()  { cat /sys/power/mem_sleep 2>/dev/null; }

echo "sleep state : $(sp)"
echo "before      : $(date -Is)  charge=$(cap)%  current=$(cur)uA  charge_now=$(chg)uAh"

c0=$(chg); p0=$(cap); t0=$(date +%s)

# -m mem = s2idle here, -s seconds = RTC wake
if ! sudo rtcwake -m mem -s "$SECS"; then
    echo "rtcwake failed; trying plain suspend"
    sudo systemctl suspend
fi
sleep "$SETTLE"

t1=$(date +%s); c1=$(chg); p1=$(cap)
dt=$((t1 - t0))
dc=$((c0 - c1))

echo "after       : $(date -Is)  charge=$(p1)%  charge_now=$(c1)uAh"
echo "slept       : ${dt}s (asked for ${SECS}s)"
echo "charge lost : ${dc}uAh over ${dt}s"

python3 - "$dt" "$dc" "$p0" "$p1" <<'PY'
import sys
dt, dc, p0, p1 = (float(x) for x in sys.argv[1:5])
if dt > 0 and dc > 0:
    per_h = dc / dt * 3600
    print(f"drain       : {per_h/1000:.2f} mAh/h   (~{per_h/1000/4.2:.2f} %/h on a 72.4 Wh pack)")
else:
    print("drain       : charge_now did not change; the SMC may not update it while asleep")
print(f"capacity    : {p0:.0f}% -> {p1:.0f}%")
PY

echo "--- kernel suspend stats ---"
for f in success fail last_failed_dev last_failed_errno last_failed_step; do
    [ -e "/sys/power/suspend_stats/$f" ] && echo "  $f=$(cat /sys/power/suspend_stats/$f)"
done

echo "--- last suspend/resume lines ---"
journalctl -k -b -o cat 2>/dev/null | grep -E 'PM: suspend (entry|exit)|s2idle|PM: resume|apple.*(rtc|s2r)' | tail -8

echo "--- errors since boot ---"
journalctl -b -p err -o cat 2>/dev/null | tail -5
