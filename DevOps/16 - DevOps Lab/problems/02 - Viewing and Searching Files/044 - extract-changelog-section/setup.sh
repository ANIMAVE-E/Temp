#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract a Section Between Markers
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p "$(dirname 'deploy/notes.txt')"
base64 -d > 'deploy/notes.txt' <<'__B64__'
RGVwbG95IG5vdGVzIGZvciByZWxlYXNlIDQuMgpPd25lcjogcGxhdGZvcm0gdGVhbQoKLS0tIEJF
R0lOIENIQU5HRUxPRyAtLS0KLSBVcGdyYWRlIE5vZGUuanMgZnJvbSAxOCB0byAyMAotIEFkZCBy
ZXRyeSB3aXRoIGJhY2tvZmYgdG8gdGhlIHBheW1lbnRzIGNsaWVudAotIEZpeCBtZW1vcnkgbGVh
ayBpbiB0aGUgaW1hZ2UgcmVzaXplcgotLS0gRU5EIENIQU5HRUxPRyAtLS0KClJvbGxiYWNrOiBy
ZWRlcGxveSA0LjEgZnJvbSB0aGUgcHJldmlvdXMgdGFnLgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'deploy/notes.txt'

# file dates (some tasks depend on them)
chmod 755 'deploy'

echo "Ready: $H"
