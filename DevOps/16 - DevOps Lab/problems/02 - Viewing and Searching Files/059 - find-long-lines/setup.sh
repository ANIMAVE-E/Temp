#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Lines Longer Than 80 Characters
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'src'
mkdir -p "$(dirname 'src/server.py')"
base64 -d > 'src/server.py' <<'__B64__'
aW1wb3J0IG9zCmZyb20gaHR0cC5zZXJ2ZXIgaW1wb3J0IEJhc2VIVFRQUmVxdWVzdEhhbmRsZXIs
IEhUVFBTZXJ2ZXIKClBPUlQgPSBpbnQob3MuZW52aXJvbi5nZXQoJ1BPUlQnLCAnODA4MCcpKQpB
TExPV0VEX09SSUdJTlMgPSBbJ2h0dHBzOi8vc2hvcC5leGFtcGxlJywgJ2h0dHBzOi8vYWRtaW4u
c2hvcC5leGFtcGxlJywgJ2h0dHBzOi8vcGFydG5lcnMuc2hvcC5leGFtcGxlJ10KCmNsYXNzIEhh
bmRsZXIoQmFzZUhUVFBSZXF1ZXN0SGFuZGxlcik6CiAgICBkZWYgZG9fR0VUKHNlbGYpOgogICAg
ICAgIGlmIHNlbGYucGF0aCA9PSAnL2hlYWx0aCc6CiAgICAgICAgICAgIHNlbGYuc2VuZF9yZXNw
b25zZSgyMDApCiAgICAgICAgICAgIHNlbGYuZW5kX2hlYWRlcnMoKQogICAgICAgICAgICBzZWxm
LndmaWxlLndyaXRlKGIneyJzdGF0dXMiOiAib2siLCAidmVyc2lvbiI6ICI0LjIuMCIsICJ1cHRp
bWVfc2Vjb25kcyI6IDEyMzQ1fScpCiAgICAgICAgICAgIHJldHVybgogICAgICAgIHNlbGYuc2Vu
ZF9yZXNwb25zZSg0MDQpCiAgICAgICAgc2VsZi5lbmRfaGVhZGVycygpCgpkZWYgbWFpbigpOgog
ICAgc2VydmVyID0gSFRUUFNlcnZlcigoJzAuMC4wLjAnLCBQT1JUKSwgSGFuZGxlcikgICMgYmlu
ZCBvbiBldmVyeSBpbnRlcmZhY2Ugc28gdGhlIGNvbnRhaW5lciBwb3J0IG1hcHBpbmcgd29ya3MK
ICAgIHNlcnZlci5zZXJ2ZV9mb3JldmVyKCkK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'src/server.py'

# file dates (some tasks depend on them)
chmod 755 'src'

echo "Ready: $H"
