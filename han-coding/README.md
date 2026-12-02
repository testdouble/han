# han-coding

The coding layer of the Han suite: the skills you reach for while working in code. It writes code test-first, refactors
it under a green suite, restructures whole areas of it unit by unit, and reviews, overviews, walks someone through, analyzes, tests, investigates, and standardizes
it, dispatching specialist agents to cover each dimension in parallel. Reach for it once there is code to write, change, or judge.

**Bundled.** Installed with the `han` meta-plugin. Depends on `han-communication` and `han-core`.

## Skills

- [`/tdd`](docs/skills/tdd.md) — Drive a feature or behavior through a BDD-framed red-green-refactor loop with an
  enforced observed-failure gate; it writes code, not a document.
- [`/refactor`](docs/skills/refactor.md) — Restructure existing code without changing its behavior through a test-gated
  loop that re-runs the full suite after every small step.
- [`/restructure`](docs/skills/restructure.md) — Restructure a codebase or a large area of it toward a target layout,
  unit by unit through `/refactor` and `/tdd` with a commit and a logged decision for each, using the Mikado Method to
  tease apart any unit too tangled to move in one step.
- [`/design-an-api`](docs/skills/design-an-api.md) — Design the contract for an API change inside one codebase, with
  every element justified from one stated goal and the design run past a question round and an adversarial validation
  round.
- [`/code-review`](docs/skills/code-review.md) — Reviews a branch, uncommitted work, or named files for one named concern, such as security or testing, with the specialist agents that type runs, or runs the default review when you name no type.
- [`/code-overview`](docs/skills/code-overview.md) — Produce a human-readable, progressive-disclosure overview of
  unfamiliar code or a PR's changes, leading with why the code exists; raises no findings.
- [`/code-walkthrough`](docs/skills/code-walkthrough.md) — Walk someone through a branch's changes one step at a time in
  conversation, from the entry point along the flow, stopping after every step so they set the pace.
- [`/architectural-analysis`](docs/skills/architectural-analysis.md) — Assess a module's coupling, data flow,
  concurrency, risk, and SOLID alignment through a spine of structural, behavioral, risk, and architecture agents.
- [`/automated-test-planning`](docs/skills/automated-test-planning.md) — Produce a prioritized test plan for a branch or directory, run as one test planning type.
- [`/manual-test-planning`](docs/skills/manual-test-planning.md) — Produce a plain-language manual test plan from
  supplied context: named tests with by-hand steps and expected outcomes for a person to run.
- [`/investigate`](docs/skills/investigate.md) — Run an evidence-based investigation of a question about this codebase as
  one of three types (a bug to root-cause, how the code works, or the options for a piece of work), with adversarial
  validation of the findings.
- [`/coding-standard`](docs/skills/coding-standard.md) — Create and update coding standards from existing patterns or
  evidence-based research.

Its skills dispatch shared agents that live in `han-core` (and, for the readability-editor, in `han-communication`).

## Installation

Add the marketplace to Claude Code, then install the plugin (or install `han` to get it as part of the bundled suite):

```
/plugin marketplace add testdouble/han
/plugin install han-coding@han
```

---

[Plugin index](../docs/choosing-a-han-plugin.md) · [Repo root](../README.md) · [Workflows](../docs/workflows.md)
