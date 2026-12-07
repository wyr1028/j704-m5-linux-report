J704 release check, 2026-12-07

This is a read-only package inspection. No package was installed, no boot
files were changed, and the machine was not rebooted.

Package: linux-aurora 7.3.0.aurora1-56 (aarch64)
SHA256:  38516d6727b36fa6615f9589d6eccd34f9cc9da98a2d59d93ed0696d269e6493
This matches the SHA256 in the signed catalogue snapshot from 2026-12-06.
The detached package signature verifies with the Aurora Silicon ALARM key
A33623FB30665BEFAA0FFB6DE35EC749219B20F7. Raw output: package-check.txt.

Result: the release -56 t8142-j704.dtb still has none of the J704 device-tree
pieces that are being carried or tested upstream:

  sep@30a600000               0
  sleep-controller@380700000  0
  apple,sleep-late-notice     0
  apple,t8142-pmu-rtc         0
  actuator                    0
  tp-accel                    0
  apple,display-power         0
  camera-indicator            0

The AES node exists but is still status = "disabled". CONFIG_APPLE_SEP=m is
set, but without a live sep node the driver cannot bind. The package has no
MCTF config symbol and no MCTF module (only CONFIG_VIDEO_APPLE_AVE=m).

Consequences for this J704:

- Upgrading to -56 alone does not make SEP/Touch ID, deep sleep, PMU RTC wake,
  host-driven trackpad haptics, apple,display-power, or the camera indicator
  appear. The current custom stage2 containing those nodes is still required.
  This also means linux#4706's first-prompt capture needs a boot with a
  SEP-enabled stage2, not just a newer release kernel.
- A J704 MCTF row cannot be produced on -56: the driver is not in the package.
  The linux#4094 MCTF status update therefore cannot be reproduced on this
  board with the released kernel.

Not tested: booting -56, any -56 driver behaviour, deep sleep on -56, or MCTF
on a newer kernel. This note only records what is inside the signed package.
