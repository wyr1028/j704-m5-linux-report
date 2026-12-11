J704 release-pin check for the 2026-12-11 testing snapshot
==========================================================

Read-only check of the signed package metadata and the pinned device-tree
source. No package was downloaded, installed or booted.

The alarm-aurora package recipe for linux-aurora 7.3.0.aurora1-58 pins:

  _commit=84734bd09c79f298a478c7483a1ba611621d6964
  _sha256=ddc1e83db78b519c3943e244291c19902ee2a5baaed073a70f0516fb0558941b

The pin is the main merge from 2026-12-07T12:09:34Z.  Relevant DT merges:

  linux#4549 (J704 actuator/tp-accel)  merged 2026-12-05T16:38:10Z  before pin
  linux#4365 (J704 nub-spmi0 + PMU RTC) merged 2026-12-06T01:06:37Z  before pin
  linux#5019 (camera-indicator wiring)  merged 2026-12-07T14:39:34Z  AFTER pin
  linux#3791 (J704 SEP + sleep)         merged 2026-12-07T21:45:22Z  AFTER pin
  linux#5190 (classic 0x29 CEC)         merged 2026-12-08T22:39:19Z  AFTER pin

At the pinned source, arch/arm64/boot/dts/apple/t8142-j704.dts includes
t8142-j704-power.dtsi and t8142-j704-peripherals.dtsi, but not
t8142-j813-sep.dtsi or t8142-j813-j815-sleep.dtsi.  The J704 DT therefore has:

  actuator and tp-accel                present
  pmu_rtc under spmi@388714000/pmic@e  present (apple,t8142-pmu-rtc)
  sep@30a600000                        absent
  sleep-controller@380700000           absent
  apple,camera-indicator               absent
  apple,display-power                  absent

The package config has CONFIG_APPLE_SEP=m, CONFIG_DRM_APPLE_CEC=y,
CONFIG_RTC_DRV_APPLE_PMU=y and CONFIG_VIDEO_APPLE_AVE=m, but no MCTF config
symbol.

Consequence: upgrading to this -58 snapshot should bring the host-driven
trackpad haptic nodes and PMU RTC wake, but it does not replace the custom
stage2 for SEP/Touch ID or deep sleep, and it does not yet expose the camera
indicator or the classic CEC endpoint on J704.  A release built from a pin
after 2026-12-08 (after #5019/#3791/#5190) is needed for those.

This is a source-pin inspection, not a boot or a package-content test.
