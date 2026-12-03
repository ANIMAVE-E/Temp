#!/usr/bin/env bash
# Setup for DevOps Lab problem: Top 3 Highest Paid Employees
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'data'
mkdir -p "$(dirname 'data/employees.csv')"
base64 -d > 'data/employees.csv' <<'__B64__'
aWQsbmFtZSx0ZWFtLHNhbGFyeSxjaXR5CjEsQXNoYSxiYWNrZW5kLDE1MjAwMCxQdW5lCjIsQmls
YWwsZnJvbnRlbmQsOTgwMDAsRGVsaGkKMyxDaGFydSxiYWNrZW5kLDEzNDAwMCxQdW5lCjQsRGV2
LGRldm9wcywxNDEwMDAsQmVuZ2FsdXJ1CjUsRXNoYSxkYXRhLDEyNzAwMCxIeWRlcmFiYWQKNixG
YXJhaCxmcm9udGVuZCwxMDMwMDAsRGVsaGkKNyxHYXVyYXYsYmFja2VuZCwxMTgwMDAsQmVuZ2Fs
dXJ1CjgsSGluYSxkZXZvcHMsMTY1MDAwLFB1bmUKOSxJc2hhYW4sZGF0YSw5OTAwMCxIeWRlcmFi
YWQKMTAsSmF5YSxiYWNrZW5kLDE3MTAwMCxCZW5nYWx1cnUKMTEsS2FiaXIsZnJvbnRlbmQsOTIw
MDAsUHVuZQoxMixMZWVsYSxkZXZvcHMsMTI4MDAwLERlbGhpCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'data/employees.csv'

# file dates (some tasks depend on them)
chmod 755 'data'

echo "Ready: $H"
