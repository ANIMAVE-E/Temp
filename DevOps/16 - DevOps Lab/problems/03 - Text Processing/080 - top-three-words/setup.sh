#!/usr/bin/env bash
# Setup for DevOps Lab problem: Top 3 Most Common Words
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'docs'
mkdir -p "$(dirname 'docs/runbook.txt')"
base64 -d > 'docs/runbook.txt' <<'__B64__'
RGVwbG95IHRoZSBzZXJ2aWNlLiBDaGVjayB0aGUgbG9ncy4gSWYgdGhlIGxvZ3Mgc2hvdyBlcnJv
cnMsIHJvbGwgYmFjayB0aGUgZGVwbG95LiBEZXBsb3kgYWdhaW4gYWZ0ZXIgdGhlIGZpeC4gTG9n
cyBuZXZlciBsaWUuCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'docs/runbook.txt'

# file dates (some tasks depend on them)
chmod 755 'docs'

echo "Ready: $H"
