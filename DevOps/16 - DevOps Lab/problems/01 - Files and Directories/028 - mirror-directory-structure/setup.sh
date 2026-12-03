#!/usr/bin/env bash
# Setup for DevOps Lab problem: Recreate a Directory Tree Without Files
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'project'
mkdir -p 'project/src'
mkdir -p 'project/docs'
mkdir -p 'project/tests'
mkdir -p 'project/src/api'
mkdir -p 'project/tests/unit'
mkdir -p 'project/src/models'
mkdir -p 'project/src/api/v1'
mkdir -p 'project/src/api/v2'
mkdir -p 'project/tests/integration'
mkdir -p "$(dirname 'project/tests/unit/test_user.py')"
base64 -d > 'project/tests/unit/test_user.py' <<'__B64__'
Ywo=
__B64__
mkdir -p "$(dirname 'project/README.md')"
base64 -d > 'project/README.md' <<'__B64__'
ZAo=
__B64__
mkdir -p "$(dirname 'project/src/models/user.py')"
base64 -d > 'project/src/models/user.py' <<'__B64__'
Ygo=
__B64__
mkdir -p "$(dirname 'project/src/api/v1/routes.py')"
base64 -d > 'project/src/api/v1/routes.py' <<'__B64__'
YQo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'project/tests/unit/test_user.py'
chmod 644 'project/README.md'
chmod 644 'project/src/models/user.py'
chmod 644 'project/src/api/v1/routes.py'

# file dates (some tasks depend on them)
chmod 755 'project/tests/integration'
chmod 755 'project/src/api/v2'
chmod 755 'project/src/api/v1'
chmod 755 'project/src/models'
chmod 755 'project/tests/unit'
chmod 755 'project/src/api'
chmod 755 'project/tests'
chmod 755 'project/docs'
chmod 755 'project/src'
chmod 755 'project'

echo "Ready: $H"
