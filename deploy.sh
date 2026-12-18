#!/bin/bash
# Publishes this folder as a GitHub Pages site: creates the repo, pushes it and switches Pages on.
# Run it again any time to publish changes.
set -euo pipefail
cd "$(dirname "$0")"
REPO=lets-rob-a-casino

command -v gh >/dev/null || { echo "The GitHub CLI isn't installed. Install it with: brew install gh"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "The GitHub CLI isn't signed in. Run: gh auth login"; exit 1; }
OWNER=$(gh api user -q .login)

[ -d .git ] || git init -q -b main
git add index.html .nojekyll README.md deploy.sh
git diff --cached --quiet || git commit -q -m "Let's rob a casino: Burgle Bros 2 pitch"

if gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$OWNER/$REPO.git"
  git push -u origin main
else
  gh repo create "$OWNER/$REPO" --public --description "Pizza Club pitch for Burgle Bros 2" --source . --remote origin --push
fi

# Switch on GitHub Pages from the main branch (a brand-new repo can take a few seconds to be ready)
for i in 1 2 3 4 5 6 7 8; do
  gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1 && break
  echo '{"source":{"branch":"main","path":"/"}}' | gh api -X POST "repos/$OWNER/$REPO/pages" --input - >/dev/null 2>&1 || true
  sleep 3
done
LOWER=$(echo "$OWNER" | tr '[:upper:]' '[:lower:]')
URL=$(gh api "repos/$OWNER/$REPO/pages" -q .html_url 2>/dev/null || echo "https://$LOWER.github.io/$REPO/")
gh repo edit "$OWNER/$REPO" --homepage "$URL" >/dev/null 2>&1 || true

echo "Publishing… this usually takes about a minute."
for i in $(seq 1 36); do
  [ "$(gh api "repos/$OWNER/$REPO/pages" -q .status 2>/dev/null || true)" = "built" ] && break
  sleep 5
done
echo ""
echo "Live at: $URL"
open "$URL" 2>/dev/null || true
