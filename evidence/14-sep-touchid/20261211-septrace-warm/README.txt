J704 SEP trace boot, 2026-12-11 (warm reboot)
=============================================

Boot: 7.3.0-j704-s2rtest, SEP stage2, cmdline contains
apple_sep.sensor_trace=1.  The SEP diag reports boot=warm (not a cold
power-on).  The boot was reached through the one-shot /J704FF41 entry; the
restore service put the menu back to entry 1 and aura-try is spent.

This boot did NOT reproduce the "first Touch ID prompt is lost" report.  The
first fprintd prompt after boot was triggered by a polkit authentication at
198.4 s; the user pressed and it matched.  A second prompt at 226.3 s also
matched.  No 30 s MATCH_CANCEL timeout occurred.

First prompt:
  198.486399  sensor: CLEAR_STATE done at 18 ms
  198.492007  sensor: serial read done at 24 ms
  198.498151  sensor: SENSOR_NONCE done at 30 ms
  198.498090  sensor: REGISTER_SERIAL done at 30 ms
  198.502010  sensor: SESSION_SHARE done at 34 ms
  198.511007  sensor: SESSION_COMMIT done at 44 ms
  198.613450  verify: match operation opened        (127.1 ms after CLEAR_STATE)
  206.605077  verify: enclave matched identity <identity-redacted>
  206.616016  verify: match operation ended (MATCH_CANCEL)
  206.616274  scrd: unlock policy after the match: satisfied true
  206.618646  polkit: Completed: true

Second prompt:
  226.464659  sensor: CLEAR_STATE done at 19 ms
  226.594193  verify: match operation opened        (129.5 ms after CLEAR_STATE)
  229.846024  verify: enclave matched identity <identity-redacted>
  229.846341  verify: match operation ended (MATCH_CANCEL)
  229.846564  scrd: unlock policy after the match: satisfied true
  230.399054  sbio: template update persisted (user, then master)

SEP diag after both prompts:
  capture_frame_errors=0
  sensor_bringup_failures=0
  sensor=online
  sensor_attach=attached
  touchid=ready
  boot=warm
  ready_ms=1451
  endpoints=12
  xart_guard_refusals=0

Interpretation: on this warm trace boot the first prompt registered and
matched normally.  The sensor_trace lines show no registration failure and no
long gap; the first press arrived and the enclave matched.  The original
cold-boot logs from 2026-12-06 (parent directory) instead ended in
MATCH_CANCEL at the 30 s timeout.  So the first-prompt loss is not
deterministic on this J704; a cold power-cycle with the same trace is the
next test if the cold-boot condition is the difference.

Files:
  kernel-full.log     full unfiltered journalctl -k -b -o short-monotonic
  prompt1.txt         kernel lines 198.3-207.0 s
  prompt2.txt         kernel lines 226.3-232.5 s
  journal-window.log  user-space journal 190-240 s (polkit/fprintd)
  state.txt           uname, cmdline, SEP diag, fprintd list
