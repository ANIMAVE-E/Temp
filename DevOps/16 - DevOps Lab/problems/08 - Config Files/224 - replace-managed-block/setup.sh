#!/usr/bin/env bash
# Setup for DevOps Lab problem: Replace a Managed Block
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/hosts.app')"
base64 -d > 'etc/hosts.app' <<'__B64__'
IyBob3N0cyBmb3IgdGhlIGFwcCB0aWVyCiMgQkVHSU4gTUFOQUdFRAoxMC4wLjAuMTEgYXBpLTEK
MTAuMC4wLjEyIGFwaS0yCiMgRU5EIE1BTkFHRUQKMTAuMC4wLjk5IGJhc3Rpb24K
__B64__
mkdir -p "$(dirname 'new-block.txt')"
base64 -d > 'new-block.txt' <<'__B64__'
MTAuMC4wLjIxIGFwaS0xCjEwLjAuMC4yMiBhcGktMgoxMC4wLjAuMjMgYXBpLTMK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/hosts.app'
chmod 644 'new-block.txt'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
