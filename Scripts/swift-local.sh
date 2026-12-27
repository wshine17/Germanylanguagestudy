#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export CLANG_MODULE_CACHE_PATH="$PWD/.work/clang"
export SWIFTPM_MODULECACHE_OVERRIDE="$CLANG_MODULE_CACHE_PATH"
mkdir -p .work/clang .work/spm/cache .work/spm/conf .work/spm/security
command="$1"
shift
exec swift "$command" --disable-sandbox \
  --cache-path "$PWD/.work/spm/cache" \
  --config-path "$PWD/.work/spm/conf" \
  --security-path "$PWD/.work/spm/security" "$@"
