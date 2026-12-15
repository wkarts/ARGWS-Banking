#!/usr/bin/env bash
set -euo pipefail
if [[ -z "$PACKAGIST_USERNAME" || -z "$PACKAGIST_TOKEN" ]]; then
  echo "::notice::Configure PACKAGIST_USERNAME e PACKAGIST_TOKEN e execute o workflow Packagist na main."
  exit 0
fi
[[ "$GITHUB_REPOSITORY" == 'wkarts/ARGWS-Banking' && "$GITHUB_REF_NAME_TARGET" == 'main' && "$(git rev-parse HEAD)" == "$GITHUB_SHA" ]] || exit 1
repo="https://github.com/$GITHUB_REPOSITORY"
status=$(curl -sS -o "$RUNNER_TEMP/package.json" -w '%{http_code}' https://packagist.org/packages/argws/banking.json)
case "$status" in
  200) jq -e --arg repo "$repo" '(.package.repository | ascii_downcase | sub("\\.git$";"")) == ($repo | ascii_downcase)' "$RUNNER_TEMP/package.json" >/dev/null
       endpoint=update-package ;;
  404) endpoint=create-package ;;
  *) echo "Falha ao consultar Packagist ($status)" >&2; exit 1 ;;
esac
curl -fsS --max-time 60 -X POST -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $PACKAGIST_USERNAME:$PACKAGIST_TOKEN" \
  --data "$(jq -nc --arg repository "$repo" '{repository:$repository}')" \
  "https://packagist.org/api/$endpoint"
