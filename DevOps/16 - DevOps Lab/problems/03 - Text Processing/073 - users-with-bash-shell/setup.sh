#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Users with a Login Shell
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/passwd')"
base64 -d > 'etc/passwd' <<'__B64__'
cm9vdDp4OjA6MDpyb290Oi9yb290Oi9iaW4vYmFzaApkYWVtb246eDoxOjE6ZGFlbW9uOi91c3Iv
c2JpbjovdXNyL3NiaW4vbm9sb2dpbgp3d3ctZGF0YTp4OjMzOjMzOnd3dy1kYXRhOi92YXIvd3d3
Oi91c3Ivc2Jpbi9ub2xvZ2luCmRlcGxveTp4OjEwMDE6MTAwMTpEZXBsb3kgVXNlcjovaG9tZS9k
ZXBsb3k6L2Jpbi9iYXNoCnBvc3RncmVzOng6MTEyOjEyMDpQb3N0Z3JlU1FMOi92YXIvbGliL3Bv
c3RncmVzcWw6L2Jpbi9iYXNoCmJhY2t1cDp4OjM0OjM0OmJhY2t1cDovdmFyL2JhY2t1cHM6L2Jp
bi9zaApjaTp4OjEwMDI6MTAwMjpDSSBSdW5uZXI6L2hvbWUvY2k6L2Jpbi9iYXNoCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/passwd'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
