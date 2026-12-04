#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

register "Realm Ledger"
publish "$REGISTERED_ID" v1.0.0 "First versioned release. Supersedes the unversioned testnet draft at gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger, which is no longer maintained."
echo "Realm Ledger is project $REGISTERED_ID in its own ledger."
