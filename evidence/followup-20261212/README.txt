J704 initramfs refresh / #551 pre-reboot check, 2026-12-12
==========================================================

Read-only state plus one normal initramfs refresh. No reboot was performed.

The first `sudo mkinitcpio -P` built the initramfs but the aurora-limine post
hook failed:

  aurora-limine-update: the ESP has 36356096 bytes free;
  writing /boot/efi/Aurora/limine/linux-aurora/linux.efi needs 66999808
  with 36355378 left by then; /boot/efi/limine.conf is unchanged
  ERROR: '/usr/lib/initcpio/post/95-aurora-limine' failed with exit code 1

The ESP contained a 90,250,240-byte one-shot trace UKI at
/boot/efi/Aurora/limine/j704-s2rtest/linux.efi (sha256
1e738a37081721dacd08a836229019254dd1a4b594f269c9f95e63840e2779bf).  It was
copied to /home/wyr/j704-work/backup-20261212/j704-s2rtest-linux.efi.before-clean
and removed from the ESP.  The re-arm script installs the trace UKI from
/home/wyr/j704-work/ff41-kit when needed, so this only frees space.

After removing it the ESP had 121 MiB free.  The second `mkinitcpio -P`
completed successfully:

  -> Initcpio image generation successful
  -> Running post hook: [95-aurora-limine]
  aurora-limine-update: /boot/efi/limine.conf: linux-aurora
  ==> Post processing done

Post-refresh state:
  /boot/efi/limine.conf: timeout 5, default_entry 1
  first entry: Arch Linux ARM (linux-aurora, UKI), protocol efi,
               path boot():/Aurora/limine/linux-aurora/linux.efi
  official UKI: 60 MiB, sections .osrel .uname .cmdline .linux .initrd
  ESP: 391M used, 121M free
  aura-try: spent
  running system: nproc 10, /dev/dri/renderD128 present,
                  plasmalogin active, 7.3.0-1-53-ARCH

Post-reboot check completed (2026-12-12 20:07):
  normal reboot, no manual ESP edits
  first Limine entry = Arch Linux ARM (linux-aurora, UKI)
  uname = 7.3.0-1-53-ARCH
  nproc = 10; SMP: Total of 10 processors activated
  /dev/dri/renderD128 present; plasmalogin active
  KDE greeter visible before login
Raw output: post-reboot-login/SUMMARY.txt and post-reboot-login/session.log

Post-refresh UKI check:
  .uname = 7.3.0-1-53-ARCH
  .cmdline = stock root/plymouth/quiet/splash line
  .initrd = 27 MiB and contains etc/modprobe.d/j704-haptic-light.conf
  limine.conf = timeout 5, default_entry 1, protocol: efi UKI first
Raw output: uki-check.txt
