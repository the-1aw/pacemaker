# Contributing

## Local checks
All checks run through `make`; CI runs `make check`, so a local pass means a CI pass.

| Command          | What it does                                      |
|------------------|---------------------------------------------------|
| `make fmt`       | format code with `gofmt -w .`                     |
| `make check-fmt` | fail if any file needs `gofmt`                    |
| `make vet`       | `go vet ./...`                                    |
| `make build`     | `go build ./...`                                  |
| `make test`      | `go test -race ./...`                             |
| `make lint`      | golangci-lint, pinned in `tools/go.mod`           |
| `make check`     | all of the above except `fmt`                     |

The first `make lint` compiles golangci-lint from source, which takes a while; later runs use the cache.

## Branches
`<type>/<short-name>`, for example `chore/repo-foundation` or `feat/token-bucket`. Keep branches
short-lived. Nothing is pushed to `main` directly; every change lands through a PR.

## Commits and PR titles
[Conventional Commits](https://www.conventionalcommits.org/): `feat`, `fix`, `chore`, `docs`, `test`,
`refactor`, `ci`, `build`, with an optional scope, for example `feat(store): add redis backend`.
PRs are squash-merged, and the PR title becomes the commit on `main`, so the title must follow the
same format.

## Pull requests
Open PRs against `main` and fill in the template. The `ci` check must pass before merging.

## Decisions (ADRs)
Decisions that outlive a single loop are recorded in `docs/adr/NNNN-kebab-title.md`, using
[`0000-template.md`](docs/adr/0000-template.md). Changing any of the README's locked constraints
requires an ADR. Decisions scoped to one loop stay in that loop's `intent/NNN-name/spec.md`.

## Loops
Work is organised in loops. Each loop has a folder `intent/NNN-name/` with `intent.md`, `spec.md`,
`plan.md` and `retro.md`. See [CLAUDE.md](CLAUDE.md) for how the loop works.
