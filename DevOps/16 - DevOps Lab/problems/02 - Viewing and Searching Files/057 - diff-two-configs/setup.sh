#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find What Changed Between Two Configs
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/new.conf')"
base64 -d > 'etc/new.conf' <<'__B64__'
aG9zdD0wLjAuMC4wCnBvcnQ9OTA5MAp3b3JrZXJzPTgKbG9nX2xldmVsPWluZm8KdGltZW91dD0z
MApjYWNoZT1yZWRpcwptZXRyaWNzPW9uCg==
__B64__
mkdir -p "$(dirname 'etc/old.conf')"
base64 -d > 'etc/old.conf' <<'__B64__'
aG9zdD0wLjAuMC4wCnBvcnQ9ODA4MAp3b3JrZXJzPTQKbG9nX2xldmVsPWluZm8KdGltZW91dD0z
MApjYWNoZT1yZWRpcwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/new.conf'
chmod 644 'etc/old.conf'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
