#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Failed Logins in Any Case
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/auth.log')"
base64 -d > 'logs/auth.log' <<'__B64__'
T2N0IDA3IDA5OjAxOjEyIHNzaGQ6IEFjY2VwdGVkIHBhc3N3b3JkIGZvciBkZXBsb3kKT2N0IDA3
IDA5OjAyOjQwIHNzaGQ6IEZhaWxlZCBwYXNzd29yZCBmb3Igcm9vdApPY3QgMDcgMDk6MDI6NDEg
c3NoZDogRkFJTEVEIGxvZ2luIGZvciBhZG1pbgpPY3QgMDcgMDk6MDM6MDUgc3NoZDogQWNjZXB0
ZWQgcHVibGlja2V5IGZvciBjaQpPY3QgMDcgMDk6MDQ6MTcgc3NoZDogZmFpbGVkIGF0dGVtcHQg
ZnJvbSAyMDMuMC4xMTMuOQpPY3QgMDcgMDk6MDU6MDAgc3NoZDogc2Vzc2lvbiBvcGVuZWQgZm9y
IGRlcGxveQpPY3QgMDcgMDk6MDY6MzEgc3NoZDogRmFpbGVkIHBhc3N3b3JkIGZvciBpbnZhbGlk
IHVzZXIgdGVzdApPY3QgMDcgMDk6MDc6MDIgc3NoZDogc2Vzc2lvbiBjbG9zZWQgZm9yIGRlcGxv
eQpPY3QgMDcgMDk6MDg6NDQgc3NoZDogVG9vIG1hbnkgRkFJTEVEIGF0dGVtcHRzLCBibG9ja2lu
ZyAyMDMuMC4xMTMuOQpPY3QgMDcgMDk6MDk6MTAgc3NoZDogQWNjZXB0ZWQgcGFzc3dvcmQgZm9y
IG9wcwpPY3QgMDcgMDk6MTA6NTggc3NoZDogY29ubmVjdGlvbiByZXNldCBieSBwZWVyCk9jdCAw
NyAwOToxMToyMCBzc2hkOiBSZWNlaXZlZCBkaXNjb25uZWN0Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/auth.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
