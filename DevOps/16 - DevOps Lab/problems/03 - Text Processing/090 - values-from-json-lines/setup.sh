#!/usr/bin/env bash
# Setup for DevOps Lab problem: Pull Values Out of JSON Lines
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/events.jsonl')"
base64 -d > 'data/events.jsonl' <<'__B64__'
eyJ1c2VyIjoiYXNoYSIsImV2ZW50IjoibG9naW4iLCJtcyI6MTIwfQp7InVzZXIiOiJiaWxhbCIs
ImV2ZW50IjoicHVyY2hhc2UiLCJtcyI6MzQwfQp7InVzZXIiOiJjaGFydSIsImV2ZW50IjoibG9n
aW4iLCJtcyI6OTV9CnsidXNlciI6ImFzaGEiLCJldmVudCI6InB1cmNoYXNlIiwibXMiOjQxMH0K
eyJ1c2VyIjoiZGV2IiwiZXZlbnQiOiJsb2dvdXQiLCJtcyI6MzB9CnsidXNlciI6ImJpbGFsIiwi
ZXZlbnQiOiJwdXJjaGFzZSIsIm1zIjoyMjB9CnsidXNlciI6ImVzaGEiLCJldmVudCI6InB1cmNo
YXNlIiwibXMiOjUxMH0K
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/events.jsonl'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
