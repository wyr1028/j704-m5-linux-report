#!/usr/bin/env python3
"""Run aurora-speaker-upgrade with the Accept-Ranges probe relaxed.

import sys; sys.path.insert(0, "/usr/lib/aurora-speaker-upgrade")
Apple's CDN answers Range requests with 206 and a correct Content-Range but no
longer sends an `Accept-Ranges: bytes` header, so the vendored remotezip reader
refuses before asking. This shim only adds that header to the responses the tool
already receives and changes nothing else.
"""
import sys, urllib.request
sys.path.insert(0, "/usr/lib/aurora-speaker-upgrade")

_orig = urllib.request.urlopen


class _R:
    def __init__(self, r): self._r = r
    def __getattr__(self, k): return getattr(self._r, k)
    @property
    def headers(self):
        h = self._r.headers
        try:
            h["Accept-Ranges"] = "bytes"
        except Exception:
            pass
        return h
    def __enter__(self): return self
    def __exit__(self, *a): return self._r.__exit__(*a)


def _patched(*a, **kw):
    return _R(_orig(*a, **kw))


urllib.request.urlopen = _patched

from aurora_speaker_upgrade.upgrade import main
sys.exit(main())
