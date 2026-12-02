# Prototype Plan: {Prototype Name}

<!--
Template for {folder}/prototype-plan.md. Copy it whole, fill every section, and delete these comments.

The plan has two halves, in this order:

1. **Overview.** The app or feature as a user would see it: what the prototype shows, what it answers, and how each
   workflow flows. No file, function, class, library, or command names appear here. Product-level names ("the sync
   service", "the upload screen") and user-observable states do. A stakeholder who reads only this half must still
   understand what the prototype demonstrates.
2. **Core Implementation.** Only what a developer needs to build the prototype: where the code lives, the components
   each workflow needs, the one piece of core logic sketched in code, the build steps, the core tests, the demo script,
   and the documentation step. File paths, library names, and code belong here.

Lazily created sections: write "Cut for Scope" and "Deferred (YAGNI)" only when something qualifies, and omit the
heading entirely otherwise. "Research Used" says "No research was run" when Step 3 ran none.

Identifiers: learning questions are L1..Ln, defined in this file. Decisions (D#) and findings (F#) live in
artifacts/decision-log.md and are linked inline as ([D3](artifacts/decision-log.md#d3-short-title)).
-->

## Overview

### What This Prototype Demonstrates

<!-- Two to four sentences: what a person will see working, for whom, and why building it now is worth it. -->

### Questions It Answers

<!--
One row per learning question. "How you will know" names what a person running the demo observes, not a metric the
prototype would need extra code to collect.
-->

| ID  | Question                     | How you will know                                  |
| --- | ---------------------------- | -------------------------------------------------- |
| L1  | {Can the app do X within Y?} | {What the demo shows that answers it, either way.} |

It does not try to answer: {questions deliberately left for later, or "nothing beyond the above"}.

### Primary Workflow: {name}

<!-- One paragraph on who starts it and what they end with, then a high-level mermaid flowchart. Keep the diagram at the
level a user would describe: steps and decisions they would recognize, not function calls. -->

```mermaid
flowchart TD
  A[User does the first thing] --> B{A decision the user sees}
  B -->|yes| C[What they see next]
  B -->|no| D[The other outcome]
```

### Secondary Workflow: {name}

<!-- Repeat this section for each secondary workflow the learning questions need, usually one or two. Omit it when the
primary workflow alone answers every question. Same shape: one paragraph, one mermaid diagram. -->

### What Is Real and What Is Faked

<!-- Plain language. Name each faked or stubbed piece, what a user would notice about it, and why faking it does not
weaken any learning question. Nothing a learning question tests may be faked. -->

- **Real:** {the parts that run for real}
- **Faked:** {piece}, {what the user notices}, {why that is safe for the learning questions}

## Core Implementation

### Starting Point

<!-- Where the code lives (an existing app and the folder to add to, or a new folder), the stack, and the one command
that runs it. Cite discovery or a decision for each. -->

### Components

<!-- Only the components the workflows need to run. "Workflows" names which workflows use it. -->

| Component | Responsibility | Real or faked | Workflows |
| --------- | -------------- | ------------- | --------- |
| {name}    | {one line}     | {real/faked}  | {Primary} |

### Core Logic

<!-- The one piece of logic the prototype exists to prove, as a short code sketch in the project's language. Enough to
show the shape and the hard part, not a finished implementation. Name the learning questions it serves. -->

```text
{code sketch}
```

### Build Steps

<!--
Ordered steps, each ending in something that runs. Every step carries a justification under the planning scope-justification rule: the work-item language it descends from, or the step it is a necessity
of. A step that cannot name one is cut, not written.
-->

1. **{Step title}.** {What to build.} Ends runnable when: {what you can run or see}. Justification: {source}.

The last step is always:

N. **Write the workflow documentation.** Once every workflow runs, run `/project-documentation` to document the
prototype as built, with one doc per workflow listed below. Each doc includes a high-level mermaid diagram of its flow.
Justification: the prototype's documentation requirement.

| Doc                       | Workflow  | What its diagram shows     |
| ------------------------- | --------- | -------------------------- |
| {primary-workflow-name}   | Primary   | {the flow at a high level} |
| {secondary-workflow-name} | Secondary | {the flow at a high level} |

### Core Tests

<!-- A few automated tests on the core logic only: the behaviors that, if wrong, would make a learning question's answer
untrustworthy. Name the test runner from discovery, or the decision that picked one. No other tests are planned. -->

- {Behavior under test}, serving {L#}.

### Demo Script

<!-- One subsection per workflow: the steps a person follows to run it and what they should see at each step. Every
learning question must be answered by at least one step here. -->

#### {Primary workflow name}

1. {Do this.} You should see: {that}. Answers: {L#, when it does}.

## Research Used

<!-- One line per report: its path, the question, and the recommendation the plan adopted or declined (with the D#). -->

- [{thread question}](artifacts/research/{thread-slug}.md): {recommendation}, {adopted or declined} ([D#](...)).

## Risks and Assumptions

<!-- Risks to getting a trustworthy answer from the prototype, and assumptions the plan rests on. Name each research
item that did not run and the decisions resting on it as assumptions. -->

## Cut for Scope

<!-- Lazily created. This is not a deferral: a cut carries no reopening trigger. One entry per cut: what it would have
done, in plain language, and why it was cut, with the citation. -->

## Deferred (YAGNI)

<!-- Lazily created. This is not a cut: each entry names its reopening trigger, under the YAGNI rule. -->

## Open Items

<!-- Questions still unanswered, research that did not run, and anything a reviewer raised that stayed unverified. -->

## Plan Records

- [Decision log and review findings](artifacts/decision-log.md)
- [Scope boundary](artifacts/scope-boundary.md)
