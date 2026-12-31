#!/usr/bin/env bash
exit 1
set -euo pipefail

planner="$(dirname "$0")/../.github/scripts/plan.sh"

git() {
  [[ "$*" == 'diff --no-renames --name-status -z base...head --' ]] || return 2
  printf '%b' "$DIFF_OUTPUT"
  return "$DIFF_EXIT"
}
export -f git

assert_plan() {
  local expected=$1 label=$2 event=$3 actual
  actual=$(DIFF_OUTPUT=$4 DIFF_EXIT=${5:-0} bash "$planner" "$event" base head)
  if [[ "$actual" != "$expected" ]]; then
    printf '%s: expected %s, got %s\n' "$label" "$expected" "$actual" >&2
    exit 1
  fi
}

docs='M\0CONTRIBUTING.md\0M\0docs/benchmarks.md\0M\0docs/header.png\0M\0docs/llms.txt\0'
code='M\0src/lib.rs\0'
assert_plan docs-only 'docs only' pull_request "$docs"
assert_plan all 'code change' pull_request "$code"
assert_plan all 'mixed change' pull_request "$docs$code"
assert_plan all 'push to main' push "$docs"
assert_plan all 'failed diff with partial output' pull_request "$docs" 1
assert_plan all 'empty diff' pull_request ''
assert_plan all 'rename' pull_request 'D\0docs/benchmarks.md\0A\0docs/llms.txt\0'
assert_plan scheduled 'schedule' schedule "$code"

for path in README.md docs/guide.md docs/agents.md docs/examples/cli.md mod/hooks/steer.ts; do
  assert_plan all "$path" pull_request "M\0$path\0"
done

printf '%s\n' 'CI plan tests passed'
