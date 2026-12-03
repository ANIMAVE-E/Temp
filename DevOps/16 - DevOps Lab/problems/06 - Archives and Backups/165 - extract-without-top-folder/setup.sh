#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract Without the Top-Level Folder
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/app-1.2.0.tar.gz')"
base64 -d > 'downloads/app-1.2.0.tar.gz' <<'__B64__'
H4sIAK+eEWsAA+3VvQ6CMBQF4M4+BS8g9r9P4OCiiSbuxTiQGDGgg29vYbCBGEkMLUTOtxC63CaH
c7G325KlPKUrEgx1jFKEMq055f7pEaYElYIZrrQ7N1xQkqhwV/Ie1d2WSRJj1BTZd/6XPAv0DfyQ
vzEa+cfQzv9UlOe0KgaeUQespfySv2znzxjXgiR04Ht8NPP8XeqLse8A4/H9z/LrVPY/a46w/yNo
5+/eAszo3/+mm7+q88f+D8+lbssnfgFz5ft/XO8Pm902wIz+/utu/7mR6H8MTfaoPwAAAAAAAAAA
AADAX3kBPiWtKwAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/app-1.2.0.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
