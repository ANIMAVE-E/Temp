#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Every Symbolic Link
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'deploy'
mkdir -p 'deploy/shared'
mkdir -p 'deploy/releases'
mkdir -p 'deploy/releases/v1'
mkdir -p "$(dirname 'deploy/releases/v1/app')"
: > 'deploy/releases/v1/app'
mkdir -p "$(dirname 'deploy/shared/app.env')"
: > 'deploy/shared/app.env'
mkdir -p "$(dirname 'deploy/current')"
ln -sfn 'releases/v1' 'deploy/current'
mkdir -p "$(dirname 'deploy/releases/v1/.env')"
ln -sfn '../../shared/app.env' 'deploy/releases/v1/.env'
mkdir -p "$(dirname 'deploy/app')"
ln -sfn 'current/app' 'deploy/app'

# permissions (files first, then folders from deepest up)
chmod 644 'deploy/releases/v1/app'
chmod 644 'deploy/shared/app.env'

# file dates (some tasks depend on them)
chmod 755 'deploy/releases/v1'
chmod 755 'deploy/releases'
chmod 755 'deploy/shared'
chmod 755 'deploy'

echo "Ready: $H"
