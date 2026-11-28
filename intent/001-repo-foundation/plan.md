# Plan: loop 001, repo foundation
Author: the-1aw. Drafted with Claude. Status: approved by the maintainer on 2026-11-28.
Source spec: [spec.md](spec.md) (approved 2026-11-28)

## Context
The spec for loop 001 is approved. This plan turns it into ordered, checkable work on branch
`chore/repo-foundation`. The loop artifacts are already committed there (1cc226d, not pushed).
Once approved, this plan is committed as `intent/001-repo-foundation/plan.md` before any code (D9).
Greenfield repo: today it has only `README.md` and `intent/`, so there is no code to reuse.

Facts checked while planning: local Go is go1.27.4; latest golangci-lint is **v2.15.0**;
latest `actions/checkout` is v7.0.1 and `actions/setup-go` is v7.1.0;
`the-1aw/pacemaker` is public, default branch `main`, `gh` is authenticated.

## Files that change
Matches the spec's resulting tree exactly. Only `README.md` already exists (it gets a short
"Development" section; the locked constraints are not touched).

## Order of work
One conventional commit per step, all on `chore/repo-foundation`. `make check` must pass from step 3 onward.

0. **`docs(intent): add loop 001 plan`**: this file as `plan.md`. In the same commit, change the spec D4 example
   from `@v5` to `@v7`, and add a retro raw note: versions were written from memory instead of looked up, and the
   maintainer caught it at plan review.
1. **`build: add go module and placeholder API`** (R1, R2): `go.mod` (`module github.com/the-1aw/pacemaker`, `go 1.27`),
   `doc.go`, `pacemaker.go` (`Placeholder()` per D1), `pacemaker_test.go` (`package pacemaker_test`:
   `TestPlaceholder` + `ExamplePlaceholder` with `// Output: pacemaker`), `LICENSE` (MIT, 2026, the-1aw),
   `.gitignore` (`.claude/settings.local.json`, `*.out`, `coverage.*`).
2. **`build: pin golangci-lint in a tools module`** (R3): `tools/go.mod` with
   `go get -tool github.com/golangci/golangci-lint/v2/cmd/golangci-lint@v2.15.0` run from `tools/`, giving `tools/go.sum`;
   `.golangci.yml` with `version: "2"` and nothing else.
3. **`build: add Makefile with check targets`** (R3): targets from the D3 table, plus `build` (`go build ./...`),
   which `check` needs. All targets are `.PHONY`. `check-fmt` fails with the list of offending files.
4. **`ci: add ci workflow`** (R4): `.github/workflows/ci.yml` per D4: `actions/checkout@v7`, `actions/setup-go@v7`
   (latest majors, checked via `gh api .../releases/latest` on 2026-11-28: v7.0.1 and v7.1.0),
   `go-version-file: go.mod`, `make check`, `permissions: contents: read`, job id and name `ci`.
   `cache-dependency-path` lists only `tools/go.sum`, because the root `go.sum` doesn't exist while there are no
   deps. A comment says to add it when the first dependency lands.
5. **`docs: add contributing guide, PR template and ADR log`** (R5): `CONTRIBUTING.md`,
   `.github/pull_request_template.md`, `docs/adr/0000-template.md`, `docs/adr/0001-record-decisions-as-adrs.md`,
   README "Development" section.
6. **`chore: add CLAUDE.md and shared Claude settings`** (R6): `CLAUDE.md` in the D6 sections, under one page.
   "Healthy output" examples are pasted from real `make` runs. `.claude/settings.json` with the D6 allow/deny lists.
7. **Push and open the PR** (R7): `git push -u origin chore/repo-foundation`, then `gh pr create` with the template
   filled in. Title: `chore: set up repo foundation for AI-native development`. Claude stops there and does not merge.
8. **Maintainer gates** (D7, R8): after the first CI run, the maintainer configures the merge settings and the `main`
   ruleset (requires `ci`, admins included), reviews, squash-merges, and pushes the annotated `v0.0.1` tag.
9. **Release check** (D8, R8): Claude runs `go get github.com/the-1aw/pacemaker@v0.0.1` in a scratch module under the
   scratchpad, builds and runs a program that prints `pacemaker.Placeholder()`, and reports the output.
10. **Retro notes** (R9): through every step, Claude appends friction to `retro.md` "Raw notes". Notes from after
    the merge go into the next PR, or the maintainer folds them into the retro.

If the build departs from this plan, `plan.md` is updated in the same commit.

## Risks
- **C1:** building the linter from source is slow. Time the first CI run and note it in the retro; revisit if it
  takes more than about 3 minutes. If v2.15.0 won't build with go1.27, use the newest v2.x that does and record it here.
- **C2:** the deny patterns are a guardrail only. Branch protection (step 8) is the real gate.
  Build departure: the deny list also covers `-f` and flags placed after the remote (`git push * --force*`,
  `git push * -f*`, `git push -f*`), which closes an obvious gap in the D6 list.
- **C3:** a ruleset is used, configured by the maintainer, not Claude.
- **C4:** actions are pinned to major tags; carried into the retro.
- **C5:** the PR needs 0 approvals; the maintainer's merge is the human gate.
- **Extra:** `.claude/settings.json` applies to this session as soon as it's written. If a deny rule blocks a
  legitimate step (for example `git push -u origin chore/...` matching `git push * main`), log it in the retro and fix
  the pattern in the same PR.

## Proof
| Requirement | Check |
|---|---|
| R1 | `go build ./...`; `go.mod` has no `require` lines |
| R2 | `make test` (`-race`) passes, including `ExamplePlaceholder` |
| R3 | each `make` target runs alone; `make check` runs all of them (output pasted in the PR) |
| R4 | `ci` check is green on the PR (`gh pr checks`) |
| R5 | the files exist; the PR title is a conventional commit; the repo is squash-only after step 8 |
| R6 | `CLAUDE.md` and `.claude/settings.json` are committed; reviewed in the PR |
| R7 | PR opened by `gh pr create` from Claude; merged by the maintainer |
| R8 | the step 9 scratch module prints `pacemaker` |
| R9 | `retro.md` exists with raw notes; the maintainer writes the retro |
