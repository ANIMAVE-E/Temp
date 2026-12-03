#!/usr/bin/env bash
# Setup for DevOps Lab problem: List Every IP in a Firewall Log
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/firewall.log')"
base64 -d > 'logs/firewall.log' <<'__B64__'
RFJPUCBJTj1ldGgwIFNSQz0yMDMuMC4xMTMuOSBEU1Q9MTAuMC4wLjUgUFJPVE89VENQIERQVD0y
MgpEUk9QIElOPWV0aDAgU1JDPTE5OC41MS4xMDAuMjMgRFNUPTEwLjAuMC41IFBST1RPPVRDUCBE
UFQ9MzM4OQpBQ0NFUFQgSU49ZXRoMCBTUkM9MTAuMC4wLjEyIERTVD0xMC4wLjAuNSBQUk9UTz1U
Q1AgRFBUPTQ0MwpEUk9QIElOPWV0aDAgU1JDPTIwMy4wLjExMy45IERTVD0xMC4wLjAuNyBQUk9U
Tz1UQ1AgRFBUPTIyCkFDQ0VQVCBJTj1ldGgwIFNSQz0xOTIuMTY4LjEuMTUgRFNUPTEwLjAuMC43
IFBST1RPPVRDUCBEUFQ9ODAKRFJPUCBJTj1ldGgwIFNSQz0xOTguNTEuMTAwLjIzIERTVD0xMC4w
LjAuNSBQUk9UTz1VRFAgRFBUPTUzCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/firewall.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
