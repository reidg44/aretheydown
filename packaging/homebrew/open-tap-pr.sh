#!/usr/bin/env bash
# Open a PR on reidg44/homebrew-tap that sets Formula/aretheydown.rb to the
# given file. Run by .github/workflows/release.yml with GH_TOKEN set to an app
# token for the tap only.
#
#   open-tap-pr.sh <tag> <formula-file>
#
# Commits go through the API, so GitHub signs them. Safe to rerun: it reuses
# the branch and PR of an earlier run for the same tag.
set -euo pipefail

tag="${1:?usage: open-tap-pr.sh <tag> <formula-file>}"
file="${2:?usage: open-tap-pr.sh <tag> <formula-file>}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad tag '$tag'" >&2; exit 1; }

repo=reidg44/homebrew-tap
path=Formula/aretheydown.rb
branch="aretheydown-$tag"
release_url="https://github.com/reidg44/aretheydown/releases/tag/$tag"

if ! gh api "repos/$repo/git/ref/heads/$branch" >/dev/null 2>&1; then
  main_sha=$(gh api "repos/$repo/git/ref/heads/main" --jq .object.sha)
  gh api "repos/$repo/git/refs" -f ref="refs/heads/$branch" -f sha="$main_sha" >/dev/null
fi

# The file's blob on the branch, empty if the formula is new.
old_sha=$(gh api "repos/$repo/contents/$path?ref=$branch" --jq .sha 2>/dev/null || true)
gh api -X PUT "repos/$repo/contents/$path" \
  -f message="aretheydown $tag" \
  -f content="$(base64 <"$file" | tr -d '\n')" \
  -f branch="$branch" \
  ${old_sha:+-f sha="$old_sha"} >/dev/null

existing=$(gh api "repos/$repo/pulls?head=reidg44:$branch&state=open" --jq '.[0].html_url // empty')
if [ -n "$existing" ]; then
  echo "PR already open: $existing"
  exit 0
fi

body="Updates \`aretheydown\` to $tag ($release_url).

Before approving, check:
- the URLs point at $release_url assets
- each sha256 matches that release's SHA256SUMS
- optional: \`gh attestation verify <archive> -R reidg44/aretheydown\`

Opened by aretheydown's release workflow."

gh api "repos/$repo/pulls" \
  -f title="aretheydown $tag" \
  -f head="$branch" \
  -f base=main \
  -f body="$body" \
  --jq .html_url
