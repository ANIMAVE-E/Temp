#!/usr/bin/env bash
# Setup for DevOps Lab problem: Retry a Failing Command
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'flaky.sh')"
base64 -d > 'flaky.sh' <<'__B64__'
IyEvYmluL2Jhc2gKbj0kKGNhdCAvdG1wL2ZsYWt5IDI+L2Rldi9udWxsIHx8IGVjaG8gMCkKbj0k
KChuICsgMSkpOyBlY2hvICRuID4gL3RtcC9mbGFreQpbICRuIC1nZSAzIF0K
__B64__

# permissions (files first, then folders from deepest up)
chmod 755 'flaky.sh'

# file dates (some tasks depend on them)

echo "Ready: $H"
