#!/usr/bin/env bash
# Setup for DevOps Lab problem: A Function That Takes Arguments
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/app.log')"
base64 -d > 'logs/app.log' <<'__B64__'
bGluZSAxCmxpbmUgMgpsaW5lIDMKbGluZSA0CmxpbmUgNQpsaW5lIDYKbGluZSA3CmxpbmUgOAps
aW5lIDkKbGluZSAxMApsaW5lIDExCmxpbmUgMTIKbGluZSAxMwpsaW5lIDE0CmxpbmUgMTUKbGlu
ZSAxNgpsaW5lIDE3CmxpbmUgMTgKbGluZSAxOQpsaW5lIDIwCmxpbmUgMjEKbGluZSAyMgpsaW5l
IDIzCmxpbmUgMjQKbGluZSAyNQpsaW5lIDI2CmxpbmUgMjcKbGluZSAyOApsaW5lIDI5CmxpbmUg
MzAKbGluZSAzMQpsaW5lIDMyCmxpbmUgMzMKbGluZSAzNApsaW5lIDM1CmxpbmUgMzYKbGluZSAz
NwpsaW5lIDM4CmxpbmUgMzkKbGluZSA0MApsaW5lIDQxCmxpbmUgNDIKbGluZSA0MwpsaW5lIDQ0
CmxpbmUgNDUKbGluZSA0NgpsaW5lIDQ3CmxpbmUgNDgKbGluZSA0OQpsaW5lIDUwCg==
__B64__
mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
IyB+Ly5iYXNocmMKZXhwb3J0IExBTkc9Qy5VVEYtOAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/app.log'
chmod 644 '.bashrc'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
