# Intent: repo foundation for AI-native development
Author: the-1aw. Drafted with Claude. Status: approved.

## Problem
Pacemaker (see the root README) is meant to be built through repeated AI-native SDLC loops.
Right now the repo has only a README. Without a Go module, tooling, CI, conventions or AI
context, each later loop would have to invent its own setup on the fly, and the setup
choices would get mixed in with the rate-limiting work.

## Proposed outcome
A tagged, importable Go library (`github.com/the-1aw/pacemaker`) that exposes only a
placeholder function. The project's way of working is in place around it, so the next loop
can start on rate-limiter work without touching setup:
- An idiomatic Go module layout, with a test that exercises the placeholder API
- Formatting, vetting and linting runnable locally, with a single documented command for each
- CI on every PR to `main`: build, test with the race detector, and lint
- Light "pro-style" conventions: conventional commits, short-lived branches and
  PR-only merges to `main`, a PR template, and a decision log (ADRs) for the "explicit,
  logged decisions" the README calls for
- Baseline AI context: a `CLAUDE.md` and a project `.claude/settings.json`
- Claude can push feature branches and open PRs (via `gh`) that follow the PR template;
  the maintainer reviews and merges. Claude never merges, and never pushes to `main`.
  Loop 001's own PR is opened this way.
- A retrospective for this loop, written to `intent/001-repo-foundation/`

## Affected users and systems
- Maintainer (the-1aw), the only developer for now
- Claude Code, a consumer of the repo's AI context
- GitHub: the repo, Actions, branch protection on `main`, tags
- `gh` CLI, authenticated as the maintainer (PRs opened by Claude appear under their account)
- Future library consumers, through `go get` on a tagged version

## Constraints
- Go, using the toolchain installed locally (1.27); a library only, with no binary or service
- Idiomatic Go: standard `go` tooling first, and extra tools only where they clearly pay off
- No rate-limiting logic in this loop. The placeholder API carries no design commitments.
- No setup choice may preclude the locked constraints in the root README (for example,
  a Redis backend will later need a service container in CI, but it isn't added now)
- Done means: the PR is merged to `main` with CI green, a semver tag (`v0.0.1`) is pushed,
  and `go get github.com/the-1aw/pacemaker@v0.0.1` works from a separate module
- The maintain phase is out of scope. It is replaced by the retrospective.
- zero cost: GitHub Free, public repo, standard Actions runners only

## Out of scope (deferred to loop 002, "AI workflow tooling")
A custom slash command, a skill, and a subagent. These should be shaped by friction
actually observed while running this loop, not guessed upfront. The retrospective
records that friction and feeds the 002 intent.

## Open questions
- License: MIT, Apache-2.0, or none (all rights reserved)? -> MIT
- Should branch protection on `main` require the CI check and a PR (configured by hand on GitHub)? -> Yes 
- Is `golangci-lint` worth it on a near-empty codebase, or is `go vet` + `gofmt` enough for now? -> golangci-lint, default linters only, pinned version, `gofmt` stays the formatter. Revisit enabling concurrency-related linters when rate-limiter work starts (carry into retro).
- Where do the other phase artifacts live: alongside this file (design.md, retro.md) or elsewhere? -> Alongside, one folder per loop (`intent/NNN-name/`), referenced from `CLAUDE.md`. The root folder name `intent/` is provisional; revisit later (carry into retro).
