# CLAUDE.md

## Intro
Pacemaker is a Go library for a system design exercise: rate limiting algorithms behind a shared
interface, with in-memory and shared-store backends, measured for accuracy, memory and latency.
It is not production code. The constraints in `README.md` are **locked**: changing one requires an
ADR (see `docs/adr/0001-record-decisions-as-adrs.md`). Never edit them as a side effect of other work.

## Commands
| Command          | Does                                  |
|------------------|---------------------------------------|
| `make fmt`       | `gofmt -w .`                          |
| `make check-fmt` | fails listing files that need gofmt   |
| `make vet`       | `go vet ./...`                        |
| `make build`     | `go build ./...`                      |
| `make test`      | `go test -race ./...`                 |
| `make lint`      | golangci-lint pinned in `tools/go.mod`|
| `make check`     | all of the above except `fmt` (= CI)  |

Healthy `make check` output:
```
go vet ./...
go build ./...
go test -race ./...
ok  	github.com/the-1aw/pacemaker	1.015s
go tool -modfile=tools/go.mod golangci-lint run
0 issues.
```

## Verifying your work
Run `make check` and paste its output before reporting any task complete. If a test fails, fix the
code, not the test, unless the test itself is what's wrong and you say so.

## Conventions
- Work on feature branches named `<type>/<short-name>`. Never push to `main`.
- Never merge PRs. Push the branch and open the PR with `gh pr create`, filling in
  `.github/pull_request_template.md`. The maintainer reviews and merges.
- Commits and PR titles are Conventional Commits; PRs are squash-merged, so the title is what lands on `main`.
- Details in `CONTRIBUTING.md`.

## Architecture
- Single root package `pacemaker`; the import path is the module path. No `internal/`, `pkg/` or `cmd/` yet.
- The library's `go.mod` has no dependencies. `tools/` is a separate module for lint tooling only.
- `Placeholder()` is throwaway and carries no design commitments.

## Workflow
Each loop lives in `intent/NNN-name/` with `intent.md`, `spec.md`, `plan.md` and `retro.md`.
- The maintainer approves intent, spec and plan, reviews and merges PRs, and writes the retro.
- Claude drafts the artifacts and implements, starting each build in plan mode. The approved plan
  is committed as `plan.md` before any code; if the build departs from it, update `plan.md` in the same commit.
- During a loop, append friction (anything slow, confusing or repeated) to `retro.md` under "Raw notes".

## Things Claude gets wrong
- Writing dependency, tool or GitHub Action versions from memory. Look up the current version first
  (`gh api repos/<owner>/<repo>/releases/latest`, `go list -m -versions <module>`).
