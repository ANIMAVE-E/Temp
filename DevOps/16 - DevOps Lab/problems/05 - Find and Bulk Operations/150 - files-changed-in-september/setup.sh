#!/usr/bin/env bash
# Setup for DevOps Lab problem: Files Changed in a Date Range
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'audit'
mkdir -p "$(dirname 'audit/sep-mid.log')"
: > 'audit/sep-mid.log'
mkdir -p "$(dirname 'audit/sep-first.log')"
: > 'audit/sep-first.log'
mkdir -p "$(dirname 'audit/aug.log')"
: > 'audit/aug.log'
mkdir -p "$(dirname 'audit/sep-last.log')"
: > 'audit/sep-last.log'
mkdir -p "$(dirname 'audit/oct.log')"
: > 'audit/oct.log'

# permissions (files first, then folders from deepest up)
chmod 644 'audit/sep-mid.log'
chmod 644 'audit/sep-first.log'
chmod 644 'audit/aug.log'
chmod 644 'audit/sep-last.log'
chmod 644 'audit/oct.log'

# file dates (some tasks depend on them)
touch -h -d @1789646400 'audit/sep-mid.log'
touch -h -d @1788222600 'audit/sep-first.log'
touch -h -d @1788220740 'audit/aug.log'
touch -h -d @1790809200 'audit/sep-last.log'
touch -h -d @1790813400 'audit/oct.log'
chmod 755 'audit'

echo "Ready: $H"
