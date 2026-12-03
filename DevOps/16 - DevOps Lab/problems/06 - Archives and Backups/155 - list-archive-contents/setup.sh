#!/usr/bin/env bash
# Setup for DevOps Lab problem: List What an Archive Contains
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/configs.tar.gz')"
base64 -d > 'downloads/configs.tar.gz' <<'__B64__'
H4sIAJKeEWsAA+3W7QqCMBgFYH93FbuC2rsPle5GzUooFWdRRPfehKISog+cRZ4HRNifDc7Oq0mR
z7OFmXgOcSvQ2uPk+6TV9X3lkZZcSQqEEHY9UJo8pl0e6mJj6qhirI+tflFyzj9fZPnO0S14O3/i
OlDIvw/3+ZusTsfNUqd7NAH7Sj3On0Qrf6HslWC801M8MPD8TVpt04odjqNvnwS+4dL/qCyd/QN8
MP+FxPe/F7f522e8X6863+P5/Jet/EkLH/O/D2VR1VMW8pDjAzBEt/2fxU7q/0L/qd1/2cx/9N+9
ZWFs/2cx2g8AAAAAAAAAAAAA8D9OOPuSmAAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/configs.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
