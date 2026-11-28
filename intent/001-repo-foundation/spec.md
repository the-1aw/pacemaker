# Spec: repo foundation for AI-native development
Author: the-1aw. Drafted with Claude. Status: approved by the maintainer on 2026-11-28.
Source intent: [intent.md](intent.md)
Skills applied: none (project skills are deferred to loop 002)

## Requirements
- **R1. Importable library.** `github.com/the-1aw/pacemaker` is a Go module (Go 1.27, no
  dependencies) that exposes one placeholder function with no design commitments.
- **R2. Tested API.** A test exercises the placeholder from a consumer's point of view and
  passes under the race detector.
- **R3. Local checks.** Formatting, vetting, linting and testing each run with one documented
  command, and a single command runs all of them.
- **R4. CI.** Every PR to `main` runs build, race-enabled tests and lint through one required
  status check.
- **R5. Conventions.** Conventional commits, short-lived branches, PR-only squash merges to
  `main`, a PR template and an ADR log are documented and in place.
- **R6. AI context.** A `CLAUDE.md` and a committed `.claude/settings.json` give Claude the
  project facts, commands and workflow rules.
- **R7. Claude opens PRs, never merges.** Claude pushes feature branches and opens PRs via
  `gh` using the template. It never pushes to `main` and never merges. Loop 001's own PR is
  opened this way.
- **R8. Release.** `v0.0.1` is tagged on `main` after the merge, and
  `go get github.com/the-1aw/pacemaker@v0.0.1` works from a separate module.
- **R9. Retrospective.** `retro.md` for this loop exists in `intent/001-repo-foundation/`.

## Design

### Resulting tree
The files this loop adds, as a map of the decisions below; build order belongs in the plan.
```
.
├── .claude/settings.json          # project permissions for Claude Code
├── .github/
│   ├── pull_request_template.md
│   └── workflows/ci.yml
├── .gitignore
├── .golangci.yml                  # version: "2", default linters only
├── CLAUDE.md
├── CONTRIBUTING.md                # branches, commits, PRs, ADRs
├── LICENSE                        # MIT
├── Makefile                       # thin wrapper, one target per check
├── README.md                      # + short "Development" section linking CONTRIBUTING/CLAUDE
├── docs/adr/
│   ├── 0000-template.md
│   └── 0001-record-decisions-as-adrs.md
├── doc.go                         # package doc
├── go.mod                         # module github.com/the-1aw/pacemaker, go 1.27, no deps
├── pacemaker.go                   # placeholder
├── pacemaker_test.go
├── tools/go.mod, tools/go.sum     # pins golangci-lint via the `tool` directive
└── intent/001-repo-foundation/{intent,spec,plan,retro}.md
```

### D1. Module layout: single root package (R1, R2)
`package pacemaker` at the repo root, so the import path is the module path. No `internal/`,
`pkg/` or `cmd/` yet: there is nothing to hide and no binary. Subpackages (for example, one
per backend) are a question for the rate-limiter loop.

Placeholder API, deliberately throwaway:
```go
// Placeholder exists so the module has an exported, testable symbol.
// It will be removed once the real API lands; it carries no design commitments.
func Placeholder() string { return "pacemaker" }
```
`pacemaker_test.go` uses an external test package (`package pacemaker_test`), so it calls the
API exactly as a consumer would, plus one `Example` function so `go doc` and pkg.go.dev show it.

### D2. golangci-lint pinned in a separate tools module (R3, R4)
`tools/go.mod` declares `tool github.com/golangci/golangci-lint/v2/cmd/golangci-lint` at a
pinned version (latest v2.x at implementation time), run with
`go tool -modfile=tools/go.mod golangci-lint run`.
- One pin, used the same way locally and in CI, with nothing to install by hand.
- The library's own `go.mod` stays dependency-free, so consumers never see lint deps.
- Cost: the first run compiles golangci-lint from source (about a minute, cached afterwards),
  and the golangci-lint project prefers prebuilt binaries. See concern C1.
- Rejected: `golangci-lint-action` with a version string (a second pin that can drift from
  the local one); a `tool` directive in the root module (puts lint deps in the library's go.mod).

`.golangci.yml`: `version: "2"`, default linter set, no formatters configured (gofmt is run
directly, per the intent).

### D3. Makefile as the single entry point (R3)
| Command          | Runs                                              |
|------------------|---------------------------------------------------|
| `make fmt`       | `gofmt -w .`                                      |
| `make check-fmt` | fails if `gofmt -l .` prints anything             |
| `make vet`       | `go vet ./...`                                    |
| `make lint`      | golangci-lint via the tools module                |
| `make test`      | `go test -race ./...`                             |
| `make check`     | check-fmt, vet, build, test, lint (what CI runs)  |

CI calls the same targets, so passing locally and passing in CI mean the same thing.

### D4. CI: one workflow, one stable job name (R4)
`.github/workflows/ci.yml`, triggered on `pull_request` to `main` and `push` to `main`.
A single job named `ci` on `ubuntu-latest`: checkout, then `actions/setup-go` with
`go-version-file: go.mod` and the module cache (both `go.sum` files as cache keys), then
`make check`.
- One job keeps the required status check name stable (`ci`) for branch protection.
- `permissions: contents: read`.
- Actions are pinned to major tags (`@v7` and so on). SHA pinning and Dependabot are deferred
  (carried into the retro).
- A Redis `services:` block can be added later without restructuring.

### D5. Conventions (R5)
- **Branches:** `<type>/<short-name>` (for example `chore/repo-foundation`,
  `feat/token-bucket`), short-lived, merged only via PR.
- **Commits:** Conventional Commits (`feat`, `fix`, `chore`, `docs`, `test`, `refactor`,
  `ci`, `build`, optional scope). Documented, not tool-enforced: a commit linter is an extra
  tool that doesn't clearly pay off for one developer.
- **Merges:** squash-merge only (decided by the maintainer). The PR title must be a
  conventional commit, so `main` gets one conventional commit per PR.
- **PR template:** Summary, loop/intent link, changes, how it was tested (`make check` or CI),
  decisions/ADRs touched, and a checklist (conventional title, docs updated, no unrelated
  changes).
- **ADRs:** `docs/adr/NNNN-kebab-title.md`, Nygard-style (Context, Decision, Status,
  Consequences). ADR-0001 records the practice itself. Any revision of the README's locked
  constraints requires an ADR; that is the "explicit, logged decision". Loop decisions stay in
  the loop's `spec.md` and become an ADR only if they outlive the loop.

### D6. AI context (R6, R7)
**`CLAUDE.md`** at the repo root, under one page, since Claude reads all of it at the start of
every session. It holds what a new joiner needs on day one, in the course's sections:
- **Intro:** what the project is, and that the README constraints are locked (changing them
  needs an ADR, per D5)
- **Commands:** each `make` target from D3, with an example of healthy output
- **Verifying your work:** run `make check` and paste its output before reporting any task
  complete; if a test fails, fix the code, not the test
- **Conventions:** feature branches only; never push to `main`; never merge PRs; open PRs with
  `gh pr create` filling in the template; conventional commits and PR titles
- **Architecture:** single root package (D1); `tools/` is lint tooling only
- **Workflow:** each loop lives in `intent/NNN-name/` with `intent.md`, `spec.md`, `plan.md`
  and `retro.md`. The maintainer approves intent, spec and plan, reviews and merges, and owns
  the retro; Claude drafts and implements, starting each build in plan mode.
- **Things Claude gets wrong:** starts empty. When Claude makes the same mistake twice, the
  correction goes here.

The first draft may be generated with `/init` and then cut down to these sections.

**`.claude/settings.json`**, shared and committed:
- `allow`: `make *`; `go build/test/vet/mod tidy/tool *`; `gofmt *`; read-only git
  (`status`, `diff`, `log`, `show`, `branch`); `git add/commit/switch/checkout -b`;
  `git push -u origin *`; `gh pr create/view/checks/diff *`; `gh run view/list *`
- `deny`: `git push * main`, `git push --force*`, `gh pr merge *`, `gh api * -X DELETE*`
- The deny rules are a guardrail, not the enforcement; branch protection is (D7). Personal
  overrides go in `.claude/settings.local.json`, which `.gitignore` excludes along with
  coverage output.

### D7. GitHub-side setup, done by the maintainer (R4, R5, R7)
Done while the loop's PR is open, after CI has run once so the `ci` check can be selected:
1. Settings, General: allow squash merging only; default commit message is the PR title;
   delete head branches automatically.
2. Protect `main` with a repository ruleset (C3): require a PR; require
   status check `ci` with the branch up to date; block force pushes and deletion; apply the
   rules to administrators too, so the maintainer also goes through PRs. Required approvals: 0,
   since a sole developer can't approve their own PR. Review still happens; it just isn't
   enforced by count.

### D8. Release and verification (R8)
After the merge, the maintainer pushes an annotated `v0.0.1` tag from an up-to-date `main`.
Claude then verifies the release from a scratch module outside the repo: `go get` of
`v0.0.1` succeeds and a program calling `pacemaker.Placeholder()` builds and runs. This goes
through proxy.golang.org, so it also proves the tag is publicly resolvable.

### D9. Plan and retrospective (R9)
Once this spec is accepted, the build starts in plan mode. The approved plan is committed as
`plan.md` in this folder before any code: Files that change, Order of work (citing R1–R9),
Risks (citing C1–C5), and Proof (which check covers which requirement). If the build departs
from the plan, `plan.md` is updated in the same commit.

During the loop, Claude appends raw friction notes (anything slow, confusing or repeated,
including tool and permission prompts) to `retro.md` under "Raw notes". The maintainer writes
the retro itself. The course has no retro lesson; the retro stands in for its Maintain stage.

## How each constraint in the intent is met
| Intent constraint | How it is met |
|---|---|
| Go 1.27 local toolchain; library only, no binary or service | `go 1.27` in `go.mod`, CI reads it via `go-version-file`; single root package, no `cmd/` (D1, D4) |
| Idiomatic Go: standard tooling first, extra tools only where they pay off | `gofmt`, `go vet`, `go test -race`; golangci-lint is the only extra tool, as decided in the intent; no commit linter (D2, D5) |
| No rate-limiting logic; placeholder carries no design commitments | `Placeholder()` is documented as throwaway (D1) |
| No setup choice may preclude the README's locked constraints | No subpackage layout imposed; CI job can take a Redis service container later; race detector already on (D1, D4) |
| Done: PR merged with CI green, `v0.0.1` tagged, `go get` works from another module | Required `ci` check (D7); tag and scratch-module check (D8) |
| Maintain phase out of scope, replaced by the retro | `retro.md` (D9) |
| Zero cost: GitHub Free, public repo, standard runners | `ubuntu-latest` only, no paid services or secrets (D4) |

## Open questions from the intent
All four were answered in the intent; this spec applies them:
- License: MIT. Applied in D5's file set (`LICENSE`).
- Branch protection requiring CI and a PR: yes. Applied in D7.
- golangci-lint: yes, default linters, pinned, gofmt stays the formatter. Applied in D2.
  Carried forward to the retro: enabling concurrency-related linters when rate-limiter work starts.
- Where phase artifacts live: one folder per loop, `intent/NNN-name/`, referenced from
  `CLAUDE.md`. Applied in D6. Carried forward to the retro: the `intent/` folder name.

## Areas of concern
1. **C1. How golangci-lint is pinned and installed** (owner: maintainer, resolved: tools module). The tools
   module (D2, recommended) gives one pin and no install step, but CI builds the linter from
   source. The alternative is a prebuilt binary at a pinned version: faster CI, but an install
   step locally and a second place to pin. Revisit if CI takes more than about 3 minutes.
2. **C2. Gaps in the deny patterns** (owner: maintainer, accepted). Patterns in
   `.claude/settings.json` can be bypassed by unusual command shapes. Branch protection with
   administrators included is the real gate.
3. **C3. Classic branch protection or a ruleset** (owner: maintainer, resolved: ruleset).
   Either works for D7; a repository ruleset was chosen as the newer mechanism.
4. **C4. Actions pinned to tags, not SHAs** (owner: maintainer, deferred). Acceptable for a
   playground; carried into the retro along with Dependabot.
5. **C5. No separation of duties in review** (owner: maintainer, accepted deviation). The
   course requires approval from a human code owner, and a bot approval must not count. A
   sole developer can't approve their own PR, so D7 requires 0 approvals and the maintainer's
   merge is the human gate. Claude never merges (R7) and holds no maintainer credentials
   beyond the `gh` session used to open PRs. Revisit if a second contributor joins.
