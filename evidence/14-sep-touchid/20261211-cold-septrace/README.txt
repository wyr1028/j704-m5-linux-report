J704 SEP trace boot, 2026-12-11 (power-off / power-on)
======================================================

Boot: 7.3.0-j704-s2rtest, SEP stage2, cmdline contains
apple_sep.sensor_trace=1.  The user powered the machine off and pressed the
power button, so this is a cold power cycle rather than a `reboot`.  The SEP
diag still reports boot=warm; that field does not distinguish this from the
earlier warm reboot, so the timing below is the relevant evidence.

The first fprintd prompt after the power-on was started at 18.4 s uptime by
the capture script.  It did NOT match:

  18.437569  sensor: CLEAR_STATE done at 18 ms
  18.443009  sensor: serial read done at 24 ms
  18.449119  sensor: REGISTER_SERIAL done at 30 ms
  18.453016  sensor: SESSION_SHARE done at 34 ms
  18.462013  sensor: SESSION_COMMIT done at 44 ms
  18.580495  verify: match operation opened        (142.9 ms after CLEAR_STATE)
  34.974020  verify: match operation ended (MATCH_CANCEL)
  34.986232  verify: post-result steps done 16 ms after the touch was finished

There is no `enclave matched identity` line in that first window.  The first
press was not matched.

The retry at 47.4 s did match:

  47.405405  sensor: CLEAR_STATE done at 18 ms
  47.532206  verify: match operation opened        (126.8 ms after CLEAR_STATE)
  49.103072  verify: enclave matched identity <identity-redacted>
  49.103990  scrd: unlock policy after the match: satisfied true
  49.653012  sbio: template update persisted (user, then master)

Later prompts at 86/117/138 s also matched.  So the first authentication
attempt after this power-on consumed ~16.4 s and ended MATCH_CANCEL; the next
attempt matched normally.  This reproduces the reported first-prompt failure
without a registration error.

The first prompt was not slower to become ready: match opened 142.9 ms after
CLEAR_STATE, and the retry opened 126.8 ms after CLEAR_STATE.  The difference
is that the first press did not complete a match.

SEP diag before (from the capture script) and after all attempts:
  capture_frame_errors=0
  sensor_bringup_failures=0
  sensor=online
  sensor_attach=attached
  touchid=ready
  boot=warm
  ready_ms=622
  endpoints=12

The capture script's own first fprintd-verify was still retrying when the
terminal was closed; its partial session.log/verify-1.txt are not used here.
The kernel log is the authoritative record and is included in full.

Files:
  kernel-full.log     full unfiltered journalctl -k -b -o short-monotonic
  prompt1.txt         first prompt, 18.3-35.2 s
  prompt2.txt         retry that matched, 47.3-50.0 s
  journal-window.log  user-space journal 15-55 s (prompt/fprintd/polkit)
  state-before.txt    uname, cmdline, SEP diag before the first prompt
  diag-before.txt     full SEP diag at 15.6 s
  diag-after.txt      full SEP diag after the attempts
