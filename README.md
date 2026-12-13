# Security Kit

My baseline for public GitHub repositories: secret, dependency and code
scanning in CI, a local scan, Dependabot with a cooldown, a security policy and
a review checklist. Every repository gets a copy of the files in `template/`;
`scripts/check-drift.sh` shows where a repository has moved away from them.

German guide: [docs/SETUP.de.md](docs/SETUP.de.md)

## Contents

| Path | Purpose |
|---|---|
| `template/.github/workflows/security.yml` | Gitleaks (history), Trivy (dependencies, misconfiguration, secrets), Semgrep (`p/default`, metrics off). Fails if a scanner finds something or cannot run. Read-only token, images pinned by digest, no report uploads. |
| `template/.github/workflows/commit-messages.yml` | Refuses `Claude-Session` trailers in pull requests. |
| `template/.github/dependabot.yml` | GitHub Actions weekly, 7-day cooldown, CodeQL actions grouped. |
| `template/.pre-commit-config.yaml` | Gitleaks before every commit. |
| `template/scripts/security-review.sh` | The CI scanners locally, read-only. |
| `template/.gitignore` | Base rules; add the project's own below them. |
| `template/SECURITY.md` | Policy with private vulnerability reporting; replace the `REPLACE` note. |
| `profiles/pcl/` | Additions for Prusa Connect Local extensions (CodeQL, pnpm hardening). |
| `docs/GLOBAL_SECURITY_INSTRUCTIONS.md` | Standing instructions for an AI assistant working on the repositories (German). |
| `docs/SECURITY_REVIEW_CHECKLIST.md` | Review procedure and report format (German). |
| `scripts/install-tools-macos.sh` | Installs the scanners on macOS, Semgrep in the pinned version. |
| `scripts/check-drift.sh` | Compares a repository with `template/`. |

## New repository

1. Create the repository as **private**.
2. Copy `template/` into its root (`cp -R template/. /path/to/repo/`) and adapt
   `SECURITY.md`, the project part of `.gitignore` and the Dependabot ecosystems.
3. For a PCL extension add the files from `profiles/pcl/`.
4. `pre-commit install`, then `scripts/security-review.sh`.
5. On GitHub: Actions token read-only and actions pinned to full SHAs;
   ruleset for `main` (no deletion, no force push, required checks);
   private vulnerability reporting, Dependabot alerts and security updates,
   secret scanning with push protection, malware alerts.
6. Public only after a full review with `docs/SECURITY_REVIEW_CHECKLIST.md`.

## Check a repository

```sh
scripts/check-drift.sh /path/to/repo
```

Byte-identical: `security.yml`, `security-review.sh`, `.pre-commit-config.yaml`.
Checked for essentials: `.gitignore` rules, `SECURITY.md`, `LICENSE`,
Dependabot cooldown and CodeQL group, and for every workflow: actions pinned
to a SHA, top-level permissions, no `pull_request_target`, checkout without
persisted credentials.

## Updating the kit

Change `template/` first, then the kit's own copies (the kit runs its own
security workflow). `kit-check.yml` fails while they differ. Pins that
Dependabot does not update – the Gitleaks and Trivy image digests and the
Semgrep version (also in `install-tools-macos.sh`) – are maintained by hand,
with the same 7-day wait before a new version. Record each change in
`CHANGELOG.md`, tag a release, then roll it out to the repositories.

## Limits

Scanners miss things and report false positives; a green run is no proof of
security. `.gitignore` does not protect files that are already tracked. A
secret that was ever committed must be revoked, not only removed.

## License

MIT, see [LICENSE](LICENSE).
