#!/usr/bin/env bash
# Setup for DevOps Lab problem: Find the Line Number of a Setting
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'etc'
mkdir -p "$(dirname 'etc/sshd_config')"
base64 -d > 'etc/sshd_config' <<'__B64__'
IyBzc2hkX2NvbmZpZyBmb3Igd2ViLTAxClBvcnQgMjIKQWRkcmVzc0ZhbWlseSBhbnkKTGlzdGVu
QWRkcmVzcyAwLjAuMC4wCgojIEF1dGhlbnRpY2F0aW9uCkxvZ2luR3JhY2VUaW1lIDJtClN0cmlj
dE1vZGVzIHllcwojUGVybWl0Um9vdExvZ2luIHByb2hpYml0LXBhc3N3b3JkCk1heEF1dGhUcmll
cyA0Ck1heFNlc3Npb25zIDEwCgpQdWJrZXlBdXRoZW50aWNhdGlvbiB5ZXMKQXV0aG9yaXplZEtl
eXNGaWxlIC5zc2gvYXV0aG9yaXplZF9rZXlzCgojIEhhcmRlbmVkIGJ5IHRoZSBzZWN1cml0eSB0
ZWFtClBlcm1pdFJvb3RMb2dpbiBubwpQYXNzd29yZEF1dGhlbnRpY2F0aW9uIG5vClBlcm1pdEVt
cHR5UGFzc3dvcmRzIG5vCkNoYWxsZW5nZVJlc3BvbnNlQXV0aGVudGljYXRpb24gbm8KVXNlUEFN
IHllcwpYMTFGb3J3YXJkaW5nIG5vClByaW50TW90ZCBubwpDbGllbnRBbGl2ZUludGVydmFsIDMw
MApTdWJzeXN0ZW0gc2Z0cCAvdXNyL2xpYi9vcGVuc3NoL3NmdHAtc2VydmVyCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'etc/sshd_config'

# file dates (some tasks depend on them)
chmod 755 'etc'

echo "Ready: $H"
