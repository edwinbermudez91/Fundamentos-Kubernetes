#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ${GITHUB_ACTIONS:-} == true && ${RUNNER_OS:-} == Linux ]] &&
    ! dpkg -s libjpeg-dev zlib1g-dev libwebp-dev >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y --no-install-recommends libjpeg-dev zlib1g-dev libwebp-dev
fi
# Solo Pillow se compila, desde el commit corregido y con SHA-256 fijado.
# Evitar que el backend descargue dependencias de compilación sin verificar.
python -m pip install --require-hashes --only-binary=:all: -r build.txt
python -m pip install --require-hashes --only-binary=:all: --no-build-isolation -r requirements.txt "$@"
python -c 'from PIL import features; assert all(features.check(f) for f in ("jpg", "zlib", "webp"))'
