#!/usr/bin/env bash
set -euo pipefail
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$GITHUB_REF_NAME" == develop || "$GITHUB_REF_NAME" == main ]]
(cd dist && sha256sum -c SHA256SUMS)
head_sha() { gh api "repos/$GH_REPO/git/ref/heads/$1" --jq .object.sha; }
publish_release() {
  local tag="$1"
  shift
  if gh release view "$tag" >/dev/null 2>&1; then
    [[ "$(gh api "repos/$GH_REPO/git/ref/tags/$tag" --jq .object.sha)" == "$GITHUB_SHA" ]] ||
      { echo "::error::A tag existe em outro commit."; exit 1; }
    if [[ "$(gh release view "$tag" --json isDraft --jq .isDraft)" == true ]]; then
      gh release upload "$tag" dist/* --clobber
      gh release edit "$tag" --draft=false "$@"
    fi
    return
  fi
  gh release create "$tag" dist/* --target "$GITHUB_SHA" --title "ARGWS-Banking $tag" \
    --generate-notes "$@"
}
[[ "$(head_sha "$GITHUB_REF_NAME")" == "$GITHUB_SHA" ]] || { echo "Commit substituído por outra execução."; exit 0; }
if [[ "$GITHUB_REF_NAME" == develop ]]; then
  publish_release "v$VERSION-beta.$GITHUB_RUN_NUMBER" --prerelease
  if [[ "$(head_sha main)" != "$GITHUB_SHA" ]]; then
    [[ "$(head_sha develop)" == "$GITHUB_SHA" ]] || exit 0
    status=$(gh api "repos/$GH_REPO/compare/main...$GITHUB_SHA" --jq .status)
    [[ "$status" == ahead ]] || { echo "::error::main divergiu. Integre main em develop antes de promover."; exit 1; }
    gh api --method PATCH "repos/$GH_REPO/git/refs/heads/main" -f sha="$GITHUB_SHA" -F force=false >/dev/null
  fi
fi
[[ "$(head_sha main)" == "$GITHUB_SHA" ]] || exit 1
publish_release "v$VERSION" --latest
echo 'stable=true' >> "$GITHUB_OUTPUT"
