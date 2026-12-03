#!/usr/bin/env bash
# Setup for DevOps Lab problem: List Files That Changed Between Two Backups
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'backups'
mkdir -p "$(dirname 'backups/tue.tar.gz')"
base64 -d > 'backups/tue.tar.gz' <<'__B64__'
H4sIAP2eEWsAA+3X3QrCIBgGYI+7Cq9g6fzZ9awSNtgPpKsuP+dBAyOqA1209znZGILC6/dNbevM
nqTFvEopwrjWgvPluSBcCSYFr0TlxzFdaUmoSryuYLKuPlOaY6pfZOf82+FkbkXj+i7JHHPAWsrX
+fMof+63CyOUJVlNZOP5N2Nv6KXcrb0OWEeo/6O1Kf8B3/d/Pxr9P4tH/n3dDoV/STDH2/7PVNT/
eek/of9ncOgmg+a/XaH+B3NNd/r7pP5lfP6TAvWfhY8e5b9hof7rwzi5Fe9/TD/d/zTuf1mE6NEB
AAAAAAAAAAAAAP7OHZNriTQAKAAA
__B64__
mkdir -p "$(dirname 'backups/mon.tar.gz')"
base64 -d > 'backups/mon.tar.gz' <<'__B64__'
H4sIAP2eEWsAA+3W0QqDIBgFYK/3FD1B09Tf52lLKFgF6WCPP/NisQYbu9DGOt9NXQgKp/+k67w9
srR4YLRmXBBJwZfnggktuZLCSBPWcTJUsUInPld0db6eiiLHVr/Izfl3Q2NvZev7S5I95oBJqTf5
6+f8RfhcQv48yWlWdp5/O/b2sPUhYDNx/s/OpfwHfN//YTX6P4tH/n3dDWV4SbDH5/5Xq/4XFUf/
ZzHZBvW/Y3H+69N49Vve/+j1/keY/xxi9GgAAAAAAAAAAAAAAACAv3EHRSTQRgAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'backups/tue.tar.gz'
chmod 644 'backups/mon.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'backups'

echo "Ready: $H"
