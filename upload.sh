#!/usr/bin/env bash
set -e

export GH_PAGER=""

OWNER="zachdai"
REPO="zachdai.github.io"

gh repo delete "$OWNER/$REPO" --yes 2>/dev/null || true
gh repo create "$OWNER/$REPO" --public

# Try switching Pages to Actions workflow before first push so legacy Jekyll doesn't trigger
gh api \
  --method POST \
  "repos/$OWNER/$REPO/pages" \
  -f build_type=workflow >/dev/null 2>&1 || true

rm -rf .git
git init
git add .
git commit -m "Initial commit"

git branch -M main
git remote add origin "https://github.com/$OWNER/$REPO.git"

git push -u origin main

gh api \
  --method POST \
  "repos/$OWNER/$REPO/pages" \
  -f build_type=workflow >/dev/null 2>&1 || \
gh api \
  --method PUT \
  "repos/$OWNER/$REPO/pages" \
  -f build_type=workflow >/dev/null

# If GitHub still auto-triggered legacy Jekyll build on push, wait for it to finish
# then re-run Hugo Deploy so Hugo is guaranteed to be the final live deployment.
sleep 6
LEGACY_ID=$(gh run list -R "$OWNER/$REPO" --limit 5 --json databaseId,name \
  --jq '.[] | select(.name == "pages build and deployment") | .databaseId' | head -n 1)

if [ -n "$LEGACY_ID" ]; then
  echo "Waiting for legacy Pages build ($LEGACY_ID) to finish before final Hugo deploy..."
  gh run watch "$LEGACY_ID" -R "$OWNER/$REPO" >/dev/null 2>&1 || true
  gh workflow run deploy.yml -R "$OWNER/$REPO"
fi