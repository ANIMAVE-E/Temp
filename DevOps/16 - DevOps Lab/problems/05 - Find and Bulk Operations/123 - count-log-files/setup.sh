#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Log Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'var'
mkdir -p 'var/lib'
mkdir -p 'var/tmp'
mkdir -p 'var/log'
mkdir -p 'var/lib/app'
mkdir -p 'var/log/app'
mkdir -p 'var/log/nginx'
mkdir -p "$(dirname 'var/lib/app/state.db')"
: > 'var/lib/app/state.db'
mkdir -p "$(dirname 'var/tmp/install.log')"
: > 'var/tmp/install.log'
mkdir -p "$(dirname 'var/log/nginx/error.log')"
: > 'var/log/nginx/error.log'
mkdir -p "$(dirname 'var/log/nginx/access.log')"
: > 'var/log/nginx/access.log'
mkdir -p "$(dirname 'var/log/syslog.log')"
: > 'var/log/syslog.log'
mkdir -p "$(dirname 'var/log/README')"
: > 'var/log/README'
mkdir -p "$(dirname 'var/log/app/app.log.1')"
: > 'var/log/app/app.log.1'
mkdir -p "$(dirname 'var/log/app/app.log')"
: > 'var/log/app/app.log'

# permissions (files first, then folders from deepest up)
chmod 644 'var/lib/app/state.db'
chmod 644 'var/tmp/install.log'
chmod 644 'var/log/nginx/error.log'
chmod 644 'var/log/nginx/access.log'
chmod 644 'var/log/syslog.log'
chmod 644 'var/log/README'
chmod 644 'var/log/app/app.log.1'
chmod 644 'var/log/app/app.log'

# file dates (some tasks depend on them)
chmod 755 'var/log/nginx'
chmod 755 'var/log/app'
chmod 755 'var/lib/app'
chmod 755 'var/log'
chmod 755 'var/tmp'
chmod 755 'var/lib'
chmod 755 'var'

echo "Ready: $H"
