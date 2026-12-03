#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find Images Whatever the Case
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'media'
mkdir -p 'media/2025'
mkdir -p 'media/2026'
mkdir -p "$(dirname 'media/2025/beach.jpg')"
: > 'media/2025/beach.jpg'
mkdir -p "$(dirname 'media/2025/DSC001.JPG')"
: > 'media/2025/DSC001.JPG'
mkdir -p "$(dirname 'media/cover.jpeg')"
: > 'media/cover.jpeg'
mkdir -p "$(dirname 'media/2026/team.Jpg')"
: > 'media/2026/team.Jpg'
mkdir -p "$(dirname 'media/2026/logo.png')"
: > 'media/2026/logo.png'

# permissions (files first, then folders from deepest up)
chmod 644 'media/2025/beach.jpg'
chmod 644 'media/2025/DSC001.JPG'
chmod 644 'media/cover.jpeg'
chmod 644 'media/2026/team.Jpg'
chmod 644 'media/2026/logo.png'

# file dates (some tasks depend on them)
chmod 755 'media/2026'
chmod 755 'media/2025'
chmod 755 'media'

echo "Ready: $H"
