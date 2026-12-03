#!/usr/bin/env bash
# Setup for DevOps Lab problem: Match a Whole Word Only
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/cluster.log')"
base64 -d > 'logs/cluster.log' <<'__B64__'
bm9kZS0xIGhlYWx0aCBjaGVjayBmYWlsCm5vZGUtMiBmYWlsZWQgdG8gam9pbgpub2RlLTMgZmFp
bG92ZXIgc3RhcnRlZApkaXNrIGZhaWwgb24gbm9kZS00Cm5ldHdvcmsgZmFpbHVyZSBvbiBub2Rl
LTUKbm9kZS02IHdpbGwgZmFpbCBvdmVyIHNvb24Kbm9kZS03IG9rCm5vZGUtOCBmYWlsOiB0aW1l
b3V0Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/cluster.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
