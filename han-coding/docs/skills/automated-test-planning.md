# /automated-test-planning

Operator documentation for the `/automated-test-planning` skill in the han plugin. This document helps you decide _when_ and _how_
to use the skill. For what the skill does internally, read the skill definition at
[`han-coding/skills/automated-test-planning/SKILL.md`](../../skills/automated-test-planning/SKILL.md).

> See also: [Plugin README](../../README.md) · [Repo root](../../../README.md) · [All skills](../../../docs/skills/README.md) ·
> [All agents](../../../docs/agents/README.md) · [YAGNI](../../../docs/yagni.md)

## TL;DR

- **What it does.** Produces a standalone test plan, run as one test planning type: `standard` (behavioral coverage
  gaps plus the riskiest edge cases), `edge-case` (an exhaustive boundary and failure-mode catalog), `concurrency`
  (tests that force races and async failures), `security` (negative tests proving attacks are refused), or
  `characterization` (tests that pin current behavior before a refactor). Each type dispatches its own specialists in
  parallel and merges their findings under its own rules.
- **When to use it.** You want a prioritized test plan for a branch, a directory, or specific files, without running a
  full code review. Name a type first, or let the skill detect it from how you word the request.
- **What you get back.** A test plan that leads with plain language (a Summary, a What Needs Testing and Why section,
  and a What Each Test Covers walkthrough), backed by a Technical Reference holding up to 40 items tagged CRIT /
  HIGH / MED / LOW, each with `file:line` references, test approach, code paths, and risk assessment.

## Key concepts

- **Behavioral tests only, at the public API.** Every recommended test verifies observable behavior at a public seam:
  caller-supplied inputs, observed outputs and side effects, and interactions with the objects and services the unit
  collaborates with. The skill does not recommend tests that reach into private methods, internal state, or
  implementation structure: if two implementations would produce the same observable behavior, the test must pass for
  both. It covers the critical behaviors a caller depends on and stops, rather than specifying a test for every branch,
  helper, or intermediate value.
- **One type per run.** Each type is a data file that names its agents, the instructions appended to every agent
  prompt, the rules that change how findings merge, and any extra section the plan carries. The
  [Test planning types](#test-planning-types) section below lists what each one dispatches. Security items land as CRIT
  and are exempt from the 40-item cap on every type.
- **Four-tier priority scheme.** CRIT (security, data integrity, auth), HIGH (business logic, error handling), MED, LOW.
  Classification comes from the dispatched agents' rankings mapped into a unified scheme, or from the type's own
  mapping where it sets one (`concurrency` and `characterization` do).
- **Unified IDs with cross-reference.** `TP-001`, `TP-002`, … with the original agent ID recorded (for example, _"TP-001
  (from T3)"_).
- **Git context modes.** Mode A (full git context, branch vs default), Mode B (uncommitted/staged changes), Mode C (no
  git, glob-discovered files). These describe how much git context the run has; the type and the focused / full form
  below are separate choices.
- **Plain-language spine, technical reference below.** The plan leads with a Summary, a What Needs Testing and Why
  themes section, and a What Each Test Covers walkthrough, all in plain language. The per-item detail (test level, code
  paths, approach, priority justification), deferred and dropped items, coverage counts, and scope sit below under a
  `## Technical Reference` region for the reader who needs them.
- **Output review pass.** After generating the plan, the skill dispatches `information-architect` and `junior-developer`
  in parallel against it. The first confirms the plan leads with plain language and defers the implementation detail;
  the second confirms the plain-language layer is comprehensible on its own. Actionable edits are applied before the
  plan is finalized.
- **A test that needs a code change first is not a test.** Before priorities are assigned, the skill sweeps every
  recommendation for one that cannot be written until shipped code changes: an added `order` on a query, a new
  validation, a changed return value. That item leaves the priority tiers for a Blocked by a Production Change section
  recording the change, the file, and the file's other consumers. It exists because a CRIT label ranks how serious a
  finding is and says nothing about whose ticket the fix belongs to, so an item carrying one can otherwise walk a
  production change into the plan dressed as a test to write. The sweep applies to security items on the same terms as
  every other.
- **Plan, not test code.** The skill does not write tests. It produces a plan describing what to test, how, and at what
  level.

## When to use it

**Invoke when:**

- You want a prioritized test plan for a branch, a directory, or specific files, independent of a full code review.
- You finished an implementation plan and want a test plan scoped to what you are about to build.
- A code review flagged coverage gaps and you want those gaps expanded into a concrete list of tests to write.
- You want the edge-case dimension covered specifically (boundary values, type coercion, error propagation) rather than
  only the coverage dimension.

**Do not invoke for:**

- **Full code review.** Use [`/code-review`](./code-review.md) for correctness, testing, and compliance.
- **A plan a person runs by hand.** Use [`/manual-test-planning`](./manual-test-planning.md) for a plain-language plan
  with by-hand steps and expected outcomes.
- **Iterating on an existing test plan.** Use [`/iterative-plan-review`](../../../han-planning/docs/skills/iterative-plan-review.md) for
  multi-pass refinement of a written plan.
- **Writing test code.** This skill produces a plan only. Write the tests separately.
- **Architectural testability analysis.** Use [`/architectural-analysis`](./architectural-analysis.md) for
  structural testability concerns.
- **Diagnosing a bug or failing behavior.** Use [`/investigate`](./investigate.md) when something is broken; reach for
  this skill when the gap is coverage, not a bug.

## How to invoke it

Run `/automated-test-planning` in Claude Code. Optionally pass a type, a scope, or a focus description.

Give it:

1. **A type, optional.** `standard`, `edge-case`, `concurrency`, `security`, `characterization`, or a type your team
   declared in `.han/config.md`, as the first argument. A trailing colon is fine (`security:`). Without one, the skill
   reads your request, picks the type whose signals it meets, and tells you which it chose and why. A request that
   meets none gets `standard`.
2. **Scope.** File paths, directories, or a description of what should be tested. Without arguments, the skill uses the
   current branch's changed files (Mode A/B) or Glob-discovers source files (Mode C).
3. **A focus description, optional.** _"Plan tests for the payment processing refactor I just finished."_ The
   description reaches every dispatched agent and sharpens its analysis.

Example prompts:

- `/automated-test-planning`. Create a test plan for the current branch's changes.
- `/automated-test-planning src/auth/`. Create a test plan scoped to the auth directory.
- `/automated-test-planning`. _"Plan tests for the payment processing refactor I just finished."_
- `/automated-test-planning src/billing/invoice.ts src/billing/tax.ts`. Focus on two specific files.
- `/automated-test-planning`. _"Is it worth adding a spec context for the disabled case here?"_ A narrow question runs
  in focused mode and comes back as a short answer.
- `/automated-test-planning edge-case src/billing/`. An exhaustive boundary and failure-mode catalog for the billing
  code.
- `/automated-test-planning security src/auth/`. Negative security tests for the auth code, with any attack that works
  today listed up front.
- `/automated-test-planning`. _"What races can hit the retry queue?"_ Detected as `concurrency`.
- `/automated-test-planning`. _"Pin what lib/invoice.rb does before I split it."_ Detected as `characterization`.

## Test planning types

Every run is one type. Name it as the first argument, or let the skill detect it from your request's own words; the
file list never picks the type, so a branch that touches auth does not turn a coverage request into a security plan.
When a request reads as more than one type, the order below breaks the tie, and a request that reads as none gets
`standard`.

| Type               | Use it when                                                  | Always runs                              | Joins when the files call for it                      | What the plan adds                                                                                                       |
| ------------------ | ------------------------------------------------------------ | ---------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `characterization` | You are about to refactor or restructure code thin on tests  | `test-engineer`                          | `edge-case-explorer`                                  | Expected values recorded by running the code; a Suspected Defects Pinned list of behavior that looks wrong but stays     |
| `security`         | You want proof that attacks through the entry points fail    | `adversarial-security-analyst`           | `edge-case-explorer`                                  | A `Fails today` mark on every test; an Open Vulnerabilities list of attacks that work now, whose fixes are separate work |
| `concurrency`      | Races, locks, async errors, or overlapping retries worry you | `concurrency-analyst`, `test-engineer`   | none                                                  | Every test forces its interleaving (latch, barrier, controlled clock); an Interleavings Covered table                    |
| `edge-case`        | You want every boundary and failure mode checked             | `edge-case-explorer`, in exhaustive mode | `concurrency-analyst`, `adversarial-security-analyst` | An Edge Cases by Dimension table showing all six dimensions, including the empty ones                                    |
| `standard`         | You want the tests a change needs, with no narrower concern  | `test-engineer`, `edge-case-explorer`    | `concurrency-analyst`, `adversarial-security-analyst` | Nothing beyond the shared plan                                                                                           |

The rules that make each type different live in its type file under
[`references/types/`](../../skills/automated-test-planning/references/types/). The behavioral, prerequisite, and YAGNI
sweeps run on every type.

### Focused answer or full plan

Every type answers in one of two forms, chosen from how you word the request, never from how many files are in scope.
A request that names specific tests and asks whether they are worth writing, or asks one question a single agent can
settle, gets a **focused answer**: the type's lead agent alone (the first one in its Always column), no reviewers, and
a short prose reply. Anything else gets the **full plan**. The skill announces the type and the form before it
dispatches anything, and you can override either. A focused answer runs the same sweeps, so it is shorter without being
less filtered.

### Types and agents from `.han/config.md`

A team can declare its own types under `## Test Planning Types` and attach agents to any type under
`## Test Planning Type Agents`, in the personal or the project [`.han/config.md`](../../../docs/configuration.md). A
declared type runs only when you name it. The [configuration guide](../../../docs/configuration.md) covers both
sections, with the type-file shape.

### Size options were removed

Earlier versions took `small`, `medium`, `large`, or `dynamic` and read `default-swarm-size`. They no longer do. A size
word passed first is dropped with a one-line note, and `default-swarm-size` is not read by this skill.

## What you get back

A structured test plan in-channel, headed by the type it ran, leading with plain language and deferring the
implementation detail:

- **Summary.** A plain-language paragraph for a reader who has not seen the code, covering what was analyzed, the
  overall state of coverage, the biggest risk, and where to start, plus orienting bullets.
- **What Needs Testing and Why.** The testing work grouped into 2-4 themes, each explained in everyday terms (what could
  break, who is affected) and ending with the test IDs it covers.
- **What Each Test Covers.** Every meaningful test as a plain-language line led by its TP-ID, stating what behavior it
  protects and what would break untested.
- **The type's section**, when the type carries one: Suspected Defects Pinned, Open Vulnerabilities, Interleavings
  Covered, or Edge Cases by Dimension.
- **Technical Reference.** The implementation outline below the plain-language spine:
  - **Test Plan.** Up to 40 items, grouped by priority tier (CRIT, HIGH, MED, LOW). Each item has a unified ID (TP-NNN),
    the original agent cross-reference, a clear description of what to test, test approach, code paths, file:line
    references, and risk assessment.
  - **Deferred Tests.** Items `test-engineer` excluded because brittleness risk outweighed value, with reasons. Left
    out when the type did not run `test-engineer`.
  - **Dropped Edge Cases.** Items `edge-case-explorer` intentionally excluded, with reasons. Left out when the type did
    not run `edge-case-explorer`.
  - **Blocked by a Production Change.** Items that cannot be tested until shipped code changes first, each with the
    change it needs, the file that would carry it, and who else consumes that file. Separate work to ticket, not tests
    to write. The Summary bullets carry the count so it does not sit unread beneath the priority tiers.
  - **Coverage Summary.** Counts by priority tier.
  - **Scope.** Scope type, file count, branch, language, test framework, file list.

If more than 40 items exist, the skill notes how many were omitted and recommends a re-run after the highest-priority
items land.

## How to get the most out of it

- **Scope narrowly.** A tightly scoped run produces sharper items than a broad sweep. For a medium branch, scoping to
  specific files or subdirectories pays off.
- **Run `/project-discovery` first.** The skill uses the discovery reference for test command, language, and test
  framework. Without it, framework detection falls back to inference.
- **Use `edge-case` when the risk is in the inputs.** It runs `edge-case-explorer` in exhaustive mode across all six
  dimensions. More items, deeper coverage, higher cost; `standard` keeps the explorer to crashes, data corruption, and
  systemic failures.
- **Run `characterization` before `/refactor` or `/restructure`.** Both need a green suite over the code they change,
  and this type plans the tests that make one.
- **Pair with `/code-review`** when you want coverage gaps _and_ correctness findings. Its `testing` review type
  dispatches `test-engineer` and `edge-case-explorer` and classifies their findings into the review output.
- **Re-run after fixes.** Once high-priority items are addressed, re-run for the next batch.

## Cost and latency

Cost tracks the type and the form. A focused answer dispatches the type's lead agent alone and runs no reviewers, so a
narrow question costs one agent plus the readability pass.

A full plan dispatches the type's always-on agents (one or two) plus any conditional agents whose signals the file list
carries, in parallel, all on their default models. `edge-case` costs more per agent than `standard` because its
explorer checks every dimension. After the plan is generated, two reviewers (`information-architect`,
`junior-developer`) run in parallel against it. Once the plan is final, the skill runs one
`han-communication:readability-editor` rewrite of its prose. Typical runs are a few minutes. The 40-item cap keeps
non-security output bounded; security items are uncapped, and dropped items are surfaced explicitly so nothing is
quietly omitted.

## In more detail

The skill walks a five-step process:

1. **Determine the type, the form, and the scope.** Parse the type token or detect the type from the request; read the
   type file; choose a focused answer or a full plan; detect git mode (A/B/C) via `detect-test-context.sh`; build a file
   list; announce the type and form.
2. **Dispatch testing agents.** Launch the type's always-on agents, plus each conditional agent whose signal the file
   list carries, plus any agents `.han/config.md` attaches to the type. Append the type's instructions to every prompt.
   All run in parallel in the background. The skill waits for every dispatched agent.
3. **Merge and prioritize.** Classify findings into the four-tier priority scheme (security items auto-CRIT), applying
   the type's own rules where they change a step. Sweep out
   any item needing a production change before it can be tested, into Blocked by a Production Change. Assign unified
   IDs. Interleave by priority. Cap non-security items at 40.
4. **Generate output.** Fill the template at
   [`references/template.md`](../../skills/automated-test-planning/references/template.md), leading with plain
   language (Summary, What Needs Testing and Why, What Each Test Covers) before the Technical Reference region that
   holds the per-item test plan, deferred, dropped, coverage summary, and scope. The type's own section sits between the
   two.
5. **Review the output.** Dispatch [`information-architect`](../../../han-core/docs/agents/information-architect.md) and
   [`junior-developer`](../../../han-core/docs/agents/junior-developer.md) in parallel against the generated plan. The
   information-architect confirms it leads with plain language and defers the implementation detail; the
   junior-developer confirms the plain-language layer stands on its own for a reader who never opens the Technical
   Reference. Apply every actionable edit; surface author-judgment findings with a recommended resolution. Once the plan
   is final, the skill dispatches `readability-editor` to rewrite the test plan's prose for the engineer who will
   implement the tests, preserving every fact and every test ID, then runs a readability self-check before presenting.

## YAGNI

A YAGNI sweep runs over the proposed test plan before it is committed. Tests for code paths that don't exist yet,
hypothetical adversaries the change doesn't touch, branches that internal callers fully control, or coverage of all enum
values when only one is reachable are YAGNI candidates and move to the plan's `### Deferred Tests` section (marked with
the YAGNI reason), with dropped edge cases going to `### Dropped Edge Cases`, both under the `## Technical Reference`
region. The Speculative Test rule (enforced by `test-engineer`) and the Speculative Edge Case rule (enforced by
`edge-case-explorer`) catch the most common shapes: symmetry-driven coverage, defensive tests at trusted internal
boundaries, and tests that exist only because _best practice says you should test that_.

See [YAGNI](../../../docs/yagni.md) for the two gates, the acceptable-evidence list, the named anti-patterns, and the deferral
format.

## Sources

The skill's practice is grounded in established testing-strategy and risk-based testing literature.

### Michael Feathers: Working Effectively with Legacy Code

Feathers's work on seams and observable behavior underlies the `test-engineer` agent's orientation toward inputs,
outputs, and collaborator interactions rather than internal code paths.

URL: https://www.oreilly.com/library/view/working-effectively-with/0131177052/

### Kent Beck: Test-Driven Development: By Example

Beck's work on test-driven design and the boundary between unit and collaborator tests grounds the skill's four-tier
priority scheme. Critical-path behavior is tested first, error handling second, edge cases next, cosmetics last.

URL: https://www.pearson.com/en-us/subject-catalog/p/test-driven-development-by-example/P200000009421

### Cem Kaner et al.: Testing Computer Software

The classic taxonomy of boundary-value, equivalence-partition, and error-path testing underlies the `edge-case-explorer`
agent's category rubric.

URL: https://www.wiley.com/en-us/Testing+Computer+Software%2C+2nd+Edition-p-9780471358466

## Related documentation

- [Plugin README](../../README.md). The plugin's front door: its skills, agents, and how they fit together.
- [Repo root README](../../../README.md). The Han suite landing page. Start here if you arrived from outside the docs tree.
- [YAGNI](../../../docs/yagni.md). The evidence-based "You Aren't Gonna Need It" rule this skill applies before committing
  items. The two gates, the acceptable-evidence list, the named anti-patterns, and the deferral format.
- [Skills Index](../../../docs/skills/README.md). All skills, grouped by purpose.
- [`/code-review`](./code-review.md). Its `testing` review type dispatches `test-engineer` and `edge-case-explorer`
  and classifies their findings into a review. Use it when you want correctness findings too.
- [`/refactor`](./refactor.md), [`/restructure`](./restructure.md). Each needs a green suite over the code it changes;
  `characterization` plans the tests that make one.
- [`/architectural-analysis`](./architectural-analysis.md). For structural testability concerns.
- [`/manual-test-planning`](./manual-test-planning.md). The by-hand sibling: plain-language tests with steps and
  expected outcomes a person follows without reading code.
- [`/iterative-plan-review`](../../../han-planning/docs/skills/iterative-plan-review.md). Use to stress-test an already-written test plan.
- [`test-engineer`](../../../han-core/docs/agents/test-engineer.md). Always dispatched on `standard`, `concurrency`, and
  `characterization`.
- [`edge-case-explorer`](../../../han-core/docs/agents/edge-case-explorer.md). Always dispatched on `standard` and
  `edge-case` (exhaustive there); joins `security` and `characterization` when the files take outside input.
- [`concurrency-analyst`](../../../han-core/docs/agents/concurrency-analyst.md). Always dispatched on `concurrency`; joins
  `standard` and `edge-case` when the file list touches async, threads, or shared state.
- [`adversarial-security-analyst`](../../../han-core/docs/agents/adversarial-security-analyst.md). Always dispatched on
  `security`; joins `standard` and `edge-case` when the file list touches auth, input handling, isolation, crypto,
  uploads, or SQL/ORM.
- [`information-architect`](../../../han-core/docs/agents/information-architect.md),
  [`junior-developer`](../../../han-core/docs/agents/junior-developer.md). Review the generated plan for findability and
  plain-language clarity before it is finalized.
- [`readability-editor`](../../../han-communication/docs/agents/readability-editor.md). Dispatched once the plan is final to
  rewrite its prose for the engineer who will implement the tests, preserving every fact and every test ID.
- [`SKILL.md` for /automated-test-planning](../../skills/automated-test-planning/SKILL.md). The internal process definition.
