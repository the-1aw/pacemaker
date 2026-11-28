# 0001. Record decisions as ADRs

Date: 2026-11-28

## Status
Accepted

## Context
Pacemaker's README locks its design constraints and says they can only be revised "through an
explicit, logged decision". Each loop's `spec.md` already records the decisions made in that loop,
but some decisions outlive the loop that made them, and there was nowhere durable to put those or
any change to the locked constraints.

## Decision
We will record decisions that outlive a single loop as Architecture Decision Records in
`docs/adr/NNNN-kebab-title.md`, using Michael Nygard's format (Status, Context, Decision,
Consequences) from [`0000-template.md`](0000-template.md). Numbers are sequential and never reused.

Any revision of the README's locked constraints requires an ADR; that ADR is the "explicit, logged
decision" the README asks for. Decisions scoped to one loop stay in that loop's `spec.md`.

## Consequences
- Long-lived decisions and their reasons can be found in one place.
- A superseded ADR stays in the log, marked as superseded, so the history is kept.
- Writing an ADR is a small extra cost for decisions that would otherwise live only in a loop spec.
