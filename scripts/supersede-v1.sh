#!/usr/bin/env bash
set -euo pipefail
# Marks the v1 deployment as superseded in its own ledger. Permanent; not idempotent.
V1=gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v1
REALM=$V1
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

publish 1 superseded "Superseded by the v2 deployment. Use the realm at the path below; this one is frozen and no longer maintained." "${V2:-gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2}"
output=$(call -func Retire -args 1)
printf '%s\n' "$output" >&2
grep -q 'OK!' <<< "$output" || { echo "Retire was not confirmed." >&2; exit 1; }
echo "Project 1 in the v1 ledger is retired and points to v2."
