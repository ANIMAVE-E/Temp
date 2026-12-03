#!/usr/bin/env bash
# Setup for DevOps Lab problem: Collect Errors and Criticals
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/platform.log')"
base64 -d > 'logs/platform.log' <<'__B64__'
SU5GTyBib290IGNvbXBsZXRlCldBUk4gY3B1IGF0IDg1JQpFUlJPUiB3b3JrZXIgY3Jhc2hlZApJ
TkZPIHJldHJ5aW5nCkNSSVRJQ0FMIGRpc2sgZnVsbCBvbiAvdmFyCklORk8gY2xlYW51cCBzdGFy
dGVkCkVSUk9SIHVwbG9hZCBmYWlsZWQKREVCVUcgY2FjaGUgc3RhdHMKQ1JJVElDQUwgZGF0YWJh
c2UgdW5yZWFjaGFibGUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/platform.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
