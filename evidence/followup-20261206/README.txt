J704 project follow-up, 2026-12-06

No new display test, reboot, suspend, package installation, or boot-file update was performed. These are read-only system observations and isolated upstream packaging regression tests.

CPU topology baseline (official 7.3.0-1-53-ARCH, Aura b19, same J704): all ten logical CPUs report cpu_capacity=1024 and topology/cluster_id=-1. cpuinfo_max_freq distinguishes six logical CPUs at 3048000kHz from four at 4608000kHz. cpu0 is one of the performance CPUs in Linux logical numbering; these numbers must not be substituted for DTS cpu labels. No benchmark was run and no scheduling speedup is claimed. This corroborates the missing capacity/topology baseline targeted by linux#4223; this is NOT a test at that PR's head.

Online ALARM testing catalogue:
- Fetched https://aurorasilicon.org/alarm-aurora/testing/aarch64/aurora.db and aurora.db.sig at approximately 10:09 UTC. gpgv with /etc/pacman.d/gnupg/pubring.gpg reported a good EDDSA signature from Aurora Silicon ALARM packages, key A33623FB30665BEFAA0FFB6DE35EC749219B20F7.
- online-packages.json records versions, package filenames and SHA256 values from that signed catalogue. It is a snapshot, not a live availability promise.
- Installed asahi-scripts is 20261023-12; the local pacman sync cache lists -13, but the fetched online catalogue lists -15. The catalogue also lists linux-aurora -56, aurora-boot -30, KWin -4, and a newer Mesa. The system sync cache was not refreshed and no packages installed.
- Downloaded asahi-scripts-20261023-15-any.pkg.tar.xz, SHA256 15693e54f35136e88aa1e82eaceaba7450acc48b49da7e62916a3614a7258d81. It matches the signed catalogue, and the detached package signature also verifies with the same trusted key.

Tests:
- Extracted only bootchain.py, bootchain_arch.py and aurora-stage2-commit from the signed -15 package into a temporary work directory, without installing.
- Used test_bootchain.py and test_bootchain_arch.py from alarm-aurora commit d236f58a9668436ed195ca4e52baa6bbfb391205 (the -15 source revision). python -m unittest -q test_bootchain test_bootchain_arch: 198 tests, OK.
- Separately tested the downloaded main source (alarm-aurora 4686ec8beb96cd1b0f4de87553c66bfcd2f2466f, asahi-scripts recipe -16): 199 tests, OK. This main revision also defaults ArchUpdate M1N1/U_BOOT to /usr/lib/asahi-boot, whereas -15 does not carry that later change.
- Both upstream suites use mocked/temporary filesystem roots. Host ESP and /boot were not modified. These tests establish isolated transaction behavior, not a live cold-boot or upgrade result on this Mac.
- Shared bootchain.py SHA256 is 8b582942fd35ad1355ff8607030405660dce34637af64b4faa9637eef690f35a in both snapshots, matching the aura#688 fix. The package's Arch adapter also contains alarm-aurora#563's dtb-less-local-kernel fix. Source/test hashes and result lines are in bootchain-test-results.json.

Related pending work:
- hardware-validation#10 merged the RTC-alarm row; website#71 merged and its main deployment succeeded.
- website#74 updated at 4345a6b: align ProRes/JPEG/ANE partial states with evidence, use Borealis naming, record external DP partial support and qualified RTC wake results.
- hardware-validation#11 at c6f0e0b: external-display partial row linked to linux#4774, plus RTC evidence and 5->6->7 counter clarification.
- linux#3791 (matched J704 SEP/deep-sleep DT), #4223 (CPU topology), #4440 (AES enablement), and draft #3584 (CPU thermal zones) remain separate upstream work. No untested changes from these PRs were installed.
