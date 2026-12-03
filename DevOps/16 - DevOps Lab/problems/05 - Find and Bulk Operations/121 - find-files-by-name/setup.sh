#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Files by Name
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'services'
mkdir -p 'services/web'
mkdir -p 'services/api'
mkdir -p 'services/cron'
mkdir -p 'services/worker'
mkdir -p 'services/web/deploy'
mkdir -p 'services/worker/conf'
mkdir -p 'services/web/deploy/prod'
mkdir -p "$(dirname 'services/worker/conf/config.yml')"
: > 'services/worker/conf/config.yml'
mkdir -p "$(dirname 'services/web/deploy/prod/config.yml')"
: > 'services/web/deploy/prod/config.yml'
mkdir -p "$(dirname 'services/web/config.yaml')"
: > 'services/web/config.yaml'
mkdir -p "$(dirname 'services/api/config.yml')"
: > 'services/api/config.yml'
mkdir -p "$(dirname 'services/cron/settings.yml')"
: > 'services/cron/settings.yml'

# permissions (files first, then folders from deepest up)
chmod 644 'services/worker/conf/config.yml'
chmod 644 'services/web/deploy/prod/config.yml'
chmod 644 'services/web/config.yaml'
chmod 644 'services/api/config.yml'
chmod 644 'services/cron/settings.yml'

# file dates (some tasks depend on them)
chmod 755 'services/web/deploy/prod'
chmod 755 'services/worker/conf'
chmod 755 'services/web/deploy'
chmod 755 'services/worker'
chmod 755 'services/cron'
chmod 755 'services/api'
chmod 755 'services/web'
chmod 755 'services'

echo "Ready: $H"
