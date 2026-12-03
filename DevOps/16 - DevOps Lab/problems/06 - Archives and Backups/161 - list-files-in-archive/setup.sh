#!/usr/bin/env bash
# Setup for DevOps Lab problem: List Only the Files in an Archive
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/configs.tar.gz')"
base64 -d > 'downloads/configs.tar.gz' <<'__B64__'
H4sIAKSeEWsAA+3W6wqCMBwF8H3uKfYEtquL3qaLmVAqzqKI3j2NRBOkC86izg9E3JcNjueviyRe
RaEdE4dYwWhNGPd9bnh9rxGuJVOSG6FUsW6UloRql4eq7Gw+yygdYqtvtLjlH4dRfHD0FrycP2fa
+Mh/CPf52ygPvHKp1z3KgP1rrh35c9HKXygmCGW9nqLDn+dvg2wfZPR0Hn36JPAJVf9naersH+CN
+S8kvv+DaOZfXN5xu+l9j8fzX7byL58w/4eQJlk+pRM2YfgA/KNm/5dzJ/V/ov+83X9Zzn/03711
Yov+L+doPwAAAAAAAAAAAADA77gA9yjYUwAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/configs.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
