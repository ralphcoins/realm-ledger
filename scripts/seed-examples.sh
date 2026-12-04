#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# Example notices point at gno.land/r/example/... and https://example.org/...,
# which are not real deployments or pages, so no example links to a real project.
seed() {
  register "$1"
  publish "$REGISTERED_ID" demo-v1 "$2" "$3" "$4"
  echo "Example project $REGISTERED_ID created."
}

echo "Creates three permanent, explicitly fictional examples on Onyx. Re-running is not idempotent." >&2
seed "EXAMPLE: Harbour Board" "Example only: sample board migration; not a real project release." gno.land/r/example/harbourboard https://example.org/harbour-board/demo-v1
seed "EXAMPLE: Oak Library" "Example only: illustrates a library upgrade announcement." gno.land/r/example/oaklibrary https://example.org/oak-library/demo-v1
seed "EXAMPLE: Lantern Tools" "Example only: demonstrates a maintainer release notice." gno.land/r/example/lanterntools https://example.org/lantern-tools/demo-v1
