#!/usr/bin/env bash
# Setup for DevOps Lab problem: Add a Line Only If It Is Missing
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/hosts-a')"
base64 -d > 'etc/hosts-a' <<'__B64__'
MTI3LjAuMC4xIGxvY2FsaG9zdAoxMC4wLjAuNSBkYi5pbnRlcm5hbAo=
__B64__
mkdir -p "$(dirname 'etc/hosts-b')"
base64 -d > 'etc/hosts-b' <<'__B64__'
MTI3LjAuMC4xIGxvY2FsaG9zdAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/hosts-a'
chmod 644 'etc/hosts-b'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
