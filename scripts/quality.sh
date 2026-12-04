#!/usr/bin/env bash
set -euo pipefail

mode=${1:-}
case "$mode" in
  fmt | chk) ;;
  *)
    printf 'Usage: quality.sh {fmt|chk}\n' >&2
    exit 2
    ;;
esac

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

md_options=(--wrap 88)
sh_options=(-ln bash -i 2 -ci)

collect_files() {
  local pattern
  for pattern in "$@"; do
    find . \
      \( -name .git -o -name .devenv -o -name .direnv -o -name target -o -name backups \) -prune -o \
      -type f -name "$pattern" -print0
  done
}

mapfile -d '' -t md_files < <(collect_files '*.md' '*.markdown')
mapfile -d '' -t sh_files < <(collect_files '*.sh' '*.bash' '.envrc')

status=0

if ((${#md_files[@]})); then
  if [[ $mode == fmt ]]; then
    mdformat "${md_options[@]}" "${md_files[@]}"
  else
    mdformat --check "${md_options[@]}" "${md_files[@]}" || status=1
  fi
fi

if ((${#sh_files[@]})); then
  if [[ $mode == fmt ]]; then
    shfmt "${sh_options[@]}" -w "${sh_files[@]}"
  else
    shfmt "${sh_options[@]}" -d "${sh_files[@]}" || status=1
  fi
  shellcheck "${sh_files[@]}" || status=1
fi

if [[ $mode == fmt ]]; then
  cargo fmt --all
else
  cargo fmt --all -- --check || status=1
  cargo clippy --all-targets --all-features -- -D warnings || status=1
fi

exit "$status"
