#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add a Hosts Entry
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/hosts')"
base64 -d > 'etc/hosts' <<'__B64__'
MTI3LjAuMC4xIGxvY2FsaG9zdAoxMC4wLjAuMiB3ZWItMQoxMC4wLjAuMyB3ZWItMgo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/hosts'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
