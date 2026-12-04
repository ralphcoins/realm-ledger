# Shared helpers for the example scripts. Sourced, not executed.

REALM=${REALM:-gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2}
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

render_contains() {
  local path=$1 text=$2 attempt
  for attempt in 1 2 3 4 5 6 7 8 9 10; do
    if gnokey query vm/qrender -remote "$RPC" -data "$REALM:$path" 2>/dev/null | grep -Fq -- "$text"; then
      return 0
    fi
    sleep 3
  done
  return 1
}

register() {
  local name=$1 output id
  echo "Registering $name" >&2
  output=$(call -func Register -args "$name")
  printf '%s\n' "$output" >&2
  id=$(printf '%s\n' "$output" | sed -nE 's/.*\(([0-9]+) int\).*/\1/p' | head -n 1)
  if [[ ! "$id" =~ ^[1-9][0-9]*$ ]] || ! grep -q 'OK!' <<< "$output"; then
    echo "Could not confirm registration; stop and inspect chain state before retrying." >&2
    exit 1
  fi
  REGISTERED_ID=$id
}

# publish ID VERSION NOTE [REALM_PATH [SOURCE_URL]]
# Without the optional arguments the notice points at this realm and its repository.
publish() {
  local id=$1 version=$2 note=$3 target=${4:-$REALM} source=${5:-https://github.com/ralphcoins/realm-ledger} output
  output=$(call -func Publish -args "$id" -args "$version" -args "$target" \
    -args "$source" -args "$note")
  printf '%s\n' "$output" >&2
  if ! grep -q 'OK!' <<< "$output" || ! render_contains "project/$id" "\`$version\`"; then
    echo "Could not confirm the notice in rendered chain state; inspect project $id before retrying." >&2
    exit 1
  fi
}
