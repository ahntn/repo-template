#!/usr/bin/env bash
# Run once in a clone of a repo made from this template. Safe to run again.
# Applies what GitHub templates do not copy: settings, dev branch, ruleset.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo "Bootstrapping $repo"

gh repo edit "$repo" --enable-merge-commit --enable-squash-merge \
  --enable-rebase-merge=false --delete-branch-on-merge=false
echo "- merge settings applied"

git config core.hooksPath .githooks
echo "- pre-push hook on"

if gh api "repos/$repo/branches/dev" >/dev/null 2>&1; then
  echo "- dev branch exists"
else
  sha=$(gh api "repos/$repo/git/ref/heads/main" -q .object.sha)
  gh api "repos/$repo/git/refs" -f ref=refs/heads/dev -f sha="$sha" >/dev/null
  echo "- dev branch created from main"
fi

# Private repos on the free plan reject rulesets.
if ! existing=$(gh api "repos/$repo/rulesets" -q '.[].name' 2>&1); then
  case $existing in
    *"Upgrade to GitHub"*)
      echo "- ruleset SKIPPED: needs a public repo or GitHub Pro. main is unprotected."
      exit 0 ;;
    *) echo "$existing" >&2; exit 1 ;;
  esac
fi

if grep -qx 'protect-main' <<<"$existing"; then
  echo "- ruleset exists"
  exit 0
fi

gh api "repos/$repo/rulesets" --input - >/dev/null <<'JSON'
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["refs/heads/main"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false,
        "allowed_merge_methods": ["merge"]
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [{ "context": "check" }]
      }
    }
  ]
}
JSON
echo "- ruleset protect-main created"
