#!/usr/bin/env bash
# Setup for DevOps Lab problem: List the Exported APP_ Variables
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
ZXhwb3J0IEFQUF9FTlY9cHJvZHVjdGlvbgpleHBvcnQgQVBQX1BPUlQ9ODA4MApleHBvcnQgTE9H
X0xFVkVMPWluZm8KZXhwb3J0IEFQUF9OQU1FPW9yZGVycwpBUFBfU0VDUkVUPW5vdC1leHBvcnRl
ZAo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 '.bashrc'

# file dates (some tasks depend on them)

echo "Ready: $H"
