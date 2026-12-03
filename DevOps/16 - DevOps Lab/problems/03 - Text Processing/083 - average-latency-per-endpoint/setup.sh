#!/usr/bin/env bash
# Setup for DevOps Lab problem: Average Response Time per Endpoint
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/latency.csv')"
base64 -d > 'data/latency.csv' <<'__B64__'
L2FwaS9vcmRlcnMsMjAwCi9hcGkvY2FydCwxMjAKL2hlYWx0aCwyCi9hcGkvdXNlcnMsNTAKL2Fw
aS9vcmRlcnMsMjYwCi9hcGkvY2FydCwxNDAKL2hlYWx0aCw0Ci9hcGkvb3JkZXJzLDIzMAovYXBp
L3VzZXJzLDcwCi9hcGkvY2FydCwxNjAKL2FwaS9vcmRlcnMsMjEwCi9oZWFsdGgsMwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/latency.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
