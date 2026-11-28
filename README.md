# Pacemaker

This is a hands-on system design exercise: implementing rate limiting algorithms behind a shared interface and measuring their trade-offs (accuracy, memory, latency under contention) instead of just reading about them. This is not production code, don't use it as such.

## Constraints (locked)
 
These are fixed before any study material is opened. Not to be revised after this point except through an explicit, logged decision (e.g. in a retrospective).
 
1. **Scale:** Handle at least 2,000 req/sec aggregate.
2. **Granularity:** Rate limiting is scoped per unique resource ID. The rate limiter is agnostic to what that ID represents (IP, API key, user ID, etc.) that's determined by the caller, not built into the limiter.
3. **Topology:** Delivered as a library with a pluggable storage-backend abstraction, consumed by a web server.
   - Two backends implemented this cycle: **local in-memory** and **shared external store** (e.g. Redis).
   - Both backends must be correct under **concurrent access within a single process** (multi-threaded/async).
   - **Cross-process / cross-instance coordination is explicitly out of scope** for this cycle. Flagged as a candidate follow-up cycle; decision on whether to pursue it deferred to the retrospective.
   - Load-test measurement focus is on the **shared-store backend**, since that's where the interesting concurrent-access trade-offs live. The local backend exists primarily to stress-test the interface design (does the abstraction hold up across two genuinely different implementations), not to produce its own comparative benchmark set — unless something unexpected turns up worth noting.
4. **Precision:** Hard/exact precision, no tolerance for overshoot, even under concurrent access. Justification: domain-grounded in finance-adjacent APIs (trading endpoints, payment rails, market data feeds), where overshoot has real downstream consequences rather than just mild inconvenience.
5. **Latency:** ~1–5 ms p99 added latency budget for the rate-limit check itself. Reasoning: the check runs on every request before real work happens, so it needs to be a small fraction of a realistic end-to-end request budget (which for public APIs commonly runs from double digits to low hundreds of ms p99). If the gate alone costs 5ms+, it starts competing with the actual handler for the latency budget.
## Known tension going in
 
Exact precision + single-process concurrent access likely requires serializing check-and-increment operations (lock, atomic op, or equivalent). Serialization under load is a plausible source of latency degradation as concurrency increases. This isn't treated as a flaw in the constraints it's expected to be one of the measured trade-offs.
 
## Status
 
- [x] Constraints locked
- [ ] Predictions written
- [ ] Study
- [ ] Design doc
- [ ] Crux implementation + measurements
- [ ] Retrospective


## Development

Go 1.27, no dependencies. Run `make check` before opening a PR; CI runs the same command.
Conventions (branches, commits, PRs, ADRs) are in [CONTRIBUTING.md](CONTRIBUTING.md), and the
working rules for Claude Code are in [CLAUDE.md](CLAUDE.md).
