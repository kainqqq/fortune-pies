#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: check-commit-msg.sh COMMIT_MSG_FILE\n' >&2
  exit 2
fi

if [[ ! -f $1 ]]; then
  printf 'Commit message file not found: %s\n' "$1" >&2
  exit 2
fi

convco check --from-stdin --strip <"$1"
