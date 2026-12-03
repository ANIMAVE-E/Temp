#!/usr/bin/env bash
# Setup for DevOps Lab problem: Trace One Request Across Services
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/orders.log')"
base64 -d > 'logs/orders.log' <<'__B64__'
MjAyNi0xMC0wN1QwOToxNDowMi4xODBaIG9yZGVycyByZXEtMWEyYiBvcmRlciBjcmVhdGVkIGlk
PTUwMDEKMjAyNi0xMC0wN1QwOToxNDowNS40MDFaIG9yZGVycyByZXEtN2YzYSBvcmRlciBjcmVh
dGVkIGlkPTUwMDIKMjAyNi0xMC0wN1QwOToxNDowNi45NTBaIG9yZGVycyByZXEtN2YzYSBvcmRl
ciBtYXJrZWQgZmFpbGVkIGlkPTUwMDIK
__B64__
mkdir -p "$(dirname 'logs/payments.log')"
base64 -d > 'logs/payments.log' <<'__B64__'
MjAyNi0xMC0wN1QwOToxNDowMi4zMDBaIHBheW1lbnRzIHJlcS0xYTJiIGNoYXJnZSBvayBhbW91
bnQ9NDAuMDAKMjAyNi0xMC0wN1QwOToxNDowNS42MTJaIHBheW1lbnRzIHJlcS03ZjNhIGNoYXJn
ZSBkZWNsaW5lZCBhbW91bnQ9MTI5Ljk5CjIwMjYtMTAtMDdUMDk6MTQ6MDYuMTAxWiBwYXltZW50
cyByZXEtN2YzYSByZXRyeSBkZWNsaW5lZCBhbW91bnQ9MTI5Ljk5Cg==
__B64__
mkdir -p "$(dirname 'logs/gateway.log')"
base64 -d > 'logs/gateway.log' <<'__B64__'
MjAyNi0xMC0wN1QwOToxNDowMi4xMTBaIGdhdGV3YXkgcmVxLTFhMmIgUE9TVCAvY2hlY2tvdXQg
MjAyCjIwMjYtMTAtMDdUMDk6MTQ6MDUuMzIwWiBnYXRld2F5IHJlcS03ZjNhIFBPU1QgL2NoZWNr
b3V0IDIwMgoyMDI2LTEwLTA3VDA5OjE0OjA5LjAwNFogZ2F0ZXdheSByZXEtOTljZCBHRVQgL2Nh
cnQgMjAwCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/orders.log'
chmod 644 'logs/payments.log'
chmod 644 'logs/gateway.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
