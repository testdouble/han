---
name: "plan-a-prototype"
description: >
  Plans a prototype, spike, or proof of concept: the least working code that demonstrates an app or one part of an app,
  so you learn whether an idea works by running it. Use when the user wants to plan, scope, or sketch a prototype,
  spike, POC, or proof of concept, or to try out an approach, library, or service with working code before committing to
  it. Proposes what needs researching and confirms it before running research, reviews the draft with an architect, a
  junior developer, and an adversarial validator, and writes one plan holding a feature-level overview with mermaid
  workflow diagrams followed by only the core implementation. Does not specify a production feature — use
  plan-a-feature, then plan-implementation. Does not research options without planning a build — use research. Does
  not write the code — use tdd. Does not document the built prototype — the plan's last step runs project-documentation.
argument-hint: "[what the prototype should demonstrate, optional: research to run, optional: output folder path]"
allowed-tools:
  Read, Write, Edit, Glob, Grep, Agent, Skill, Bash(find *), Bash(mkdir *),
  Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/han-config-dir.sh")
---

## Project Context

- CLAUDE.md: !`find . -maxdepth 1 -name "CLAUDE.md" -type f`
- project-discovery.md: !`find . -maxdepth 3 -name "project-discovery.md" -type f`
- personal config directory: !`bash "${CLAUDE_PLUGIN_ROOT}/scripts/han-config-dir.sh" 2>/dev/null || echo "$HOME/.claude"`
- project .han/config.md: !`cat .han/config.md 2>/dev/null || echo ""`

As your first action, use the Read tool on `.han/config.md` inside the `personal config directory` path above. A read
that returns no file is no personal configuration: continue silently. When that file or the `project .han/config.md`
probe supplies content, apply it per [config-rule.md](../../references/config-rule.md), which governs precedence
between the two files, relative-path resolution, and what to do with a file that reads but cannot be used.

## Operating Principles

- **A prototype exists to answer questions.** Every prototype plan names the learning questions it answers (`L1`,
  `L2`, ...) and what a person running it would see that answers each one. A component, step, or test that serves no
  learning question and no workflow demo is not part of the prototype.
- **Least working code wins.** Plan the smallest code that runs each workflow end to end for real. Anything the
  learning questions do not depend on is faked or stubbed, and the plan says what was faked and why. Never fake the
  thing a learning question is testing, BECAUSE a prototype that stubs its own subject proves nothing.
- **Light tests on the core only.** The plan includes a few automated tests on the one piece of core logic the
  prototype exists to prove, and a runnable demo path for each workflow. It plans no broader test suite.
- **Overview first, then core implementation.** The plan opens with the app or feature as a user would see it,
  including a mermaid diagram of each workflow, and only then gives the core implementation. Implementation detail never
  leaks into the overview, so a reader who stops there still understands what the prototype shows.
- **Explore before asking, recommend when asking.** If the codebase, project docs, a research report, or an
  already-settled decision answers a question, use it and cite it. Only surface what needs the user's judgment, always
  with a recommended answer and its rationale.
- **YAGNI and evidence quality apply to every commitment.** Apply [yagni-rule.md](../../references/yagni-rule.md) to
  gate what the plan includes and [evidence-rule.md](../../references/evidence-rule.md) to characterize what each
  decision rests on.
- **The run stays inside the boundary it descends from.** Record the work item's stated scope before the interview, per
  [planning-boundary-rule.md](../../references/planning-boundary-rule.md), and send anything the boundary excludes to a
  visible cut list, per [scope-justification-rule.md](../../references/scope-justification-rule.md).
- **Questions to the user arrive one at a time, led by the consequence.** Per
  [operator-escalation-rule.md](../../references/operator-escalation-rule.md). The opening confirmation turn and the
  research confirmation turn are the two exceptions, because each confirms a list rather than asking for a judgment.

# Plan a Prototype

## Step 1: Capture the Request and Output Location

Read the user's argument and the conversation to extract what the prototype should demonstrate. If the request is too
thin to start (for example, "plan a prototype"), ask for one or two sentences on what the prototype should show working
and what the user wants to learn from it. Ask nothing else yet.

Note any research the user explicitly asked for, in their words. Step 3 runs it without asking again.

Resolve the output location:

- If the user gave a folder path, use it.
- Otherwise propose a kebab-case folder name of 3 to 5 words ending in `-prototype` (for example
  `docs/plans/offline-sync-prototype/`). Place it under the documentation root that CLAUDE.md's `## Project Discovery`
  section or `project-discovery.md` names, falling back to `docs/plans/`, then `docs/`.
- Confirm the folder with the user in Step 1.5's confirmation turn, then create it and its `artifacts/` subfolder with
  `mkdir -p`.

The run writes these files:

- `{folder}/prototype-plan.md`: the plan. Always written.
- `{folder}/artifacts/decision-log.md`: every decision, every review finding and how it was resolved, and the
  escalation register. Always written.
- `{folder}/artifacts/scope-boundary.md`: the boundary record. Always written, by Step 1.5.
- `{folder}/artifacts/research/{thread-slug}.md`: one report per research thread Step 3 runs. Written only when
  research runs.

The plan cites decisions as `([D3](artifacts/decision-log.md#d3-short-title))` and findings as
`([F2](artifacts/decision-log.md#f2-short-title))`. The decision log links back with `../prototype-plan.md` paths.

## Step 1.5: Read and Record the Scope Boundary

Read [planning-boundary-rule.md](../../references/planning-boundary-rule.md) for the record's sections and the conflict
rule. This skill uses the boundary record only. It plans code rather than specifying screens, so the rule's
visual-material convention does not apply: write `None received` in Visual Material Received, write no `ui-designs/`
folder, and run no completeness gate. When the user supplies a mockup, treat it as a description of what the prototype
should show and quote what it depicts in Operator-Stated Scope.

**A record already exists** at `{folder}/artifacts/scope-boundary.md`. Read it and use it. Do not re-ask anything it
answers.

**No record exists.** Identify the work item the prototype descends from (a ticket, an issue, a pull request, or the
user's typed request), read it, and record its stated scope and exclusions word for word. When no work item exists,
record that the user's request is the only boundary this run has. Do not traverse to linked, sibling, or closed items.

Before writing the confirmation turn, invoke `han-communication:explanation-guidance` to source the explanation
standard, and use it again before every later escalation or stop. Then take one confirmation turn that:

1. Restates the recorded boundary in the user's terms.
2. Confirms the output folder.
3. Asks the direction-of-travel question with its subjects named from the work item.

When a supplied work item conflicts with an existing record, surface the conflict here and ask which governs.

## Step 2: Discover Before Asking

Explore the repository before the interview, using Glob, Grep, and Read:

- CLAUDE.md, AGENTS.md, and `project-discovery.md`: language, frameworks, how to run the app, conventions.
- ADRs and coding standards: decisions the prototype must not contradict, or must name when it knowingly does.
- Code adjacent to what the prototype touches: entry points to hook into, existing patterns, libraries already in use,
  and an existing test setup the core tests can use.

When the repository holds no application code, record that the prototype starts from nothing. The stack becomes a
Step 4 decision rather than a discovered fact.

Record the paths you found and what you looked for and did not find. Keep this record in the conversation: Step 6 briefs
the architect with it.

## Step 3: Confirm and Run the Research

Research covers what the codebase cannot tell you. Build a list of candidate research threads. A thread qualifies when
the prototype depends on one of these and neither the request nor Step 2's discovery already answers it:

- An outside technology, library, service, API, or protocol the repository does not already use.
- A choice between options for how to build the core, where the options live outside the codebase.
- A feasibility unknown about an outside capability: whether it can do the thing at all, within a limit the request
  names.

A question the codebase alone can answer is not a research thread. Answer it from discovery instead. Write each thread
as one open-ended question, because `han-research:research` refuses a request that bundles independent threads into
one report.

**When the user explicitly asked for research**, those threads are confirmed. Add any other qualifying thread you found
as a candidate in the confirmation below. When the user asked for nothing else, skip the confirmation.

**Otherwise, take one research confirmation turn.** List each candidate thread with one line on which decision in the
plan it would settle and what goes wrong if the plan guesses instead. Recommend which to run, and offer named answers:
run the recommended threads, run a subset the user names, or run none. When you found no candidate, say so in one
sentence and ask whether the user wants anything researched before planning. Record the confirmed threads, and any the
user declined, in the decision log as one decision.

**Run each confirmed thread.** When `han-research:research` is among the available skills, invoke it through the Skill
tool once per thread, one thread at a time. Pass the thread's question verbatim as the question to research, and the
prototype request as background context only. Never frame it as a request for a plan, BECAUSE `research` treats a
request that also asks for another skill's output as hybrid and redirects it. Add these overrides:

- Write the report to `{folder}/artifacts/research/{thread-slug}.md`.
- Use the size the user named, or `small` when they named none.
- Run unattended. Do not ask the user anything. Resolve whatever you would have asked from evidence, and record it in
  the report.

When the call returns, confirm the report file exists and holds content, and note its path and its recommendation. Then
continue with the next thread. After the last thread, continue to Step 4. A research report is an input to this plan,
not the end of the run.

**When research cannot run**, because `han-research:research` is not available, the Skill call reports it unknown, or
a call returns without writing its report, do not run the research yourself. Record each thread that did not run as an
open research item for the plan's Open Items, naming why it did not run. Any decision that would have rested on it is
recorded as an assumption, and the Step 10 summary names each one.

## Step 4: Build the Design Tree

Enumerate the decisions the plan needs, in dependency order. Settle each tier before starting the next:

1. **Learning.** What questions does the prototype answer? What would a person running it see that answers each one?
   What does it explicitly not try to learn?
2. **Workflows.** What is the one primary workflow, start to finish, as a user experiences it? Which secondary
   workflows, usually one or two, do the learning questions also need? Each workflow becomes a mermaid diagram in the
   overview and a doc in the final documentation step.
3. **Core implementation.** Where does the code live, and on what stack? What components does each workflow need to run
   for real? Which of them are real and which are faked or stubbed? What is the one piece of core logic the prototype
   exists to prove?
4. **Proof.** What is the demo path for each workflow? Which few behaviors of the core logic get automated tests?

Keep each node a question with a candidate answer drawn from discovery and research. Do not add nodes for production
concerns (scaling, monitoring, rollout, hardening) unless a learning question is about one.

## Step 5: Interview Loop, One Branch at a Time

For each decision in dependency order:

1. **Resolve it from evidence when you can.** Re-check discovery, the research reports, and settled decisions. When
   the evidence answers it, record the decision with its citation and move on without asking.
2. **Otherwise draft a recommended answer**, with rationale and the alternatives considered.
3. **Apply the prototype test before surfacing it.** Does the item serve a learning question or a workflow demo? When it
   serves neither, the recommendation is to cut it, with the cut recorded per
   [scope-justification-rule.md](../../references/scope-justification-rule.md). When it does, ask whether a strictly
   simpler version serves the same question, and recommend that one. Speculative items with no accepted evidence go to
   `## Deferred (YAGNI)` with a reopening trigger, per [yagni-rule.md](../../references/yagni-rule.md).
4. **Surface it only when it needs the user's judgment**, one question per turn, per
   [operator-escalation-rule.md](../../references/operator-escalation-rule.md). Record the user's answer verbatim.
5. **Descend.** Check which dependent decisions the answer now settles from evidence, and continue.

## Step 6: Draft the Plan and the Decision Log

Invoke `han-communication:readability-guidance` to source the shared readability standard before drafting. Hold the
named audience: a developer who will build the prototype and a stakeholder who reads only the overview.

1. Write `{folder}/prototype-plan.md` from
   [prototype-plan-template.md](./references/prototype-plan-template.md). The template defines every section, which
   sections are lazily created, and what may appear in the overview versus the core implementation.
2. Write `{folder}/artifacts/decision-log.md` from [decision-log-template.md](./references/decision-log-template.md),
   with every decision settled in Steps 3 to 5 and an empty findings section.

Link a decision inline from the plan only where a reader would ask "why this and not something else?"

## Step 7: Dispatch the Review Team

Read [review-team-briefs.md](./references/review-team-briefs.md). It names the three reviewers, the rule for choosing
the architect, what each one receives, and the shared brief every one of them gets.

Launch `han-core:junior-developer`, `han-core:adversarial-validator`, and the chosen architect in a single message so
they run in parallel.

## Step 8: Resolve Findings with Evidence

When all three return, compile their findings. Do not dump raw findings on the user.

1. **Merge by substance.** Merge findings that raise the same point in different words into one record, carrying every
   originating reviewer's identifier (for example `JD-3, V2`).
2. **Strip blocking severity from unverified findings.** A finding whose last line starts `Unverified:`, and any finding
   resting on the same uninspected input, is labeled unverified and cannot block the plan. Keep it and verify it
   yourself where you can.
3. **Record each finding** as the next `F#` entry in the decision log, classified major (changes a decision, a
   workflow, or what is real versus faked) or minor (wording, a missing detail, a clarification).
4. **Resolve from evidence where you can.** Edit the plan and the affected `D#` entries, and fill the finding's
   `Resolved by:` field. A finding that adds work no learning question or workflow needs is resolved by cutting or
   deferring that work, per Step 5's prototype test.
5. **Escalate only what remains**, one question per turn per
   [operator-escalation-rule.md](../../references/operator-escalation-rule.md), stating how many are pending on the
   first. Never lead with an unverified finding as a blocker; say what could not be inspected inside the question.
   Record each question, its answer, and where the answer landed in the escalation register.

## Step 9: Finalize and Run the Readability Pass

1. Re-read the plan and the decision log together and fix what does not hold:
   - Every `D#` and `F#` link in the plan resolves to an entry.
   - Every entry's `Referenced in plan:` field names the sections that cite it.
   - Every build step carries a justification.
   - Every learning question is answered by at least one demo step.
   - The overview names no file, function, class, or library.
2. Dispatch `han-communication:readability-editor` with one Agent call. Pass it the path
   `{folder}/prototype-plan.md` and the named audience from Step 6. Tell it to rewrite prose regions only, to preserve
   every fact, and to leave unchanged every code fence, mermaid diagram body, table, section heading, and `L#`, `D#`, and
   `F#` identifier, because the decision log names headings as text and the identifiers must keep resolving. Apply its
   rewrite to the plan.
3. Read its fact-preservation report. When `Insertions` names a line whose quoted `source=` span is not in the plan,
   name it in the Step 10 summary and record it in the decision log's findings section, changing no text. Do not run
   your own self-check over the editor's output. When no usable report comes back, run the readability rule's
   self-check yourself over prose regions only and say so in the summary.

## Step 10: Present the Plan

Summarize for the user:

- The files written, with paths.
- The learning questions, each in one line.
- The research that ran, with each report's path and recommendation in one line, and any research item that did not
  run with the reason and the decisions now resting on assumptions.
- How many decisions were settled by evidence versus by the user, pointing to the decision log.
- The cut list, when anything was cut: what each entry would have done and why, in plain language. Say the user can
  reinstate any of it.
- What the plan fakes or stubs, in one line each.
- The key adjustments each reviewer drove, and any finding that stayed unverified.
- That the plan's last build step runs `/project-documentation` once the prototype works, and which workflow docs it
  will write.

Ask whether the user wants to change any section or considers the plan ready to build. To build it, the user can run
`/tdd` for the core logic the plan marks for tests and follow the plan's build steps for the rest.
