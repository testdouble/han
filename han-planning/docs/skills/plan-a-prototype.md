# /plan-a-prototype

Operator documentation for the `/plan-a-prototype` skill in the han-planning plugin. This document helps you decide
_when_ and _how_ to use the skill. For what the skill does internally, read the skill definition at
[`han-planning/skills/plan-a-prototype/SKILL.md`](../../skills/plan-a-prototype/SKILL.md).

> See also: [Plugin README](../../README.md) · [Repo root](../../../README.md) ·
> [All skills](../../../docs/skills/README.md) · [All agents](../../../docs/agents/README.md) ·
> [YAGNI](../../../docs/yagni.md)

## TL;DR

- **What it does.** Plans a prototype, spike, or proof of concept: the least working code that demonstrates an app or
  one part of an app, so you learn whether an idea works by running it.
- **When to use it.** You want to try an idea, a library, or a service with working code before you commit to
  specifying and building it for real.
- **What you get back.** One `prototype-plan.md` that opens with a feature-level overview and mermaid workflow diagrams,
  then gives only the core implementation, plus a decision log and the research reports it used.

## Key concepts

- **Learning questions.** Every plan names the questions the prototype answers (`L1`, `L2`, ...) and what you would see
  while running it that answers each one. Work that serves no learning question and no workflow demo is cut.
- **Real and faked.** The prototype runs each workflow for real and fakes or stubs everything else. The plan lists what
  it fakes and why. It never fakes the thing a learning question tests.
- **Research gate.** Before planning, the skill proposes the outside unknowns worth researching and asks you to confirm
  them. Research you asked for up front runs without the extra question.
- **Overview first, core implementation second.** The overview reads at the level of the app or feature and names no
  code. The core implementation that follows covers only what a builder needs.

## When to use it

**Invoke when:**

- You want to know whether an approach works before you specify it, and running code is the fastest way to find out.
- You need to try an outside library, service, or API inside your app and see it handle a real workflow.
- You want a demo of one part of an app to show a stakeholder, built from as little code as possible.

**Do not invoke for:**

- **Specifying a production feature.** Use [`/plan-a-feature`](./plan-a-feature.md), then
  [`/plan-implementation`](./plan-implementation.md).
- **Researching options without planning a build.** Use
  [`/research`](../../../han-research/docs/skills/research.md).
- **Restructuring code that already exists.** Use [`/plan-a-change`](./plan-a-change.md).
- **Writing the prototype's code.** Use [`/tdd`](../../../han-coding/docs/skills/tdd.md) for the core logic the plan
  marks for tests, and follow the plan's build steps.

## How to invoke it

Run `/plan-a-prototype` in Claude Code.

Give it:

1. **What the prototype should show working.** "A user drops a CSV and sees the parsed rows in a table" is sharp.
   "Try out CSV stuff" is thin, and the skill will ask what you want to learn.
2. **Research to run, optional.** Name any outside unknown you already know needs research, and it runs without a
   confirmation turn.
3. **An output folder, optional.** Otherwise the skill proposes one ending in `-prototype` under your docs root.

Example prompts:

- `/plan-a-prototype` _"Prototype offline sync for the notes screen so we can see how conflicts feel to a user."_
- `/plan-a-prototype` _"Spike a Stripe Checkout flow in the existing app. Research how Checkout handles webhooks
  first."_

## What you get back

Files land in the folder the skill confirms with you:

- **`prototype-plan.md`.** The plan, in two halves. The **Overview** covers what the prototype demonstrates, the
  learning questions table, one section per workflow with a high-level mermaid diagram, and what is real versus faked.
  The **Core Implementation** covers where the code lives, the components each workflow needs, a short code sketch of
  the core logic, ordered build steps that each end runnable, a few core tests, and a demo script per workflow. Research
  used, risks, cuts, deferrals, and open items follow.
- **`artifacts/decision-log.md`.** Every decision (`D#`), every review finding (`F#`) and how it was resolved, and the
  register of questions you were asked. The plan links into it inline.
- **`artifacts/scope-boundary.md`.** The boundary record the other planning skills read.
- **`artifacts/research/`.** One report per research thread that ran.

The plan's last build step runs [`/project-documentation`](../../../han-documentation/docs/skills/project-documentation.md)
once the prototype works, writing one doc per workflow, each with a high-level mermaid diagram. The skill does not
write those docs itself, because they describe the prototype as built.

## How to get the most out of it

- **Say what you want to learn.** The learning questions drive every cut the skill makes. A clear question produces a
  smaller plan.
- **Name the unknowns you already know about.** Research you ask for runs without the confirmation turn.
- **Install `han-research`.** The skill runs `/research` only when it is available. Without it, each confirmed
  research thread becomes an open item and the decisions resting on it are marked as assumptions.
- **Build the core test-first.** Run `/tdd` on the core logic the plan marks for tests.

## YAGNI

The skill is enforcing. Every component, build step, and test must serve a learning question or a workflow demo, or it
is cut and listed in `## Cut for Scope`. Speculative items with no evidence go to `## Deferred (YAGNI)` with a
reopening trigger. Production concerns such as scaling, monitoring, rollout, and broad test suites are left out unless
a learning question is about one. See [YAGNI](../../../docs/yagni.md).

## Cost and latency

Each research thread runs `/research` at `small` size unless you name another, and research is the most expensive part
of a run. The review round dispatches three agents in parallel: `junior-developer`, `adversarial-validator`, and an
architect (`software-architect`, or `system-architect` when the prototype crosses a service boundary). One
`readability-editor` pass follows. There is no size argument, because the team is fixed.

## Related documentation

- [han-planning README](../../README.md), then the [repository root](../../../README.md).
- [`/plan-a-feature`](./plan-a-feature.md), the full specification path for a feature you will ship.
- [`/research`](../../../han-research/docs/skills/research.md), which this skill runs for each confirmed thread.
- [`/project-documentation`](../../../han-documentation/docs/skills/project-documentation.md), which the plan's last
  build step runs.
