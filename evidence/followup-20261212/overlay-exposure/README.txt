J704 internal overlay exposure with a modified stage2 DTB
=========================================================

Tested on the existing 7.3.0-j704-s2rtest kernel (main ff4104ce63 +
#3791) with a stage2 whose J704 DTB was changed from
apple,iomfb-surfaces = <0 0 1 0> to <1 1 0 0>, and with
apple,camera-indicator-surface = <3> added to the internal DCP.

Result: the internal display still boots at 3024x1964@120, and DRM now
exposes an overlay plane in addition to the primary:
  CRTC 53 = 3024x1964@120 on eDP-1
  plane 35 = Primary, zpos 0, possible_crtcs 0x1
  plane 41 = Overlay, possible_crtcs 0x1, formats AB4H/AR30/AR24/.../P230

This is a DTB-only exposure result on the ff4104 test kernel, not the exact
#5654 head: the PR's driver commit (multi-surface Interchange/clear fixes)
is not included.  Overlay enable/clear/re-enable was not run because KWin
holds DRM master; that needs a graphical-stop/text-VT or a lease test.
External dcpext scanout was not tested (no external display).

The early DCP log contains
  create_default_fb_surface: Creating default FB surface failed -
  width = 3024, height = 1964
but the display, primary scanout and KDE session came up.  This is a
DTB-only trial; no kernel module was rebuilt.

Files: modetest-p.txt, modetest-c.txt, state.txt, kernel-early.txt
