#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

register "Realm Ledger"
publish "$REGISTERED_ID" v2.0.0 "Second release. Adds read-only getters (Count, Find, Latest, Status), relative links and stricter name and link checks. Supersedes the v1 deployment and the unversioned draft; neither is maintained."
echo "Realm Ledger is project $REGISTERED_ID in its own ledger."
