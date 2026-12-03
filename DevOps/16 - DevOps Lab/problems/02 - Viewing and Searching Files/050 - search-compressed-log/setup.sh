#!/usr/bin/env bash
# Setup for DevOps Lab problem: Search Inside a Compressed Log
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'logs'
mkdir -p "$(dirname 'logs/old.log.gz')"
base64 -d > 'logs/old.log.gz' <<'__B64__'
H4sIAHWcEWsAA3XXPW5UQRCF0ZxVzBLe7f9eAEgkWPIOLAwSAkFAxO5BkPFOpyUH/bnsqTOvL78e
ebz/8O7p8fPX94+PH1/fvP4Zlfuo3kftPur30biP5n207qP9ePv8/PT8b/b55cu3T69/57nuPxtE
BBVBRtARhAQlQUrW6eEbv2nEFG0EMQUxBTEFMQUxZR4eXrCdgpiKmIqYqr8vxFTEVMTUcXh4xXoq
YipiGmIaYhpimv5bENP64eEN62mIaYhpiOmI6YjpiOmI6e3w8I71dMR0xHTEdMQMxAzEDMSMenj4
wHqGPs4QMxAzEDMQMxEzETPL4eET65mImYiZ+nBGzETMRMxCzMrh4QvrWYhZiFmIWYhZOjWIWYjZ
1+HhG+vZiNmI2YjZiNmI2YjZOpzny6nTeel2Xjqel67npfN56X5eOqCXLuh1PKEXFhWLQFk0AVFA
FZAFdEFOtzTBxiIaRDaIcBDpIOJB5IMICCmno5qilckIERIiJURMiJwQQSGSQurpuqZqZcJCpIWI
C5EXIjBEYojIkHY6s2lamdQQsSFyQwSHSA4RHSI7pJ/ubTrZrSz5IQJEJIiIEJEhIkRknA5vhlYm
R0SQiCQRUSKyRISJSBOZpwucqZUJFJEoIlJEpohQEakiYkXW6RRnaWWSRUSLyBYRLiJdRLyIfJF1
vMlbKxMxImNEyIiUETEjckYEjezz11p+r/0v6zf/c1hiahAAAA==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'logs/old.log.gz'

# file dates (some tasks depend on them)
chmod 755 'logs'

echo "Ready: $H"
