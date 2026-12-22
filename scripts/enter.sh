#!/usr/bin/env bash
# Open a shell in the image with the given folder (default: parent of eda-env) mounted at /work.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
work="$(cd "${1:-$here/..}" && pwd)"
exec docker run --rm -it -v "$work:/work" -w /work eda-env:latest bash
