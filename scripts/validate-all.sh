#!/usr/bin/env bash
# Runs `terraform init -backend=false` + `terraform validate` in every folder containing .tf files.
# Needs internet (to download providers) but NO cloud credentials and creates NO resources.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
while IFS= read -r dir; do
  # skip folders that are only used as child modules (they have no provider config of their own)
  echo "=== $dir"
  ( cd "$dir" && terraform init -backend=false -input=false -no-color >/dev/null && terraform validate -no-color ) || fail=1
done < <(find "$ROOT" -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)
exit $fail
