# J704 ff41 deep sleep: RTC alarm wake works (2026-12-06)

MacBook Pro 14-inch M5 (`apple,j704`, T8142), Aura stage 2 b19. Kernel `7.3.0-j704-s2rtest` (built from `main ff4104ce635` plus linux#3791). The J704 DTB carried three things on top of that base:

- linux#3791's sleep nodes (`sleep-controller@380700000`, `apple,sleep-late-notice`);
- the already-merged linux#4549 MTP child nodes (`actuator`, `tp-accel`);
- linux#4365's J704 PMU RTC wiring (`nub-spmi0` interrupt controller plus `pmu_rtc` under `pmic@e`), which merged after my source snapshot, applied verbatim from its merged diff.

With that DTB, `rtc0` is finally alarm-capable and the earlier blocker is gone:

```text
rtc0 name=apple-pmu-rtc 388714000.spmi:pmic@e:rtc  wakealarm=yes  wakeup=enabled
rtc1 name=macsmc-rtc macsmc-rtc                      wakealarm=no   wakeup=none
$ cat /sys/power/mem_sleep
s2idle [deep]
```

## Runs

Both used `rtcwake -d rtc0 -m mem -s <seconds>` from a root shell, with the owner present. `suspend_stats` started at success 5/fail 0 in this boot.

| alarm | `rtcwake` wake time (UTC) | returned (local +08) | `suspend_stats` success | wake source |
|---|---|---|---|---|
| 8 s | 06:05:28 | 14:05:28 | 5 -> 6 | `NUB.SPMI0.SW3` |
| 15 s | 06:06:25 | 14:06:25 | 6 -> 7 | `NUB.SPMI0.SW3` |

Both returned in the same wall-clock second as the alarm. Selected kernel lines from the 15 s run:

```text
PM: suspend entry (deep)
apple-sleep 380700000.sleep-controller: 10 coprocessors up and stopped
apple-sleep: T8142 PMU alarm after the timer: 0 (counter 17607233, compare 17607249)
apple-sleep 380700000.sleep-controller: back from sleep, boot object resumes 6 -> 7
apple-sleep 380700000.sleep-controller: wake source: NUB.SPMI0.SW3
apple-sleep 380700000.sleep-controller: PS write-disable PMP (ps+0x17ff8 bit 17): 0x231000 at the entry (cleared), 0x231000 after the wake
apple-sleep 380700000.sleep-controller: the radio's PCIe link trained again after the wake
PM: suspend exit
```

`failed_*` counters stayed 0, no PMP or MTP crash appeared, and both displays, Wi-Fi and Bluetooth were back after each resume. The `apple_spmi` RTC IRQ count stayed 0 throughout: the alarm is handled inside the PMU while the SoC sleeps and surfaces as a PMU SPMI wake (`NUB.SPMI0.SW3`), so the Linux RTC interrupt is not the observable for an alarm wake.

## Earlier attempts in the same boot

Two earlier `rtcwake -m mem` attempts (30 s and 45 s) woke **before** the alarm with `wake source: MTP.DOCK.CHANNELS.AP0.IRQ`, once about 19 s after entry and once about 15 s after entry, while the owner was still at the keyboard. Disabling that device's `power/wakeup`, unbinding `hid-apple-mtp-haptic`, and clearing the alarm did not remove that wake source. When the machine was left untouched for the two runs above, both returned exactly on the alarm instead.

So: RTC alarm wake from deep suspend is verified on this tree; an MTP dock-channel wake can pre-empt it when the pad is in use, which is worth its own look if it also happens on an idle machine.

## Reproduce

```bash
# pick the alarm-capable RTC (rtc0 here) and wake 15 s after suspending
rtcwake -d rtc0 -m mem -s 15

# before/after state that matters
cat /sys/power/mem_sleep
cat /sys/power/suspend_stats/success /sys/power/suspend_stats/fail
dmesg | grep -E 'suspend entry|wake source|boot object|suspend exit'
```

Both runs in the table used exactly that command; the full logs are in this repository's `evidence/` tree.
