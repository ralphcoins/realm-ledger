#!/usr/bin/env bash
set -euo pipefail

REALM=${REALM:-gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger}
RPC=https://rpc.onyx.testnets.gno.land:443
KEY=${KEY:?Set KEY to your testnet-only gnokey name}
HOME_DIR=${GNOKEY_HOME:?Set GNOKEY_HOME to your testnet-only keybase directory}
PASS_FILE=${PASSWORD_FILE:?Set PASSWORD_FILE to a private file containing your testnet key password}

if [[ ! -r "$PASS_FILE" ]]; then
  echo "Password file is not readable" >&2
  exit 1
fi

call() {
  gnokey maketx call -home "$HOME_DIR" -insecure-password-stdin \
    -pkgpath "$REALM" -chainid onyx-1 -remote "$RPC" \
    -gas-fee 100000ugnot -gas-wanted 100000000 "$@" "$KEY" < "$PASS_FILE"
}

seed() {
  local name=$1 note=$2 output id
  echo "Registering $name" >&2
  output=$(call -func Register -args "$name")
  printf '%s\n' "$output" >&2
  id=$(printf '%s\n' "$output" | sed -nE 's/.*\(([0-9]+) int\).*/\1/p' | head -n 1)
  if [[ ! "$id" =~ ^[1-9][0-9]*$ ]] || ! grep -q 'OK!' <<< "$output"; then
    echo "Could not confirm registration; stop and inspect chain state before retrying." >&2
    exit 1
  fi
  output=$(call -func Publish -args "$id" -args "demo-v1" -args "$REALM" \
    -args "https://github.com/ralphcoins/realm-ledger" -args "$note")
  printf '%s\n' "$output" >&2
  if ! grep -q 'OK!' <<< "$output" || ! gnokey query vm/qrender -remote "$RPC" \
    -data "$REALM:project/$id" | grep -Fq 'demo-v1'; then
    echo "Could not confirm the notice in rendered chain state; inspect project $id before retrying." >&2
    exit 1
  fi
  echo "Example project $id created."
}

echo "Creates three permanent, explicitly fictional examples on Onyx. Re-running is not idempotent." >&2
seed "EXAMPLE: Harbour Board" "Example only: sample board migration; not a real project release."
seed "EXAMPLE: Oak Library" "Example only: illustrates a library upgrade announcement."
seed "EXAMPLE: Lantern Tools" "Example only: demonstrates a maintainer release notice."
