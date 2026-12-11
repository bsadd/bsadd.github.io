#!/usr/bin/env bash
# Build the static departmental copy (served at cse.buet.ac.bd/bsadd/) into a directory.
# Usage: ./build-csebuet.sh <output-dir>   then replace the csebuet branch contents with it.
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?usage: $0 <output-dir>}"
bundle check >/dev/null 2>&1 || bundle install
bundle exec jekyll build --config _config.yml,_config_csebuet.yml -d "$OUT"
