# Changelog

## 2.0.0 – 2026-12-13

First version as a repository of its own. Brings the kit up to the state of
the PCL repositories, which had moved ahead of it.

- **Layout:** files to copy are in `template/` at their target paths;
  `profiles/pcl/` holds the additions for Prusa Connect Local extensions;
  guides in `docs/`.
- **security.yml:** `actions/checkout` v7.0.1 (was v4.2.2). Semgrep 1.188.0
  with `--config p/default --metrics=off` (was 1.186.0, `--config auto`):
  fixed rules, no project metadata sent to Semgrep.
- **security-review.sh:** same Semgrep rule set as CI.
- **dependabot.yml:** GitHub Actions only, with a 7-day cooldown and one
  group for `github/codeql-action`; other ecosystems as a commented example
  (was: pip, npm and docker always on, no cooldown).
- **SECURITY.md:** points to private vulnerability reporting instead of an
  e-mail placeholder.
- **New:** `commit-messages.yml` refuses `Claude-Session` trailers in pull requests.
- **New:** `scripts/check-drift.sh` compares a repository with the template.
- **New:** the kit checks itself (`kit-check.yml`) and runs its own security workflow.
- **install-tools-macos.sh:** installs Semgrep in the pinned version; the
  versions file is optional.

### Known

- `security-review.sh` line 11: `cd "$ROOT"` without `|| exit` (ShellCheck
  SC2164). Harmless, the path comes from `git rev-parse` right before; fixed
  in the next release together with a rollout to the repositories.

## 1.x – 2026-11-21

Folder `_security-kit/` in the local workspace, not versioned.
