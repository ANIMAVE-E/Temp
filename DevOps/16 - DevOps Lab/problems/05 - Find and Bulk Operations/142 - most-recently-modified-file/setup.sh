#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find the Most Recently Modified Config
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc-copy'
mkdir -p 'etc-copy/ssh'
mkdir -p 'etc-copy/nginx'
mkdir -p "$(dirname 'etc-copy/nginx/nginx.conf')"
: > 'etc-copy/nginx/nginx.conf'
mkdir -p "$(dirname 'etc-copy/nginx/site.conf')"
: > 'etc-copy/nginx/site.conf'
mkdir -p "$(dirname 'etc-copy/hosts')"
: > 'etc-copy/hosts'
mkdir -p "$(dirname 'etc-copy/ssh/sshd_config')"
: > 'etc-copy/ssh/sshd_config'

# permissions (files first, then folders from deepest up)
chmod 644 'etc-copy/nginx/nginx.conf'
chmod 644 'etc-copy/nginx/site.conf'
chmod 644 'etc-copy/hosts'
chmod 644 'etc-copy/ssh/sshd_config'

# file dates (some tasks depend on them)
touch -h -d @$((NOW - 432000)) 'etc-copy/nginx/nginx.conf'
touch -h -d @$((NOW - 10800)) 'etc-copy/nginx/site.conf'
touch -h -d @$((NOW - 1728000)) 'etc-copy/hosts'
touch -h -d @$((NOW - 3600)) 'etc-copy/ssh/sshd_config'
chmod 755 'etc-copy/nginx'
chmod 755 'etc-copy/ssh'
chmod 755 'etc-copy'

echo "Ready: $H"
