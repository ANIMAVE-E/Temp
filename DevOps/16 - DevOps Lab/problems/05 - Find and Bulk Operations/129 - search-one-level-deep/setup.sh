#!/usr/bin/env bash
# Setup for DevOps Lab problem: Search Only One Level Deep
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p 'etc/ssh'
mkdir -p 'etc/nginx'
mkdir -p 'etc/nginx/sites'
mkdir -p "$(dirname 'etc/nginx/nginx.conf')"
: > 'etc/nginx/nginx.conf'
mkdir -p "$(dirname 'etc/nginx/sites/default.conf')"
: > 'etc/nginx/sites/default.conf'
mkdir -p "$(dirname 'etc/hosts.conf')"
: > 'etc/hosts.conf'
mkdir -p "$(dirname 'etc/resolv.conf')"
: > 'etc/resolv.conf'
mkdir -p "$(dirname 'etc/ssh/sshd.conf')"
: > 'etc/ssh/sshd.conf'

# permissions (files first, then folders from deepest up)
chmod 644 'etc/nginx/nginx.conf'
chmod 644 'etc/nginx/sites/default.conf'
chmod 644 'etc/hosts.conf'
chmod 644 'etc/resolv.conf'
chmod 644 'etc/ssh/sshd.conf'

# file dates (some tasks depend on them)
chmod 755 'etc/nginx/sites'
chmod 755 'etc/nginx'
chmod 755 'etc/ssh'
chmod 755 'etc'

echo "Ready: $H"
