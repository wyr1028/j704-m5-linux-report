J704 SEP single-prompt, cold power-on, late (2026-12-12)
=========================================================

The user shut down and pressed power, logged in with the password, then waited
until the autostart single-prompt terminal opened at 180 s.  The first
fprintd-verify started at 196.8 s uptime and matched on the first press.

  196.80  script start_uptime
  198.765410  sensor: CLEAR_STATE done at 20 ms
  198.778083  sensor: REGISTER_SERIAL done at 33 ms
  198.791034  sensor: SESSION_COMMIT done at 46 ms
  198.916620  verify: match operation opened        (151.2 ms after CLEAR_STATE)
  200.165064  verify: enclave matched identity <identity-redacted>
  200.166925  scrd: unlock policy after the match: satisfied true
  200.16  script end_uptime; client rc=0
  client: Verify result: verify-match (done)

Diag: boot=warm (SEP bootstrap field; the system was power-cycled),
sensor=online, capture_frame_errors=0, sensor_bringup_failures=0.

Comparison now available:
  warm reboot, early 15.7 s   first fprintd-verify -> verify-match
  cold power-on, early 18.4 s first attempt MATCH_CANCEL, retry at 47.4 s matched
  cold power-on, late 196.8 s first fprintd-verify -> verify-match

So the late cold first prompt matches; the cold early first prompt is the
outlier.  The client output for the earlier cold early run was not captured
cleanly because that terminal was closed mid-retry; its kernel timeline is in
../20261211-cold-septrace/.
