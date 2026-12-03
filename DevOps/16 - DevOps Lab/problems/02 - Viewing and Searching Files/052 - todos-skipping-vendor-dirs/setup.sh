#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find TODOs but Skip Vendor Code
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'webapp'
mkdir -p 'webapp/src'
mkdir -p 'webapp/.git'
mkdir -p 'webapp/scripts'
mkdir -p 'webapp/.git/hooks'
mkdir -p 'webapp/src/routes'
mkdir -p 'webapp/node_modules'
mkdir -p 'webapp/node_modules/lodash'
mkdir -p 'webapp/node_modules/express'
mkdir -p "$(dirname 'webapp/scripts/deploy.sh')"
base64 -d > 'webapp/scripts/deploy.sh' <<'__B64__'
IyBUT0RPOiBhZGQgaGVhbHRoIGNoZWNrCg==
__B64__
mkdir -p "$(dirname 'webapp/node_modules/lodash/index.js')"
base64 -d > 'webapp/node_modules/lodash/index.js' <<'__B64__'
Ly8gVE9ETzogdXBzdHJlYW0K
__B64__
mkdir -p "$(dirname 'webapp/node_modules/express/router.js')"
base64 -d > 'webapp/node_modules/express/router.js' <<'__B64__'
Ly8gVE9ETzogdXBzdHJlYW0gdG9vCg==
__B64__
mkdir -p "$(dirname 'webapp/README.md')"
base64 -d > 'webapp/README.md' <<'__B64__'
UnVuIG5wbSBzdGFydC4K
__B64__
mkdir -p "$(dirname 'webapp/.git/hooks/pre-commit')"
base64 -d > 'webapp/.git/hooks/pre-commit' <<'__B64__'
IyBUT0RPIGZyb20gZ2l0IHNhbXBsZQo=
__B64__
mkdir -p "$(dirname 'webapp/src/app.js')"
base64 -d > 'webapp/src/app.js' <<'__B64__'
Ly8gVE9ETzogcmVtb3ZlIGRlYnVnIGZsYWcK
__B64__
mkdir -p "$(dirname 'webapp/src/routes/cart.js')"
base64 -d > 'webapp/src/routes/cart.js' <<'__B64__'
Ly8gVE9ETzogdmFsaWRhdGUgcXVhbnRpdHkK
__B64__
mkdir -p "$(dirname 'webapp/src/routes/orders.js')"
base64 -d > 'webapp/src/routes/orders.js' <<'__B64__'
Ly8gaGFuZGxlcyBvcmRlcnMK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'webapp/scripts/deploy.sh'
chmod 644 'webapp/node_modules/lodash/index.js'
chmod 644 'webapp/node_modules/express/router.js'
chmod 644 'webapp/README.md'
chmod 644 'webapp/.git/hooks/pre-commit'
chmod 644 'webapp/src/app.js'
chmod 644 'webapp/src/routes/cart.js'
chmod 644 'webapp/src/routes/orders.js'

# file dates (some tasks depend on them)
chmod 755 'webapp/node_modules/express'
chmod 755 'webapp/node_modules/lodash'
chmod 755 'webapp/node_modules'
chmod 755 'webapp/src/routes'
chmod 755 'webapp/.git/hooks'
chmod 755 'webapp/scripts'
chmod 755 'webapp/.git'
chmod 755 'webapp/src'
chmod 755 'webapp'

echo "Ready: $H"
