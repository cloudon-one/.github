#!/usr/bin/env bash
# Read default branches only. Never check out or execute code from consumers.
set -euo pipefail
repos=$(gh api --paginate 'orgs/cloudon-one/repos?type=public&per_page=100' \
  --jq '.[] | [.name, .disabled, .archived] | @tsv')
[[ -n "$repos" ]] || exit 2
status=0
while IFS=$'\t' read -r repo disabled archived; do
  if [[ $disabled == true || $archived == true ]]; then
    echo "Inactive: $repo"
    continue
  fi
  api="repos/cloudon-one/$repo"
  files=$(gh api --paginate "$api/actions/workflows?per_page=100" \
    --jq '.workflows[] | select(.state == "active") | .path')
  found=false
  while IFS= read -r file; do
    [[ $file == .github/workflows/*.yml || $file == .github/workflows/*.yaml ]] || continue
    body=$(gh api -H 'Accept: application/vnd.github.raw+json' "$api/contents/$file")
    if grep -Eq '^[[:space:]-]*uses:[[:space:]]+cloudon-one/git-security-scanner-public@[[:xdigit:]]{40}([[:space:]]|$)' <<<"$body" ||
       { [[ $repo == git-security-scanner-public ]] && grep -Eq '^[[:space:]-]*uses:[[:space:]]+\./$' <<<"$body"; }; then
      found=true
      break
    fi
  done <<<"$files"
  if [[ $found == true ]]; then
    echo "Declared: $repo"
  else
    echo "Missing: $repo"
    status=1
  fi
done <<<"$repos"
exit "$status"
