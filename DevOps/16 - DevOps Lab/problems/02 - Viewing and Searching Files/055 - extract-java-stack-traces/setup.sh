#!/usr/bin/env bash
# Setup for DevOps Lab problem: Extract Java Stack Traces
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/orders.log')"
base64 -d > 'logs/orders.log' <<'__B64__'
MjAyNi0xMC0wNyAxMTowMDowMSBJTkZPIE9yZGVyU2VydmljZSBzdGFydGVkCjIwMjYtMTAtMDcg
MTE6MDA6MDcgRVJST1IgamF2YS5sYW5nLk51bGxQb2ludGVyRXhjZXB0aW9uOiBjdXN0b21lciBp
cyBudWxsCglhdCBjb20uc2hvcC5vcmRlcnMuT3JkZXJTZXJ2aWNlLnBsYWNlKE9yZGVyU2Vydmlj
ZS5qYXZhOjg4KQoJYXQgY29tLnNob3Aub3JkZXJzLk9yZGVyQ29udHJvbGxlci5jcmVhdGUoT3Jk
ZXJDb250cm9sbGVyLmphdmE6NDEpCglhdCBjb20uc2hvcC53ZWIuRGlzcGF0Y2hlci5oYW5kbGUo
RGlzcGF0Y2hlci5qYXZhOjEyMCkKMjAyNi0xMC0wNyAxMTowMDowOSBJTkZPIHJlcXVlc3Qgc2Vy
dmVkCjIwMjYtMTAtMDcgMTE6MDA6MTUgSU5GTyByZXF1ZXN0IHNlcnZlZAoyMDI2LTEwLTA3IDEx
OjAwOjIyIEVSUk9SIGphdmEuc3FsLlNRTFRpbWVvdXRFeGNlcHRpb246IHF1ZXJ5IHRpbWVkIG91
dCBhZnRlciAzMHMKCWF0IGNvbS5zaG9wLmRiLlBvb2wucXVlcnkoUG9vbC5qYXZhOjIxMCkKCWF0
IGNvbS5zaG9wLm9yZGVycy5PcmRlclJlcG9zaXRvcnkuZmluZChPcmRlclJlcG9zaXRvcnkuamF2
YTo1NykKCWF0IGNvbS5zaG9wLm9yZGVycy5PcmRlclNlcnZpY2UuZ2V0KE9yZGVyU2VydmljZS5q
YXZhOjMzKQoyMDI2LTEwLTA3IDExOjAwOjMwIElORk8gY2FjaGUgcmVmcmVzaGVkCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/orders.log'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
