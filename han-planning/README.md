# han-planning

The planning layer of the Han suite: the skills you reach for before implementation. It specifies what a feature does,
plans a prototype to learn whether an idea works, plans how to build it, plans a restructure of code that already exists, sequences the build, breaks it into work, and
stress-tests plans before you commit, each through
an evidence-based process that dispatches specialist agents to do the judgment-heavy work. Reach for it when you have a
problem to solve and want a durable, reviewed plan before any code is written.

**Bundled.** Installed with the `han` meta-plugin. Depends on `han-communication` and `han-core`.

**Getting started:** the skills chain. Specify with [`/plan-a-feature`](docs/skills/plan-a-feature.md), plan the build
with [`/plan-implementation`](docs/skills/plan-implementation.md), sequence it with
[`/plan-a-phased-build`](docs/skills/plan-a-phased-build.md), and break it into work with
[`/plan-work-items`](docs/skills/plan-work-items.md); stress-test any plan along the way with
[`/iterative-plan-review`](docs/skills/iterative-plan-review.md). When the work is restructuring code that already
exists rather than adding behavior, start at [`/plan-a-change`](docs/skills/plan-a-change.md) instead. When you want to
learn whether an idea works by running it first, plan a throwaway build with
[`/plan-a-prototype`](docs/skills/plan-a-prototype.md). When a plan or
a piece of code keeps drawing findings without converging, ask
[`/reassess-approach`](docs/skills/reassess-approach.md) whether the approach is still the right one.

## Skills

- [`/plan-a-feature`](docs/skills/plan-a-feature.md) — Build a feature specification from scratch through an
  evidence-based interview that walks the design tree and dispatches specialist reviewers.
- [`/plan-a-change`](docs/skills/plan-a-change.md) — Plan an architecture-driven change to existing code, naming the
  types and modules involved and recording what is true of each one after the change.
- [`/plan-a-prototype`](docs/skills/plan-a-prototype.md) — Plan a prototype, spike, or proof of concept: the least
  working code that demonstrates an app or one part of an app, so you learn whether an idea works by running it.
- [`/plan-implementation`](docs/skills/plan-implementation.md) — Turn a feature specification into an implementation
  plan through a facilitated team conversation.
- [`/plan-a-phased-build`](docs/skills/plan-a-phased-build.md) — Split a body of context into a numbered sequence of
  vertical-slice build phases, each independently demoable to a real person and each building on the prior.
- [`/plan-work-items`](docs/skills/plan-work-items.md) — Divide a trusted implementation plan into
  independently-grabbable, atomic work items in a single work-items file.
- [`/iterative-plan-review`](docs/skills/iterative-plan-review.md) — Stress-test an already-written plan through
  multiple codebase-grounded review passes.
- [`/reassess-approach`](docs/skills/reassess-approach.md) — Ask, in a fresh context, whether the approach a plan or a
  piece of code commits to is still the right one, and get structurally different alternatives, including stopping,
  with one recommendation.

## Agents

- [`discussion-facilitator`](docs/agents/discussion-facilitator.md) — Audit a planning discussion in progress: run the
  round-robin, grade every claim against evidence, and log what the team has not answered yet.

Its skills also dispatch shared agents that live in `han-core` (and, for the readability-editor, in
`han-communication`).

## Installation

Add the marketplace to Claude Code, then install the plugin (or install `han` to get it as part of the bundled suite):

```
/plugin marketplace add testdouble/han
/plugin install han-planning@han
```

---

[Plugin index](../docs/choosing-a-han-plugin.md) · [Repo root](../README.md) · [Workflows](../docs/workflows.md)
