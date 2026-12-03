#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract into a Specific Directory
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'downloads'
mkdir -p "$(dirname 'downloads/site.tar.gz')"
base64 -d > 'downloads/site.tar.gz' <<'__B64__'
H4sIAJyeEWsAA+3VSwrCMBSF4YxdRVaQh03SSXETrkCt0IJasQqKuHdbHVgFEYRUxf+bNKSFe+HA
qdIiOtNIvRfGhmBD53kjrE+MS2w6TFxzf3ktffzVhNjV28lGyj5GfSOly1U+36tiu1zEmtEGHJx7
nr8N9/lbY30qpIm1UNef558VdjQuqnWmm8Pg09ugb0rP6jryP+CN/m8/p/97cM1/OSlXqjnEmfG6
/81j/zszpP/7MK3ygzyeaH4AAAAAAAAAAAAA+HFnNLEP2gAoAAA=
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'downloads/site.tar.gz'

# file dates (some tasks depend on them)
chmod 755 'downloads'

echo "Ready: $H"
