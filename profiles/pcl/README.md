# Profile: Prusa Connect Local extensions

Additions for extensions of Prusa Connect Local (PCL): a Go module built
against the PCL SDK and a Svelte page built against PCL's TypeScript and
component libraries. Both come from the PCL source tree, which the Makefile
clones into `.core` (`CORE_COMMIT`, checked against `CORE_SHA`).

| File | Copy to | Notes |
|---|---|---|
| `codeql.yml` | `.github/workflows/codeql.yml` | Go (manual build after `make core-sdk`), JavaScript/TypeScript, Actions. Needs a `core-sdk` target in the Makefile; without one, use the clone-and-check step from the CI. Set a cron minute of its own. |
| `pnpm-workspace.yaml` | `ui/pnpm-workspace.yaml` | Supply-chain settings `blockExoticSubdeps` and `minimumReleaseAge` (7 days). Merge into the existing file, keep the `link:`/`file:` overrides of the project. `trustPolicy` stays off, the reason is in the file. |

## Also for PCL extensions

- **Dependabot: GitHub Actions only.** `go.mod` (`replace` to `./.core/sdk`)
  and `ui/pnpm-lock.yaml` (`link:` to `.core`) cannot be resolved by
  Dependabot. Those dependencies follow `CORE_COMMIT` and are reviewed by hand.
  Dependabot security updates for `/ui` fail for the same reason; that is expected.
- **`.gitignore` project part:** `.core`, the local binary, `release/`,
  `*.tar.gz`, `ui/node_modules/`, `ui/dist/`.
- **CI:** a job for the Go module (vet, tests with `-race`, cross-build of the
  platforms in `module.yaml`) and a job for the page (`make core`,
  `make check` with `svelte-check --fail-on-warnings`, `make ui-build`).
  Make both required checks in the `main` ruleset, next to
  “security / Secret, dependency and SAST scans”. The session-link check runs
  through the kit's `commit-messages.yml` caller, not as a job in `ci.yml`.
- **Marketplace:** release and dry-run workflows use the builder
  `prusa3d/prusa-connect-marketplace-publish`, pinned to its commit, with
  `permissions: {}` at the top and `id-token`/`attestations: write` only in the job.
