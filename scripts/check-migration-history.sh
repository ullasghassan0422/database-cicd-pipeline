#!/usr/bin/env bash

set -euo pipefail

BASE_SHA="${BASE_SHA:?Base commit SHA is required}"

echo "========================================"
echo "Historical Migration Integrity Check"
echo "========================================"

echo "Base commit: $BASE_SHA"

git cat-file -e "${BASE_SHA}^{commit}"

checked=0
failed=0

file_list=$(mktemp)

trap 'rm -f "$file_list"' EXIT

git ls-tree -r -z --name-only "$BASE_SHA" \
  -- migrations/ > "$file_list"

while IFS= read -r -d '' file; do

    if [[ "$file" != *.sql ]]; then
        continue
    fi

    checked=$((checked + 1))

    echo "Checking: $file"

    if [[ ! -f "$file" || -L "$file" ]]; then
        echo "ERROR: Migration deleted, renamed or replaced: $file"
        failed=$((failed + 1))
        continue
    fi

    original_checksum=$(
        git show "${BASE_SHA}:${file}" |
        sha256sum |
        awk '{print $1}'
    )

    current_checksum=$(
        sha256sum < "$file" |
        awk '{print $1}'
    )

    if [[ "$original_checksum" != "$current_checksum" ]]; then

        echo "ERROR: Historical migration modified"
        echo "File: $file"
        echo "Original checksum: $original_checksum"
        echo "Current checksum:  $current_checksum"

        failed=$((failed + 1))

    else
        echo "PASS: $file unchanged"
    fi

done < "$file_list"

echo "========================================"
echo "Migrations checked: $checked"
echo "Validation failures: $failed"
echo "========================================"

if [[ "$checked" -eq 0 ]]; then
    echo "ERROR: No historical SQL migrations found"
    exit 1
fi

if [[ "$failed" -gt 0 ]]; then
    echo "Migration integrity validation FAILED"
    echo "Create a new versioned migration instead."
    exit 1
fi

echo "All historical migrations are unchanged."
echo "Migration integrity validation PASSED"
