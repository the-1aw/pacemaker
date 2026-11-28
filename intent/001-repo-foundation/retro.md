# Retrospective: loop 001, repo foundation
Author: the-1aw. Status: not started (the maintainer writes the retro; Claude adds raw notes below).

## Raw notes
- 2026-11-26: The loop started with a separate `design.md`. The course lesson
  (requirements-and-design) uses a single `spec.md` that holds both requirements and design,
  committed alongside `intent.md`, so `design.md` was reshaped into `spec.md` before approval.
  From now on, loop folders hold `intent.md`, `spec.md` and `retro.md`.
- Carried in from the intent and spec: enable concurrency linters when rate-limiter work
  starts; the `intent/` folder name is provisional; Actions SHA pinning and Dependabot are deferred.
- 2026-11-26: Spec and plan felt close to identical on this loop: on a greenfield repo with a
  platform task, there is no code to read, and the design is mostly a list of files. The spec had
  picked up plan content (commit order, exact commands), which was moved out to the build stage's
  `plan.md`. Expect a thin plan on greenfield/platform loops; the split should matter more once
  rate-limiter code exists.
- 2026-11-26: Asked who reviews a spec professionally. Product owner for features; tech lead for
  platform work; policy owners (for example security) for individual concerns. Worth reflecting
  in how the loop's gates are described in CLAUDE.md.
- 2026-11-26: Read the full course. It is written for large, regulated enterprises; managed
  settings, release-gate hooks, change tickets, MCP deploy servers and control bands don't apply
  to a solo public library. Spec updated: `CLAUDE.md` follows the course's sections, `plan.md`
  added to loop folders, missing code-owner separation of duties recorded as C5.
- Candidates for loop 002, from the Build, Test and Deploy lessons: `REVIEW.md` plus Claude PR
  review; a hook that keeps `plan.md` in sync with the code; a verifier subagent; a small eval
  suite for `CLAUDE.md`, skills and hooks.
- 2026-11-26 (maintainer idea, loop 002 candidate): `/sleep` and `/wakeup` commands for
  session handoff. `/sleep` means the maintainer is done for now: Claude saves where the loop
  stands (current stage, open decisions, next step) as a single checkpoint that **replaces** the
  previous one rather than adding to it, to save space. `/wakeup` loads that checkpoint plus
  the current loop's artifacts, so work can resume without re-deriving context. Today this is
  done by hand through the `sdlc-loop-state` memory; the commands would make it explicit and
  repeatable (project commands or skills under `.claude/`).
- 2026-11-28: At plan review, the maintainer caught `actions/checkout@v5` and `setup-go@v6`, which
  Claude had written from memory while v7 of both was current. Versions are now looked up
  (`gh api repos/<o>/<r>/releases/latest`, `go list -m -versions`) and listed as "facts checked"
  in the plan. Possible loop 002 item: a check, skill or hook that flags stale pins.
- 2026-11-28 (build): a long compound shell command (commit + Makefile heredoc with `$$` + a
  temp-file `rm`) was blocked by Claude Code's rm safety check because the shell parse was
  ambiguous. None of it ran. Fix: smaller commands, Makefile written with the Write tool, and the
  failure case tested in a scratchpad copy, so nothing had to be deleted. Lesson: keep shell steps
  small and avoid `rm` in the repo.
- 2026-11-28 (build): cold `golangci-lint` build from the tools module took about 22s locally
  (v2.15.0, go1.27.4). The CI time is to be checked on the first run (C1).
- 2026-11-28 (build): the D6 deny list was extended with `-f` and post-remote force flags, which
  is recorded in plan.md as a build departure.
- 2026-11-28 (PR #1): the first CI run passed in 69s (job), of which 62s was `make check` on a cold
  cache, so the linter build from source is within C1's 3-minute threshold. `gh pr checks --watch` failed
  with a GitHub GraphQL error right after the PR was opened; `gh run watch <id>` worked.
- 2026-11-28 (PR #1): the first push failed because the SSH key had a passphrase and Claude's shell
  can't prompt for one. The maintainer removed the passphrase.
- 2026-11-28 (D7): when setting up `protect-main`, the maintainer also enabled "Require linear
  history" and "Require conversation resolution", which D7 didn't list. Neither conflicts with
  squash-only merges. Conversation resolution makes the maintainer resolve each review thread
  before merging.
- 2026-11-28 (PR #1 review): reading inline review comments and replying to them needs `gh api`,
  which `.claude/settings.json` doesn't allow, so each call prompts. Loop 002 can decide whether
  to allow read-only `gh api` calls for PR comments.
- 2026-11-28 (PR #1 review): the maintainer asked why CI runs on push to `main`. The reason (cache
  scoping) wasn't obvious from the file, so it's now a comment in ci.yml. Lesson: config that
  isn't self-explanatory gets a comment saying why.
