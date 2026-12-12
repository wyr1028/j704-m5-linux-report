J704 SEP single-prompt, warm reboot, early (2026-12-12)
=======================================================

Boot: 7.3.0-j704-s2rtest + apple_sep.sensor_trace=1, reached by a warm
`systemctl reboot`, not a power-off/power-on.  The autostart opened the
single-prompt script and the first fprintd-verify started at 15.66 s uptime.

Result: first press matched.

  15.698438  sensor: CLEAR_STATE done at 18 ms
  15.710088  sensor: REGISTER_SERIAL done at 30 ms
  15.723011  sensor: SESSION_COMMIT done at 43 ms
  15.825343  verify: match operation opened
  18.181076  verify: enclave matched identity <identity-redacted>
  18.182136  verify: match operation ended (MATCH_CANCEL)
  18.182338  scrd: unlock policy after the match: satisfied true
  client: Verify result: verify-match (done), rc=0

The match opened 126.9 ms after CLEAR_STATE and the client returned
verify-match in 2.36 s.  There was no first-prompt loss on this warm early
boot.  The earlier cold power-on early run (20261211-cold-septrace) failed
the first press and matched on a retry, so the remaining comparison is a
cold power-on with the first prompt after about three minutes.
