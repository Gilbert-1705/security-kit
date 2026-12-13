# Security Kit

My baseline for GitHub repositories: secret, dependency and code scanning in
CI, a local scan, Dependabot with a cooldown, a security policy and a review
checklist. The CI checks run as **central reusable workflows** in this
repository; each project calls them with a short caller, pinned to a commit.
`scripts/check-drift.sh` shows where a project has moved away from the kit.

German guide: [docs/SETUP.de.md](docs/SETUP.de.md)

## Contents

| Path | Purpose |
|---|---|
| `.github/workflows/reusable-security.yml` | Central security workflow: Gitleaks (history), Trivy (dependencies, misconfiguration, secrets), Semgrep (`p/default`, metrics off). Fails if a scanner finds something or cannot run. Read-only token, images pinned by digest, no report uploads. |
| `.github/workflows/reusable-commit-messages.yml` | Central check: refuses `Claude-Session` trailers in pull requests. |
| `template/.github/workflows/security.yml`, `commit-messages.yml` | Callers for a project, pinned to a release of this kit. |
| `template/.github/dependabot.yml` | GitHub Actions and the kit's workflows weekly, 7-day cooldown, CodeQL actions grouped. |
| `template/.pre-commit-config.yaml` | Gitleaks before every commit. |
| `template/scripts/security-review.sh` | The CI scanners locally, read-only. |
| `template/.gitignore` | Base rules; add the project's own below them. |
| `template/SECURITY.md` | Policy with private vulnerability reporting; replace the `REPLACE` note. |
| `profiles/pcl/` | Additions for Prusa Connect Local extensions (CodeQL, pnpm hardening). |
| `docs/GLOBAL_SECURITY_INSTRUCTIONS.md` | Standing instructions for an AI assistant working on the repositories (German). |
| `docs/SECURITY_REVIEW_CHECKLIST.md` | Review procedure and report format (German). |
| `scripts/install-tools-macos.sh` | Installs the scanners on macOS, Semgrep in the pinned version. |
| `scripts/check-drift.sh` | Compares a project with the kit. |

## How the central workflows run

A caller in the project looks like this:

```yaml
jobs:
  security:
    uses: Gilbert-1705/security-kit/.github/workflows/reusable-security.yml@<commit-sha> # v2.1.0
    permissions:
      contents: read
```

Everything runs in the project: `actions/checkout` fetches the project's code,
and the token keeps the caller's permissions, which a called workflow can only
lower. No secrets are passed. The pin is a full commit SHA, never a branch or
tag, so a change in this repository reaches a project only through a pull
request there (opened by Dependabot) that I review and merge.

## New repository

1. Create the repository as **private**.
2. Copy `template/` into its root (`cp -R template/. /path/to/repo/`) and adapt
   `SECURITY.md`, the project part of `.gitignore` and the Dependabot ecosystems.
3. For a PCL extension add the files from `profiles/pcl/`.
4. `pre-commit install`, then `scripts/security-review.sh`.
5. On GitHub:
   - Settings → Actions → General: token read-only; allow GitHub's actions and
     `Gilbert-1705/security-kit/.github/workflows/*`; require actions pinned to a full SHA.
   - Ruleset for `main`: no deletion, no force push, required checks
     `security / Secret, dependency and SAST scans` and the project's CI jobs.
   - Private vulnerability reporting, Dependabot alerts and security updates,
     secret scanning with push protection, malware alerts.
6. Public only after a full review with `docs/SECURITY_REVIEW_CHECKLIST.md`.

## Check a repository

```sh
scripts/check-drift.sh /path/to/repo
```

Checks that the callers pin a commit of this kit that is not older than the
latest release, that `security-review.sh` and `.pre-commit-config.yaml` equal
the template, the `.gitignore` rules, `SECURITY.md`, `LICENSE`, Dependabot
cooldown and CodeQL group, and for every workflow: actions pinned to a SHA,
top-level permissions, no `pull_request_target`, checkout without persisted
credentials. Run it from an up-to-date clone of this kit (`git pull --tags`).

## Updating the kit

1. Change the reusable workflow or template, record it in `CHANGELOG.md`.
2. Pins that Dependabot does not update – the Gitleaks and Trivy image digests
   and the Semgrep version (also in `install-tools-macos.sh`) – are maintained
   by hand, with the same 7-day wait before a new version.
3. After a green run on `main`, tag the release (`vX.Y.Z`) and point the
   template callers to it.
4. Dependabot opens a pull request in every project once the release is
   older than the cooldown; review and merge it there.

## Limits

Scanners miss things and report false positives; a green run is no proof of
security. `.gitignore` does not protect files that are already tracked. A
secret that was ever committed must be revoked, not only removed. Whoever
controls this repository controls the checks of every project that calls it:
protect `main` and the account accordingly.

## License

MIT, see [LICENSE](LICENSE).
