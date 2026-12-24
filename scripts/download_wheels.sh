#!/usr/bin/env bash
# Download Windows AMD64 / CPython 3.14 wheels for the offline payload,
# then verify they are installable offline (dry-run, no-index).
set -euo pipefail
cd /home/z/my-project/work
W=wheels-win
rm -rf "$W"
pip download -r reqs-win.txt \
  --platform win_amd64 --python-version 3.14 --abi cp314 \
  --only-binary=:all: --implementation cp \
  -d "$W" 2>&1 | tail -5
echo "WHEEL_COUNT=$(ls "$W" | wc -l)"
# Include pip itself (universal wheel) for offline repair/bootstrap
pip download pip --no-deps --only-binary=:all: -d "$W" 2>&1 | tail -1
echo "TOTAL=$(ls "$W" | wc -l)"
# Offline install dry-run validation (must resolve with --no-index)
pip install --dry-run --no-index --no-deps \
  --platform win_amd64 --python-version 3.14 --abi cp314 \
  --implementation cp --only-binary=:all: \
  --find-links "$W" -r reqs-win.txt 2>&1 | tail -3
echo VALIDATE_DONE
