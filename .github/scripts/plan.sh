#!/usr/bin/env bash
set -euo pipefail

only_skippable_paths() {
  local status path
  local saw_change=false

  while IFS= read -r -d '' status; do
    if [[ "$status" != M ]] || ! IFS= read -r -d '' path; then
      return 1
    fi
    case "$path" in
      CONTRIBUTING.md|docs/benchmarks.md|docs/header.png|docs/llms.txt) saw_change=true ;;
      *) return 1 ;;
    esac
  done

  [[ "$saw_change" == true && -z "$status" ]]
}

case "${1:-}" in
  schedule) echo scheduled ;;
  pull_request)
    # With rename detection off, every rename appears as an addition and deletion.
    if [[ -n "${2:-}" && -n "${3:-}" ]] &&
      git diff --no-renames --name-status -z "$2...$3" -- | only_skippable_paths; then
      echo docs-only
    else
      echo all
    fi
    ;;
  *) echo all ;;
esac
