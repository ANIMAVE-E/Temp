#!/usr/bin/env bash
# Setup for DevOps Lab problem: Update the Image Tag and Replicas
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'k8s'
mkdir -p "$(dirname 'k8s/deployment.yaml')"
base64 -d > 'k8s/deployment.yaml' <<'__B64__'
YXBpVmVyc2lvbjogYXBwcy92MQpraW5kOiBEZXBsb3ltZW50Cm1ldGFkYXRhOgogIG5hbWU6IHNo
b3AtYXBpCnNwZWM6CiAgcmVwbGljYXM6IDIKICB0ZW1wbGF0ZToKICAgIHNwZWM6CiAgICAgIGNv
bnRhaW5lcnM6CiAgICAgICAgLSBuYW1lOiBhcGkKICAgICAgICAgIGltYWdlOiByZWdpc3RyeS5l
eGFtcGxlL215YXBwOjEuMC4zCg==
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'k8s/deployment.yaml'

# file dates (some tasks depend on them)
chmod 755 'k8s'

echo "Ready: $H"
