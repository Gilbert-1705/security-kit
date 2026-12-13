#!/usr/bin/env bash
# Compares a repository with the kit's template and reports drift.
# Read-only: no network, no writes. Runs with the bash 3.2 that ships with macOS.
#
# Usage: scripts/check-drift.sh [path-to-repository]   (default: current directory)
# Exit code: 0 = no drift, 1 = drift found, 2 = usage error.
set -uo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$KIT/template"
REPO="${1:-.}"
[ -d "$REPO" ] || { echo "No such directory: $REPO" >&2; exit 2; }
REPO="$(cd "$REPO" && pwd)"

drift=0
pass()  { printf 'PASS   %s\n' "$1"; }
fail()  { printf 'DRIFT  %s\n' "$1"; drift=1; }

echo "Kit:        $KIT ($(git -C "$KIT" describe --tags --always 2>/dev/null || echo 'no git'))"
echo "Repository: $REPO"
echo

# 1. Files that must be byte-identical to the template.
for f in .github/workflows/security.yml scripts/security-review.sh .pre-commit-config.yaml; do
  if [ ! -f "$REPO/$f" ]; then
    fail "$f is missing"
  elif cmp -s "$TPL/$f" "$REPO/$f"; then
    pass "$f identical to the template"
  else
    fail "$f differs from the template (diff \"$TPL/$f\" \"$REPO/$f\")"
  fi
done

# 2. .gitignore must contain every rule of the template (project rules may follow).
if [ ! -f "$REPO/.gitignore" ]; then
  fail ".gitignore is missing"
else
  missing_rules="$(grep -v '^[[:space:]]*#' "$TPL/.gitignore" | sed '/^[[:space:]]*$/d' | sort -u \
    | comm -23 - <(sort -u "$REPO/.gitignore") | tr '\n' ' ')"
  if [ -z "$missing_rules" ]; then
    pass ".gitignore contains all template rules"
  else
    fail ".gitignore lacks template rules: $missing_rules"
  fi
fi

# 3. Files that are adapted per project: check the essentials only.
if [ -f "$REPO/SECURITY.md" ] && grep -q 'Report a vulnerability' "$REPO/SECURITY.md"; then
  if grep -q 'REPLACE' "$REPO/SECURITY.md"; then
    fail "SECURITY.md still holds a REPLACE placeholder"
  else
    pass "SECURITY.md points to private vulnerability reporting"
  fi
else
  fail "SECURITY.md missing or without private vulnerability reporting"
fi

if [ -f "$REPO/LICENSE" ]; then pass "LICENSE present"; else fail "LICENSE is missing"; fi

DB="$REPO/.github/dependabot.yml"
if [ ! -f "$DB" ]; then
  fail ".github/dependabot.yml is missing"
else
  ecos="$(grep -cE '^[[:space:]]*-[[:space:]]*package-ecosystem:' "$DB")"
  cools="$(grep -cE '^[[:space:]]*default-days:[[:space:]]*[0-9]+' "$DB")"
  if grep -qE 'package-ecosystem:[[:space:]]*"?github-actions' "$DB"; then
    pass "Dependabot watches github-actions"
  else
    fail "Dependabot does not watch github-actions"
  fi
  if [ "$ecos" -gt 0 ] && [ "$ecos" = "$cools" ]; then
    pass "Dependabot cooldown on all $ecos ecosystem(s)"
  else
    fail "Dependabot cooldown on $cools of $ecos ecosystem(s)"
  fi
  if [ -f "$REPO/.github/workflows/codeql.yml" ]; then
    if grep -q 'github/codeql-action\*' "$DB"; then
      pass "Dependabot groups the CodeQL actions"
    else
      fail "codeql.yml present, but Dependabot does not group github/codeql-action*"
    fi
  fi
fi

# 4. Rules for every workflow file.
WF="$REPO/.github/workflows"
if [ -d "$WF" ]; then
  if grep -lq 'Claude-Session' "$WF"/*.yml 2>/dev/null; then
    pass "a workflow refuses Claude-Session trailers"
  else
    fail "no workflow refuses Claude-Session trailers (template/.github/workflows/commit-messages.yml)"
  fi
  for w in "$WF"/*.yml "$WF"/*.yaml; do
    [ -f "$w" ] || continue
    name="workflows/$(basename "$w")"
    unpinned="$(grep -E '^[[:space:]]*(-[[:space:]]*)?uses:' "$w" | grep -vE '@[0-9a-f]{40}([[:space:]]|$)' | grep -vE 'uses:[[:space:]]*\./' || true)"
    if [ -z "$unpinned" ]; then
      pass "$name: all actions pinned to a commit SHA"
    else
      fail "$name: actions not pinned to a commit SHA: $(echo "$unpinned" | sed 's/^[[:space:]]*//' | tr '\n' ' ')"
    fi
    if grep -qE '^permissions:' "$w"; then
      pass "$name: top-level permissions set"
    else
      fail "$name: no top-level permissions"
    fi
    if grep -qE 'pull_request_target|workflow_run' "$w"; then
      fail "$name: uses pull_request_target or workflow_run"
    fi
    co="$(grep -c 'actions/checkout@' "$w")"; pc="$(grep -c 'persist-credentials: false' "$w")"
    if [ "$co" -gt "$pc" ]; then
      fail "$name: $co checkout(s), only $pc with persist-credentials: false"
    elif [ "$co" -gt 0 ]; then
      pass "$name: checkout without persisted credentials"
    fi
  done
else
  fail ".github/workflows is missing"
fi

echo
if [ "$drift" -eq 0 ]; then
  echo "RESULT: no drift"
else
  echo "RESULT: drift found"
fi
exit "$drift"
