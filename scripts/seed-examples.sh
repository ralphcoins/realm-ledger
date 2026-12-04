#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

seed() {
  register "$1"
  publish "$REGISTERED_ID" demo-v1 "$2"
  echo "Example project $REGISTERED_ID created."
}

echo "Creates three permanent, explicitly fictional examples on Onyx. Re-running is not idempotent." >&2
seed "EXAMPLE: Harbour Board" "Example only: sample board migration; not a real project release."
seed "EXAMPLE: Oak Library" "Example only: illustrates a library upgrade announcement."
seed "EXAMPLE: Lantern Tools" "Example only: demonstrates a maintainer release notice."
