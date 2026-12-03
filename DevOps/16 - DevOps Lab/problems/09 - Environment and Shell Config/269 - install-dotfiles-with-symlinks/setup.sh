#!/usr/bin/env bash
# Setup for DevOps Lab problem: Install Dotfiles with Symlinks
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'dotfiles'
mkdir -p "$(dirname 'dotfiles/gitconfig')"
base64 -d > 'dotfiles/gitconfig' <<'__B64__'
W3VzZXJdCiAgbmFtZSA9IEFzaGEK
__B64__
mkdir -p "$(dirname 'dotfiles/vimrc')"
base64 -d > 'dotfiles/vimrc' <<'__B64__'
c2V0IG51bWJlcgo=
__B64__
mkdir -p "$(dirname 'dotfiles/bashrc')"
base64 -d > 'dotfiles/bashrc' <<'__B64__'
ZXhwb3J0IEZST01fRE9URklMRVM9eWVzCg==
__B64__
mkdir -p "$(dirname '.bashrc')"
base64 -d > '.bashrc' <<'__B64__'
IyB0aGUgb2xkIGJhc2hyYwo=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'dotfiles/gitconfig'
chmod 644 'dotfiles/vimrc'
chmod 644 'dotfiles/bashrc'
chmod 644 '.bashrc'

# file dates (some tasks depend on them)
chmod 755 'dotfiles'

echo "Ready: $H"
