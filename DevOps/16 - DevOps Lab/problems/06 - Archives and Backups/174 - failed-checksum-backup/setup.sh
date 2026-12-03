#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find the Backup That Fails Its Checksum
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'backups'
mkdir -p "$(dirname 'backups/wed.tar.gz')"
base64 -d > 'backups/wed.tar.gz' <<'__B64__'
H4sIAN+jEWsAAytJzC1ILUpN4QIA6tj4iQkAAAA=
__B64__
mkdir -p "$(dirname 'backups/SHA256SUMS')"
base64 -d > 'backups/SHA256SUMS' <<'__B64__'
OWFjYzA2ZTRjODcxNzExOTM2YTY5NjU5ZWJlYmIwZGJlZjIwY2M0Y2RmYjc1NzdhYzA5OGQ4OTY1
YjBiMWQyNiAgbW9uLnRhci5negpmZGZiOTAzYzI3Y2Q0NjljZDcwYTNkNTQ5YmVlMWRkZDU0M2Q5
MDExMTQzYTQ3NTU4NTZjNTU5YzNkODU1YzMxICB0aHUudGFyLmd6CmQ1NGY0NGM1MTg3OTY1ODZh
MWQzMmY3ZDQzNTNmZGRmNTAxMTBiYTNkMDJiMDI5YjM1ODAzMmM4OWVhOTg2ZGYgIHR1ZS50YXIu
Z3oKMmRjZWRhNTZlZmIyZWMxYjQ4YmY2ZjhkMDg1NWIzYjRiNWQ3ZTdlNWVlOGJjYTBmYTU5MTNm
YzA3MWFiODQ5YSAgd2VkLnRhci5nego=
__B64__
mkdir -p "$(dirname 'backups/tue.tar.gz')"
base64 -d > 'backups/tue.tar.gz' <<'__B64__'
H4sIAN+jEWsAA0tJLElUSMsvUigpTeUCAMPnjyINAAAA
__B64__
mkdir -p "$(dirname 'backups/mon.tar.gz')"
base64 -d > 'backups/mon.tar.gz' <<'__B64__'
H4sIAN+jEWsAA0tJLElUSMsvUsjNz+MCALsA2/0NAAAA
__B64__
mkdir -p "$(dirname 'backups/thu.tar.gz')"
base64 -d > 'backups/thu.tar.gz' <<'__B64__'
H4sIAN+jEWsAA0tJLElUSMsvUijJKOUCALHFs3wNAAAA
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'backups/wed.tar.gz'
chmod 644 'backups/SHA256SUMS'
chmod 644 'backups/tue.tar.gz'
chmod 644 'backups/mon.tar.gz'
chmod 644 'backups/thu.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'backups'

echo "Ready: $H"
