#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

OLD_ID=${OLD_ID:?Set OLD_ID to the ID of the example project to retire}

echo "Retires example project $OLD_ID and links a fictional successor. Permanent; not idempotent." >&2
register "EXAMPLE: Oak Library 2"
NEW_ID=$REGISTERED_ID
publish "$NEW_ID" demo-v2 "Example only: successor to the Oak Library example; not a real migration." gno.land/r/example/oaklibrary2 https://example.org/oak-library/demo-v2

output=$(call -func Retire -args "$OLD_ID")
printf '%s\n' "$output" >&2
grep -q 'OK!' <<< "$output" || { echo "Retire was not confirmed." >&2; exit 1; }

output=$(call -func Replace -args "$OLD_ID" -args "$NEW_ID")
printf '%s\n' "$output" >&2
grep -q 'OK!' <<< "$output" || { echo "Replace was not confirmed." >&2; exit 1; }
render_contains "project/$OLD_ID" ":project/$NEW_ID" || { echo "Successor link not visible." >&2; exit 1; }
echo "Project $OLD_ID retired; successor is project $NEW_ID."
