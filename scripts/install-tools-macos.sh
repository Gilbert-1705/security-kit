#!/usr/bin/env bash
# Installs the scanners the kit uses on macOS (Homebrew, pipx) and prints
# their versions. Semgrep is pinned to the version in the security workflow,
# so a local scan uses the same engine as CI.
#
# Usage: scripts/install-tools-macos.sh [versions-file]
# With a file argument the versions are also written to that file.
set -euo pipefail

SEMGREP_VERSION="1.188.0"   # keep equal to .github/workflows/reusable-security.yml
LOG_FILE="${1:-}"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is not installed. Set it up first: https://brew.sh" >&2
  exit 1
fi

echo "==> Homebrew packages (installed ones are skipped)"
for pkg in git gitleaks trivy pre-commit pipx; do
  if brew list --formula "$pkg" >/dev/null 2>&1; then
    echo "    $pkg: already installed"
  else
    brew install "$pkg"
  fi
done

echo "==> Semgrep $SEMGREP_VERSION, isolated through pipx"
pipx ensurepath >/dev/null 2>&1 || true
export PATH="$HOME/.local/bin:$PATH"
if command -v semgrep >/dev/null 2>&1 && [ "$(semgrep --version 2>/dev/null)" = "$SEMGREP_VERSION" ]; then
  echo "    semgrep: $SEMGREP_VERSION already installed"
else
  pipx install --force "semgrep==$SEMGREP_VERSION"
fi

echo "==> Versions"
report() {
  echo "# Tool versions – $(date '+%Y-%m-%d %H:%M')"
  echo "macOS: $(sw_vers -productVersion)"
  for cmd in "git --version" "gitleaks version" "trivy --version" "semgrep --version" "pre-commit --version"; do
    read -r -a argv <<< "$cmd"
    tool="${argv[0]}"
    if command -v "$tool" >/dev/null 2>&1; then
      echo "$tool: $("${argv[@]}" 2>&1 | head -n 1)"
    else
      echo "$tool: NOT FOUND"
    fi
  done
}
if [ -n "$LOG_FILE" ]; then
  report | tee "$LOG_FILE"
else
  report
fi
