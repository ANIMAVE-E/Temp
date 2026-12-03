#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract Every Email Address
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/contacts.txt')"
base64 -d > 'data/contacts.txt' <<'__B64__'
RXNjYWxhdGlvbiBsaXN0IGZvciB0aGUgcGF5bWVudHMgb3V0YWdlClByaW1hcnk6IEFzaGEgUmFv
IDxhc2hhLnJhb0BzaG9wLmV4YW1wbGU+IChvbiBjYWxsIHVudGlsIDE4OjAwKQpTZWNvbmRhcnk6
IGJpbGFsQG9wcy5leGFtcGxlLm9yZywgY2FsbCBpZiBBc2hhIGRvZXMgbm90IGFuc3dlcgpWZW5k
b3Igc3VwcG9ydDogc3VwcG9ydEBwYXltZW50cy12ZW5kb3IuZXhhbXBsZQpEbyBub3QgcGFnZSB0
aGUgb2xkIGxpc3Q6IG9uY2FsbC1vbGRAc2hvcC5leGFtcGxlCk1hbmFnZXJzOiBkZXYubGVhZEBz
aG9wLmV4YW1wbGUgYW5kIGVuZy1tYW5hZ2VyQHNob3AuZXhhbXBsZQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/contacts.txt'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
