#!/usr/bin/env bash
# integration_test.sh - runs the CLI against the real PostgreSQL database.
# The system must be running first: ./scripts/start.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIS="$ROOT/sis"
ID=990001

passed=0
total=0

# Stop if a real student already uses the test id, so the test never
# deletes someone else's record.
existing="$("$SIS" list)"
if grep -qw "$ID" <<< "$existing"; then
    echo "A student with id $ID already exists. Change ID in this script first." >&2
    exit 1
fi

# Remove the test student, so a failed run leaves no data behind.
cleanup() {
    "$SIS" delete --id "$ID" >/dev/null 2>&1 || true
}
trap cleanup EXIT

# check <name> <expected text> <command...>
check() {
    local name="$1" expected="$2"
    shift 2
    local output
    output="$("$@" 2>&1 || true)"
    total=$((total + 1))
    if [[ "$output" == *"$expected"* ]]; then
        passed=$((passed + 1))
        echo "  ok   $name"
    else
        echo "  FAIL $name"
        echo "       expected: $expected"
        echo "       got:      $output"
    fi
}

check "add a student" "Added student $ID." \
    "$SIS" add --id "$ID" --name Test --surname User --dept CSE --email "it$ID@school.edu"
check "list shows the new student" "it$ID@school.edu" \
    "$SIS" list
check "duplicate id is rejected" "already exists" \
    "$SIS" add --id "$ID" --name X --surname Y --dept Z --email "other$ID@school.edu"
check "invalid email is rejected" "email must look like" \
    "$SIS" add --id 990002 --name X --surname Y --dept Z --email bad
check "update changes the email" "Updated student $ID." \
    "$SIS" update --id "$ID" --email "new$ID@school.edu"
check "list shows the updated email" "new$ID@school.edu" \
    "$SIS" list
check "id with trailing letters is rejected" "--id must be a number" \
    "$SIS" delete --id "${ID}abc"
check "update of a missing id is reported" "No student with id 990099" \
    "$SIS" update --id 990099 --dept EEE
check "delete the student" "Deleted student $ID." \
    "$SIS" delete --id "$ID"
check "deleted student is gone" "No student with id $ID" \
    "$SIS" delete --id "$ID"

echo
echo "$passed/$total integration tests passed."
[[ "$passed" -eq "$total" ]]
