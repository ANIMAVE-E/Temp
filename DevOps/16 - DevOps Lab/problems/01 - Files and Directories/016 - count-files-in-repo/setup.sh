#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count the Files in a Repository
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'repo'
mkdir -p 'repo/src'
mkdir -p 'repo/docs'
mkdir -p 'repo/tests'
mkdir -p 'repo/build'
mkdir -p 'repo/src/utils'
mkdir -p "$(dirname 'repo/.gitignore')"
: > 'repo/.gitignore'
mkdir -p "$(dirname 'repo/tests/t3.py')"
: > 'repo/tests/t3.py'
mkdir -p "$(dirname 'repo/tests/t1.py')"
: > 'repo/tests/t1.py'
mkdir -p "$(dirname 'repo/tests/t2.py')"
: > 'repo/tests/t2.py'
mkdir -p "$(dirname 'repo/docs/guide.md')"
: > 'repo/docs/guide.md'
mkdir -p "$(dirname 'repo/README.md')"
: > 'repo/README.md'
mkdir -p "$(dirname 'repo/src/utils/y.py')"
: > 'repo/src/utils/y.py'
mkdir -p "$(dirname 'repo/src/utils/x.py')"
: > 'repo/src/utils/x.py'
mkdir -p "$(dirname 'repo/src/a.py')"
: > 'repo/src/a.py'
mkdir -p "$(dirname 'repo/src/c.py')"
: > 'repo/src/c.py'
mkdir -p "$(dirname 'repo/src/d.py')"
: > 'repo/src/d.py'
mkdir -p "$(dirname 'repo/src/b.py')"
: > 'repo/src/b.py'

# permissions (files first, then folders from deepest up)
chmod 644 'repo/.gitignore'
chmod 644 'repo/tests/t3.py'
chmod 644 'repo/tests/t1.py'
chmod 644 'repo/tests/t2.py'
chmod 644 'repo/docs/guide.md'
chmod 644 'repo/README.md'
chmod 644 'repo/src/utils/y.py'
chmod 644 'repo/src/utils/x.py'
chmod 644 'repo/src/a.py'
chmod 644 'repo/src/c.py'
chmod 644 'repo/src/d.py'
chmod 644 'repo/src/b.py'

# file dates (some tasks depend on them)
chmod 755 'repo/src/utils'
chmod 755 'repo/build'
chmod 755 'repo/tests'
chmod 755 'repo/docs'
chmod 755 'repo/src'
chmod 755 'repo'

echo "Ready: $H"
