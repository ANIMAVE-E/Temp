#!/usr/bin/env bash
# Setup for DevOps Lab problem: Count Lines in Every Python File
# Usage: ./setup.sh [HOME_DIR]   (default: $HOME). It fills HOME_DIR with the starting files.
set -euo pipefail
H="${1:-$HOME}"
NOW=$(date +%s)
mkdir -p "$H"
cd "$H"

mkdir -p 'src'
mkdir -p 'src/app'
mkdir -p 'src/tests'
mkdir -p 'src/app/models'
mkdir -p "$(dirname 'src/tests/test_user.py')"
base64 -d > 'src/tests/test_user.py' <<'__B64__'
MQoyCjMKNAo1CjYKNwo4CjkKMTAKMTEKMTIK
__B64__
mkdir -p "$(dirname 'src/README.md')"
base64 -d > 'src/README.md' <<'__B64__'
MQoyCjMKNAo1CjYKNwo4CjkKMTAKMTEKMTIKMTMKMTQKMTUKMTYKMTcKMTgKMTkKMjAKMjEKMjIK
MjMKMjQKMjUKMjYKMjcKMjgKMjkKMzAKMzEKMzIKMzMKMzQKMzUKMzYKMzcKMzgKMzkKNDAKNDEK
NDIKNDMKNDQKNDUKNDYKNDcKNDgKNDkKNTAKNTEKNTIKNTMKNTQKNTUKNTYKNTcKNTgKNTkKNjAK
NjEKNjIKNjMKNjQKNjUKNjYKNjcKNjgKNjkKNzAKNzEKNzIKNzMKNzQKNzUKNzYKNzcKNzgKNzkK
ODAKODEKODIKODMKODQKODUKODYKODcKODgKODkKOTAKOTEKOTIKOTMKOTQKOTUKOTYKOTcKOTgK
OTkKMTAwCg==
__B64__
mkdir -p "$(dirname 'src/app/main.py')"
base64 -d > 'src/app/main.py' <<'__B64__'
MQoyCjMKNAo1CjYKNwo4CjkKMTAKMTEKMTIKMTMKMTQKMTUKMTYKMTcKMTgKMTkKMjAKMjEKMjIK
MjMKMjQKMjUKMjYKMjcKMjgKMjkKMzAKMzEKMzIKMzMKMzQKMzUKMzYKMzcKMzgKMzkKNDAK
__B64__
mkdir -p "$(dirname 'src/app/models/user.py')"
base64 -d > 'src/app/models/user.py' <<'__B64__'
MQoyCjMKNAo1CjYKNwo4CjkKMTAKMTEKMTIKMTMKMTQKMTUKMTYKMTcKMTgKMTkKMjAKMjEKMjIK
MjMKMjQKMjUK
__B64__

# permissions (files first, then folders from deepest up)
chmod 644 'src/tests/test_user.py'
chmod 644 'src/README.md'
chmod 644 'src/app/main.py'
chmod 644 'src/app/models/user.py'

# file dates (some tasks depend on them)
chmod 755 'src/app/models'
chmod 755 'src/tests'
chmod 755 'src/app'
chmod 755 'src'

echo "Ready: $H"
