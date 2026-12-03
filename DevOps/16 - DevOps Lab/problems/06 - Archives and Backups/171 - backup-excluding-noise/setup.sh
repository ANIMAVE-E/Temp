#!/usr/bin/env bash
# Setup for DevOps Lab problem: Back Up Without Logs and Dependencies
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'project'
mkdir -p 'project/src'
mkdir -p 'project/logs'
mkdir -p 'project/packages'
mkdir -p 'project/packages/ui'
mkdir -p 'project/node_modules'
mkdir -p 'project/packages/ui/src'
mkdir -p 'project/node_modules/lodash'
mkdir -p 'project/packages/ui/node_modules'
mkdir -p 'project/packages/ui/node_modules/react'
mkdir -p "$(dirname 'project/package.json')"
base64 -d > 'project/package.json' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'project/node_modules/lodash/index.js')"
base64 -d > 'project/node_modules/lodash/index.js' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'project/src/index.js')"
base64 -d > 'project/src/index.js' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'project/logs/app.log')"
base64 -d > 'project/logs/app.log' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'project/packages/ui/node_modules/react/index.js')"
base64 -d > 'project/packages/ui/node_modules/react/index.js' <<'__B64__'
eAo=
__B64__
mkdir -p "$(dirname 'project/packages/ui/src/button.js')"
base64 -d > 'project/packages/ui/src/button.js' <<'__B64__'
eAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'project/package.json'
chmod 644 'project/node_modules/lodash/index.js'
chmod 644 'project/src/index.js'
chmod 644 'project/logs/app.log'
chmod 644 'project/packages/ui/node_modules/react/index.js'
chmod 644 'project/packages/ui/src/button.js'

# file dates (some tasks depend on them)
chmod 755 'project/packages/ui/node_modules/react'
chmod 755 'project/packages/ui/node_modules'
chmod 755 'project/node_modules/lodash'
chmod 755 'project/packages/ui/src'
chmod 755 'project/node_modules'
chmod 755 'project/packages/ui'
chmod 755 'project/packages'
chmod 755 'project/logs'
chmod 755 'project/src'
chmod 755 'project'

echo "Ready: $H"
