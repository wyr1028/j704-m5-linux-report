# J704 ff41 deep sleep: one manual power-button wake (2026-12-06)

MacBook Pro 14-inch M5 (`apple,j704`, T8142), Aura stage 2 b19. Kernel `7.3.0-j704-s2rtest` was built from `main ff4104ce635` plus linux#3791. The matching J704 DTB also carried the two already-merged linux#4549 MTP child nodes (`actuator`, `tp-accel`). It was booted through a one-shot Aura stage 2; the Limine default was restored to the official UKI after Linux started.

The boot reached the desktop with `s2idle [deep]`, MTP and SEP running, and zero failed systemd units. I then attempted `rtcwake -m mem -s 90`, but it **did not suspend**: `rtc0` is `macsmc-rtc` and has neither a wakeup control nor `wakealarm`; `rtcwake` exited with `/dev/rtc0 not enabled for wakeup events`. Suspend counters remained success 0, fail 0.

With the owner at the Mac, a separate test wrote `mem` to `/sys/power/state` while `[deep]` was selected. The owner short-pressed the power button to wake it. The run began at 13:07:51 and returned at 13:08:56 local time (about 65 seconds). Selected kernel evidence:

```text
PM: suspend entry (deep)
apple-sleep 380700000.sleep-controller: 10 coprocessors up and stopped
apple-sleep 380700000.sleep-controller: back from sleep, boot object resumes 0 -> 1
apple-sleep 380700000.sleep-controller: wake source: SMC.OutboxNotEmpty
apple-sleep 380700000.sleep-controller: the radio's PCIe link trained again after the wake
PM: suspend exit
```

`/sys/power/suspend_stats` changed from success 0/fail 0 to **success 1/fail 0**; failed suspend and resume counters stayed 0. No PMP or MTP co-processor crash appeared. Bluetooth's post-sleep hardware-reset recovery completed, Wi-Fi remained connected, the internal display was usable, `/dev/sep-bio` remained present, and there were zero failed systemd units.

The trackpad initially felt hard because this test UKI still had the `haptic_click_level=medium` default. Its host-driven mode stayed active (`haptic_press=Y`); writing `haptic_click_level=light` restored the owner's preferred softer click. This was a configuration mismatch, not a loss of haptic feedback on wake. The official installed UKI already contains the persistent light setting. That DTB exposed no alarm-capable RTC, so RTC alarm wake could not be tried here; after the merged #4365 PMU RTC nodes were added to the same tree it was tested and works, see [15-ff41-rtc-alarm-wake.md](15-ff41-rtc-alarm-wake.md).
