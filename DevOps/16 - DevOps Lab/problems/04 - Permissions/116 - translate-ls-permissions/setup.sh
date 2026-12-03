#!/usr/bin/env bash
# Setup for DevOps Lab problem: Translate ls -l Permissions to Octal
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p "$(dirname 'ls-output.txt')"
base64 -d > 'ls-output.txt' <<'__B64__'
LXJ3eHIteHIteCAxIGRlcGxveSBkZXBsb3kgMTIwMCBPY3QgIDcgMTA6MDAgYmFja3VwLnNoCi1y
dy1yLS1yLS0gMSBkZXBsb3kgZGVwbG95IDEyMzcgT2N0ICA3IDEwOjAxIFJFQURNRS5tZAotcnct
LS0tLS0tIDEgZGVwbG95IGRlcGxveSAxMjc0IE9jdCAgNyAxMDowMiBpZF9yc2EKLXJ3eHIteC0t
LSAxIGRlcGxveSBkZXBsb3kgMTMxMSBPY3QgIDcgMTA6MDMgZGVwbG95LnNoCi1yLS1yLS1yLS0g
MSBkZXBsb3kgZGVwbG95IDEzNDggT2N0ICA3IDEwOjA0IHJlbGVhc2UubG9jawotcnctcnctci0t
IDEgZGVwbG95IGRlcGxveSAxMzg1IE9jdCAgNyAxMDowNSBub3Rlcy50eHQK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'ls-output.txt'

# file dates (some tasks depend on them)

echo "Ready: $H"
