#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Files by Extension
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'assets'
mkdir -p 'assets/js'
mkdir -p 'assets/css'
mkdir -p 'assets/img'
mkdir -p 'assets/img/icons'
mkdir -p "$(dirname 'assets/css/print.css')"
: > 'assets/css/print.css'
mkdir -p "$(dirname 'assets/css/main.css')"
: > 'assets/css/main.css'
mkdir -p "$(dirname 'assets/img/hero.png')"
: > 'assets/img/hero.png'
mkdir -p "$(dirname 'assets/img/icons/cart.svg')"
: > 'assets/img/icons/cart.svg'
mkdir -p "$(dirname 'assets/img/icons/user.svg')"
: > 'assets/img/icons/user.svg'
mkdir -p "$(dirname 'assets/img/icons/search.svg')"
: > 'assets/img/icons/search.svg'
mkdir -p "$(dirname 'assets/img/logo.png')"
: > 'assets/img/logo.png'
mkdir -p "$(dirname 'assets/img/bg.png')"
: > 'assets/img/bg.png'
mkdir -p "$(dirname 'assets/js/charts.js')"
: > 'assets/js/charts.js'
mkdir -p "$(dirname 'assets/js/app.js')"
: > 'assets/js/app.js'
mkdir -p "$(dirname 'assets/js/vendor.js')"
: > 'assets/js/vendor.js'

# permissions (files first, then folders from deepest up)
chmod 644 'assets/css/print.css'
chmod 644 'assets/css/main.css'
chmod 644 'assets/img/hero.png'
chmod 644 'assets/img/icons/cart.svg'
chmod 644 'assets/img/icons/user.svg'
chmod 644 'assets/img/icons/search.svg'
chmod 644 'assets/img/logo.png'
chmod 644 'assets/img/bg.png'
chmod 644 'assets/js/charts.js'
chmod 644 'assets/js/app.js'
chmod 644 'assets/js/vendor.js'

# file dates (some tasks depend on them)
chmod 755 'assets/img/icons'
chmod 755 'assets/img'
chmod 755 'assets/css'
chmod 755 'assets/js'
chmod 755 'assets'

echo "Ready: $H"
