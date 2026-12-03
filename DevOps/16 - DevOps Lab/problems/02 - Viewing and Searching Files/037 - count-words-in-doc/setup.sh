#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count the Words in a Document
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'docs'
mkdir -p "$(dirname 'docs/intro.txt')"
base64 -d > 'docs/intro.txt' <<'__B64__'
QWxnb3JpdGhtWGxyOCBydW5zIG9uIGEgc21hbGwgZmxlZXQgb2YgTGludXggc2VydmVycyBiZWhp
bmQgYSBsb2FkIGJhbGFuY2VyLgpFdmVyeSBzZXJ2aWNlIHNoaXBzIGxvZ3MgdG8gYSBjZW50cmFs
IHN0b3JlIGFuZCBleHBvc2VzIGEgaGVhbHRoIGVuZHBvaW50LgpEZXBsb3lzIGFyZSBhdXRvbWF0
ZWQsIGJ1dCBlbmdpbmVlcnMgc3RpbGwgZGVidWcgcHJvZHVjdGlvbiBmcm9tIGEgdGVybWluYWwu
Cg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'docs/intro.txt'

# file dates (some tasks depend on them)
chmod 755 'docs'

echo "Ready: $H"
