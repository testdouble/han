---
name: automated-test-planning
description: >
  Produce a standalone test plan by analyzing code, run as one test planning type: `standard` plans behavioral
  coverage, `edge-case` catalogs boundary and failure-mode tests, `concurrency` plans race and async tests, `security`
  plans negative security tests, and `characterization` pins current behavior before a refactor. Name a type first, or
  let the skill detect it from the request. Use when you need to create, generate, or draft a test plan for a branch,
  analyze test coverage, or identify what tests to write for specific files or directories. Does not produce a
  plain-language plan for a person to run tests by hand — use manual-test-planning. Does not write test code — use tdd.
  Does not refine existing plans — use iterative-plan-review. Does not review code quality, security, or style — use
  code-review. Does not evaluate architectural testability or structural coupling — use architectural-analysis.
argument-hint:
  "[type: standard | edge-case | concurrency | security | characterization | a type from .han/config.md] [file paths,
  directories, or description of what to test]"
allowed-tools:
  Bash(git *), Bash(find *), Read, Grep, Glob, Agent,
  Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/han-config-dir.sh")
---

## Operating Principles

- **Test behavior through the public API, never internals.** Every recommended test verifies observable behavior at a
  public seam: the inputs a real caller supplies, the outputs and side effects they observe, and the interactions the
  unit has with the other objects and services it collaborates with. Do not recommend tests that reach into private
  methods, internal state, or implementation structure — those tests pin the _how_ and break on every refactor. When two
  designs would produce the same observable behavior, the test must pass for both. If a behavior can only be observed by
  inspecting internals, that is a signal the behavior belongs at a different seam, not a license to test the internal;
  note it and move the recommendation to the public boundary that exposes it. This is the depth ceiling: cover the
  critical behaviors a caller depends on, and stop. Do not specify tests for every branch, every private helper, or
  every intermediate value.
- **YAGNI is a first-class operating principle for tests.** Apply the evidence-based YAGNI rule from
  [../../references/yagni-rule.md](../../references/yagni-rule.md). A test is worth recommending only when (a) the code
  under review commits to a behavior the test verifies and (b) the failure mode the test would catch is realistic for
  this codebase. Tests for code paths that don't exist yet, hypothetical adversaries the code doesn't face, hypothetical
  scaling problems the workload doesn't have, "completeness" with existing tests, or symmetry ("we have a test for
  create, so we should have one for delete") are YAGNI candidates and go to the Deferred Tests section with the trigger
  that would justify writing them. When many speculative low-level tests can be replaced by one durable behavioral test
  that catches the same realistic failure modes, recommend the single test instead. Every test is ongoing maintenance
  and a brittleness surface.
- **Every run is one test planning type.** The type file says what differs: who is dispatched, what they are told,
  which rules change the merge, and what extra section the plan carries. This file says what every type shares.
- **Dispatch in proportion to the question.** A narrow question gets the type's lead agent and a prose answer rather
  than a team and a full document. Never dispatch the full roster for a question a single agent can settle BECAUSE the
  dispatch overhead exceeds the work, and a reader who asked one question pays for a document they did not want.

## Project Context

- git installed: !`which git 2>/dev/null || echo "not installed"`
- CLAUDE.md: !`find . -maxdepth 1 -name "CLAUDE.md" -type f`
- project-discovery.md: !`find . -maxdepth 3 -name "project-discovery.md" -type f`
- personal config directory: !`bash "${CLAUDE_PLUGIN_ROOT}/scripts/han-config-dir.sh" 2>/dev/null || echo "$HOME/.claude"`
- project .han/config.md: !`cat .han/config.md 2>/dev/null || echo ""`

As your first action, use the Read tool on `.han/config.md` inside the `personal config directory` path above. A read
that returns no file is no personal configuration: continue silently. When that file or the `project .han/config.md`
probe supplies content, apply it per [config-rule.md](../../references/config-rule.md), which governs precedence
between the two files, relative-path resolution, and what to do with a file that reads but cannot be used.

## Test Planning Types

A test planning type names the one concern a run plans tests for. Each shipped type is a data file under
`references/types/`, and this table is the only list of shipped type tokens. Row order is the tie-break order when a
request reads as more than one type, and the last row is the type a request gets when it reads as none.

| Token              | File                                                                           | Purpose                                                          |
| ------------------ | ------------------------------------------------------------------------------ | ---------------------------------------------------------------- |
| `characterization` | [references/types/characterization.md](./references/types/characterization.md) | Pin what the code does today before a planned refactor           |
| `security`         | [references/types/security.md](./references/types/security.md)                 | Negative tests proving an attack through an entry point fails    |
| `concurrency`      | [references/types/concurrency.md](./references/types/concurrency.md)           | Tests proving the code behaves when work runs at the same time   |
| `edge-case`        | [references/types/edge-case.md](./references/types/edge-case.md)               | Boundary and failure-mode tests across every edge-case dimension |
| `standard`         | [references/types/standard.md](./references/types/standard.md)                 | Behavioral coverage gaps plus the riskiest edge cases            |

### The type-file contract

Every type file has a `# Test planning type: {token}` title and these six `##` sections, in this order, outside any
fence. A section with nothing to say holds the literal word `none`.

| Section                | Value form                                                                                                | Read at    |
| ---------------------- | --------------------------------------------------------------------------------------------------------- | ---------- |
| `## Purpose`           | one sentence                                                                                              | Steps 1, 4 |
| `## Detection signals` | one or more bullets, `- {phrase}`; `none` is allowed only in a type declared in `.han/config.md`          | Step 1     |
| `## Roster`            | `- Always:` comma-separated agents, the lead first; `- When relevant:` comma-separated agents, or `none`  | Step 2     |
| `## Instructions`      | `none`, or one blockquote appended to every agent prompt                                                  | Step 2     |
| `## Rules`             | `none`, or a numbered list of rules applied during the merge; a rule wins over the shared step it changes | Step 3     |
| `## Report section`    | `none`, or one fenced section layout followed by the rules for filling it                                 | Step 4     |

[scripts/test-planning-types.bats](./scripts/test-planning-types.bats) holds the table, the type files, the roster
table in Step 2, and the `argument-hint` in agreement. Run `npm test` after editing any of them.

### Test planning types and agents from `.han/config.md`

A team declares test planning types Han does not ship, and attaches its own agents to any type, in either config file
read at the top of this skill. [config-rule.md](../../references/config-rule.md) governs path resolution and which
file wins; the line formats and how this skill uses them are defined here.

```markdown
## Test Planning Types

- contract: .han/test-planning-types/contract.md

## Test Planning Type Agents

- standard: acme:mutation-tester
- contract: acme:pact-reviewer
```

**`## Test Planning Types`** names a token and the type file for it, one per line.

- **Token:** lowercase letters, digits, and hyphens, starting with a letter. A shipped token or a retired size word
  (`small`, `medium`, `large`, `dynamic`) is reserved, and its line is ignored with the note
  `{project|personal} .han/config.md: test planning type "{token}" is a reserved name and was ignored.`
- **Path:** resolves as `writing-voice` does. When both files declare one token, the project file's line wins; the two
  files' different tokens add together.
- **File:** follows the type-file contract above exactly. Its `## Roster` may name any agent available in the session.
- **When it is read:** only when its token is named. A configured type is never detected from a request, so its
  `## Detection signals` may be `none`. A project line whose file is missing or incomplete falls through to the
  personal file's line for the same token. When no usable line remains, the run stops before Step 2:
  `Test planning type "{token}" is declared in the {project|personal} .han/config.md as {path}, but {the file was not found | its "{name}" section is missing}. No test plan ran.`
  It stops rather than asking, because the repair is an edit to a file outside the conversation and a rerun is the
  retry. Its `## Instructions` and `## Rules` are operator-authored text, trusted as config is.

**`## Test Planning Type Agents`** names a type token, shipped or configured, and one or more comma-separated agents.

- A line is read only when its token is the run's type. A line naming a type that never runs is silent.
- Agent names match as `## Extra Agents` entries do: qualified or bare, case-insensitive. A name that does not resolve
  to a dispatchable agent is skipped with a one-line note. Both files' lines add together, and an agent named twice for
  one type runs once.
- On a full-plan run of that type, every attached agent runs, with no signal gate.

**An agent without a roster-table row** (one a configured type or a config line names) uses the roster table's last row
in Step 2.

## Step 1: Determine the Type, the Form, and the Scope

Resolve project config: read CLAUDE.md's `## Project Discovery` section for test command (under
`### Commands and Tests`, not `### Frameworks and Tooling`), language, and framework; fall back to project-discovery.md.
Store found values for use in later steps.

### Parse the argument string

Parse the raw argument string from the invocation by this grammar. Do not rely on any harness argument binding.

```
args         := [ retired-size ] [ type-token ] [ rest ]
retired-size := "small" | "medium" | "large" | "dynamic"
                (recognized only as the first token, and only when it is the whole string or the next token is a type token)
type-token   := a Token from ## Test Planning Types, or a token declared under ## Test Planning Types in either
                .han/config.md; only the first remaining token; one trailing ":" is stripped before matching
rest         := the remaining string, verbatim → $focus ("none provided" when empty)
matching     := tokens split on whitespace and compare case-insensitively; a quoted first token is never a type token
```

The parse uses the config read at the top of this skill, after dropping configured tokens that are reserved, so every
configured token is known before the first word is read.

- **A retired size word** is dropped with the note
  `Size options were removed from automated-test-planning; "{word}" was ignored.` Anywhere else it stays in `$focus`,
  so "large file uploads" keeps its first word.
- **A first token that is not a type token** stays in `$focus`, and the type is detected below.
- **A path named like a type** is written `./security` to be read as a path.

**Bind `$focus`** to `rest`, verbatim, or to the literal string `none provided` when it is empty. It carries the scope
(file paths, directories) and the description of what to test, and it is what Step 2's
`{any additional context from user arguments}` placeholder resolves to.

| Invocation                                                      | Type                           | `$focus`             |
| --------------------------------------------------------------- | ------------------------------ | -------------------- |
| `/automated-test-planning`                                      | `standard`, no type signal     | `none provided`      |
| `/automated-test-planning edge-case src/billing/`               | `edge-case`, named             | `src/billing/`       |
| `/automated-test-planning security: src/auth/`                  | `security`, named (colon gone) | `src/auth/`          |
| `/automated-test-planning what races can hit the retry queue`   | `concurrency`, detected        | the whole string     |
| `/automated-test-planning pin lib/invoice.rb before I split it` | `characterization`, detected   | the whole string     |
| `/automated-test-planning large`                                | `standard`, plus the size note | `none provided`      |
| `/automated-test-planning large security`                       | `security`, plus the size note | `none provided`      |
| `/automated-test-planning large file uploads`                   | detected from the whole string | `large file uploads` |
| `/automated-test-planning contract` (configured)                | `contract`, named              | `none provided`      |
| `/automated-test-planning ./security`                           | detected                       | `./security`         |

### Resolve the type

1. **Type token named.** Use it. A named type is never second-guessed.
2. **No type token.** Judge which shipped types' `## Detection signals` the request meets. Read the request's own words
   (`$focus`, plus the problem the conversation's earlier messages describe when `$focus` is `none provided`), never
   the file list BECAUSE the file list drives which specialists join a type in Step 2, and a branch that touches auth
   does not mean the person asked for a security plan. The signals are guidance written as phrases, not literal strings
   to match. When more than one type's signals are met, the earliest row in the table wins. When none are, the type is
   `standard`, the last row. Proceed without asking.

Read the resolved type's file in full, and check it against the type-file contract:

- **A missing section** in a shipped type file stops the run before Step 2, with nothing dispatched:
  `Test planning type file {path} is missing section "{name}". No test plan ran.`
- **A configured type** is read from the line that `Test planning types and agents from .han/config.md` above selects,
  with its fall-through and its own stop message when no usable line remains.

### Choose the form

Every type answers in one of two forms, chosen from the request's own words, never from the file count:

- **Focused answer** — the request names specific existing or proposed tests and asks whether they are worth writing,
  or asks one question a single agent can settle. Step 2 dispatches the type's lead agent (the first `- Always:` agent)
  alone, Step 4 answers in prose, and Step 5 skips its two reviewers.
- **Full plan** _(otherwise)_ — every step runs as written.

**Step 3 runs in full in either form.** Its behavioral, prerequisite, and YAGNI sweeps decide what may be recommended
at all, so skipping them would let a focused answer recommend a test that cannot be written without an out-of-scope
production change. Accept the user's override of the form.

### Determine scope

Check `git installed` from Project Context. If empty or `not installed`, skip to **Mode C** below.

Run `${CLAUDE_SKILL_DIR}/scripts/detect-test-context.sh` and parse its output. If `git-available: false`, skip to **Mode
C** below.

**Mode A: Full git context** — `git-available: true` and the output contains a `changed-files-start` block with content.

- If `$focus` names file paths, directories, or a description of what to test: use those as scope (do not go searching
  for plan files or try to locate plans)
- Otherwise: use the changed files list from the script output as scope

**Mode B: Uncommitted changes** — `git-available: true` but output contains `changed-files: none`.

- If `$focus` names a scope: use it as-is
- Otherwise: run `git diff` (unstaged changes), `git diff --cached` (staged changes), and `git status --short`
  (untracked files) to identify changed files; if any files are found, use those as scope
- If no files found in any of those commands, fall through to **Mode C**

**Mode C: No git / no changes found** — git missing, not in a repo, or no changes detected in any state.

- If `$focus` names file paths, directories, or a description of what to test: use those as-is
- Otherwise: use Glob to discover source files in the current directory, excluding `node_modules/`, `.git/`, `vendor/`,
  `dist/`, `build/`, `__pycache__/`, lock files; present the discovered files and ask the user to confirm scope

Build a list of source files to analyze: expand directories to find source files; identify relevant source files from
branch changes or project structure for descriptions.

### Announce the type

As the last thing Step 1 does, before anything is dispatched:

```
Test planning type: {token}: {Purpose} ({named | detected from "{the request's words that matched}" | no type signal in the request}{; declared in the {project|personal} .han/config.md})
Form: {focused answer | full plan}: {one-line reason}
Focus: {$focus}
```

When the type was detected or fell back to `standard`, add a fourth line, `Available types: {every shipped token}{,
every configured token}`, so the person can rerun with another. Accept the user's override of the type, the form, or
both.

## Step 2: Dispatch Testing Agents

**Build the roster** from the type file's `## Roster`:

- Every `- Always:` agent runs.
- A `- When relevant:` agent runs only when the file list carries its signal in the roster table below.
- Agents `## Test Planning Type Agents` attaches to this type run with no signal gate.
- Extra agents named in the project config's `## Extra Agents` list join under the same file-list-signal selection, per
  [../../references/config-rule.md](../../references/config-rule.md): dispatch one only when the file list carries a
  signal matching its stated specialty, and skip an entry that does not resolve to a dispatchable agent with a one-line
  note.

**In the focused form, dispatch the type's lead agent alone**, and skip every other agent above.

Launch the selected agents **in parallel**, in a single message, using the `Agent` tool with `run_in_background: true`.
Pass each agent the file list from Step 1. In Mode A or Mode B, include `on branch {branch}` in agent prompts if a branch
name was detected by the script; in Mode C or when no branch was detected, omit the branch reference entirely. When
`$focus` is anything other than `none provided`, include it in every agent prompt so they can focus their analysis.
When the type file's `## Instructions` is not `none`, append its blockquote to every agent prompt, after the
`{any additional context from user arguments}` text.

| Agent                                   | Signal, when named under `- When relevant:`                                                                                                                                                   | Series   | Prompt |
| --------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------ |
| `han-core:test-engineer`                | the file list carries behavior a caller depends on                                                                                                                                            | T1, T2   | 1      |
| `han-core:edge-case-explorer`           | the file list takes input from outside the process: request parameters, uploads, parsed files, environment, external API responses                                                            | EC1, EC2 | 2      |
| `han-core:concurrency-analyst`          | the file list touches threads, async/await, goroutines, actors, shared mutable state across requests, timers, locks, or message queues                                                        | C1, C2   | 3      |
| `han-core:adversarial-security-analyst` | the file list touches authentication, authorization, input validation, data isolation, session handling, crypto, file uploads, external API calls with secrets, or SQL/ORM query construction | SEC-001  | 4      |
| any other agent                         | its stated specialty matches the file list                                                                                                                                                    | X1, X2   | 5      |

1. `han-core:test-engineer` — prompt: "Analyze test coverage for the following files{on branch {branch} if
   applicable}: {file list}. Recommend tests only at the public API: the inputs a real caller supplies, the outputs
   and side effects they observe, and the interactions the unit has with the objects and services it collaborates with.
   Do not recommend tests that reach into private methods, internal state, or implementation structure — if two
   implementations would produce the same observable behavior, the test must pass for both. Cover the critical behaviors
   a caller depends on and stop; do not specify a test for every branch, private helper, or intermediate value. Apply
   the YAGNI rule from [../../references/yagni-rule.md](../../references/yagni-rule.md) — recommend a test only when the
   code commits to a behavior the test verifies AND the failure mode is realistic for this codebase. Symmetry,
   completeness, and hypothetical scaling are YAGNI; defer those to the Deferred Tests section with the trigger that
   would justify writing them. {any additional context from user arguments}"

2. `han-core:edge-case-explorer` — prompt: "Explore edge cases for the following files{on branch {branch} if
   applicable}: {file list}. Focus on inputs, integration points, and error paths observable through the public API
   and through interactions with collaborating objects and services — not internal state or private implementation.
   Apply the YAGNI rule from [../../references/yagni-rule.md](../../references/yagni-rule.md) — raise an edge case only
   when a real caller produces the input, the failure mode has plausible production trigger, or the case is
   critical-path correctness regardless of caller. Hypothetical adversaries the code doesn't face and symmetry-driven
   boundaries go to Dropped Edge Cases with the trigger that would justify revisiting. {any additional context from user
   arguments}"

3. `han-core:concurrency-analyst` — prompt: "Identify concurrency test gaps for the following files{on branch {branch}
   if applicable}: {file list}. Focus on race conditions, lock ordering, shared-resource contention, deadlock
   potential, and async error handling that should be covered by tests. {any additional context from user arguments}"

4. `han-core:adversarial-security-analyst` — prompt: "Identify negative security tests that should exist for the
   following files{on branch {branch} if applicable}: {file list}. Focus on exploit paths that tests could catch before
   production — authorization bypass, injection, broken isolation, insecure defaults. Return test recommendations, not
   general threat modeling. {any additional context from user arguments}"

5. Any other agent — prompt: "Identify the tests that should exist for the following files{on branch {branch} if
   applicable}: {file list}, within your specialty. Recommend tests only at the public API, and apply the YAGNI rule
   from [../../references/yagni-rule.md](../../references/yagni-rule.md). Rank each recommendation Critical, High,
   Medium, or Low. {any additional context from user arguments}"

Wait for every dispatched agent to complete and collect full output for processing in Step 3.

## Step 3: Merge and Prioritize

Combine findings from every dispatched agent into a unified, prioritized test plan. Apply the type file's `## Rules`
as you go: a rule wins over the shared step below that it changes, and a type whose `## Rules` is `none` runs these
steps as written.

1. **Classify findings** —
   - **han-core:test-engineer items** (T1, T2, ...): map High to CRIT or HIGH depending on the code path (security, data
     integrity, auth = CRIT; business logic, error handling = HIGH), Medium to MED, Low to LOW.
   - **han-core:edge-case-explorer items** (EC1, EC2, ...): map directly — Critical to CRIT, High to HIGH, Medium to
     MED, Low to LOW.
   - **han-core:concurrency-analyst items** (C1, C2, ...) when dispatched: races on auth/billing/isolation = CRIT;
     realistic load contention, async error swallowing = HIGH; theoretical interleaving = MED.
   - **han-core:adversarial-security-analyst items** (SEC-NNN) when dispatched: every item lands at CRIT. Retain the
     SEC-### cross-reference in the unified item so the source is visible. CRIT ranks the finding's severity and says
     nothing about whose ticket the fix belongs to; the prerequisite sweep below still applies to every one of them.
   - **Items from any other agent** (X1, X2, ...): map Critical to CRIT, High to HIGH, Medium to MED, Low to LOW.
2. **Apply the behavioral sweep** — walk every surviving recommendation and confirm it verifies observable behavior at a
   public seam (caller-supplied inputs, observed outputs and side effects, interactions with collaborating objects and
   services). Rewrite any item that asserts on private methods, internal state, or implementation structure so it tests
   the same behavior through the public boundary; if no public seam exposes it, drop the item and note that the behavior
   should be observed at a higher level rather than pinned to internals. Collapse multiple low-level items that protect
   the same observable behavior into the single behavioral test that catches the same realistic failure modes.
3. **Apply the prerequisite sweep** — walk every surviving recommendation and ask what has to be true before the test
   can be written at all. An item whose test approach needs a production-code change first, meaning an added `order`,
   a new validation, a changed return value, a schema column, or any other edit to shipped code, is not a test to
   write. It is a production change wearing a test's clothes, and folding it into the plan hands the implementer a code
   change nobody authorized. Move it out of the priority tiers into Blocked by a Production Change, recording the
   change it needs, the file that would carry it, and who else consumes that file, so a reader can see the blast radius
   and open a separate ticket. Run this sweep before IDs are assigned, and run it over security items too: an honest
   finding at CRIT is still out of scope if it cannot be tested without first changing shipped code.
4. **Assign unified IDs** — sequential IDs: TP-001, TP-002, TP-003, etc. Include the original agent ID as a
   cross-reference (e.g., "TP-001 (from T3)", "TP-002 (from C1, concurrency)", "TP-003 (from SEC-001, security)").
5. **Order by priority** — interleave items from every agent by priority: all CRIT items first, then HIGH, then MED,
   then LOW. Within each priority level, order by the agent's own ranking.
6. **Cap at 40 items** — keep a maximum of 40 items total, prioritized by severity. Security items (SEC-derived) are
   exempt from the cap. If more than 40 non-security items exist, note how many were omitted and recommend running the
   skill again after addressing high-priority items.
7. **Apply the YAGNI sweep** — walk every test recommendation that survived classification and apply
   [../../references/yagni-rule.md](../../references/yagni-rule.md). Demote any test whose justification reduces to
   "completeness", "best practice", "for future flexibility", symmetry with another test, or hypothetical
   scaling/adversaries the change doesn't touch — these go to the Deferred Tests section with a
   `Reason: YAGNI — {gate failure}` and the trigger that would justify writing the test (a third real customer hits the
   edge case, the feature actually ships the path, a measured production failure occurs, etc.). When several recommended
   low-level tests can be replaced by one durable behavioral test that catches the same realistic failure modes, replace
   them with the single test and record the dropped low-level tests under Deferred with
   `Reason: YAGNI — single behavioral test catches the same realistic failure modes`.

## Step 4: Generate Output

Before generating, invoke `han-communication:readability-guidance` to source the shared readability standard into your
context, then apply it as you write the plan's plain-language spine (Summary, What Needs Testing and Why, What Each Test
Covers), holding the named audience: the engineer who will implement the tests. The frame governs how a fact is said,
never whether a required fact appears — keep the file:line references, test levels, and TP-IDs the plan depends on.

**In the focused form, do not use the template.** Answer in prose: the verdict on what was asked, the reasoning that
settles it, and any test worth writing, with the file:line references and test levels the engineer needs. Open with
the one-line `Test planning type:` header from the template. Write no section that the question did not ask for BECAUSE
a reader who asked one question should not have to search a nine-section document for its answer. Skip the rest of
this step's template rules and go to Step 5.

In the full-plan form, use the template at [template.md](./references/template.md) for the output structure. The test
plan leads with plain language and defers the implementation detail.

**The type's report section.** When the type file's `## Report section` holds a section layout rather than `none`,
render it in the template's type-section slot, filled by the rules that follow the layout in the type file. A type
whose value is `none` renders nothing in the slot.

**Omit a section no dispatched agent feeds.** Deferred Tests comes from `han-core:test-engineer` and Dropped Edge Cases
from `han-core:edge-case-explorer`; when the type's roster did not run that agent, leave the section out rather than
writing its "none" line, BECAUSE "no test cases were deferred" claims a check that never happened.

**Writing rules:**

Lead with behavior. These rules make the plan a human-readable overview first and an implementation outline second:

1. **Lead with the why.** Write the Summary, What Needs Testing and Why, and What Each Test Covers in plain language
   before the `## Technical Reference` region. Describe what needs testing and what would break without it, in
   functional terms a reader who has not seen the code can follow. Name files, types, and test levels only where they
   aid understanding.
2. **Summary is prose plus bullets.** Open with a 2-4 sentence plain-language paragraph: what was analyzed, the overall
   state of coverage, where the biggest risk sits, and what to test first. No file paths, no TP-IDs, no framework jargon
   in the paragraph. Then the scannable orienting bullets.
3. **What Needs Testing and Why groups the work into themes.** Cover the 2-4 themes a reader can hold in their head
   (e.g. "Authorization", "Payment edge cases", "Concurrent writes"), not every item. For each, explain in everyday
   terms what behavior needs coverage and why it matters — what could break, who is affected. End each theme by naming
   the test IDs that fall under it so the reader can jump to detail.
4. **What Each Test Covers narrates the tests in plain language.** Walk the tests in priority order. Lead each line with
   its test ID so it cross-links to the Technical Reference, then state what behavior it protects and what would break
   untested — not how to write it. Summarize a long low-priority tail in one line rather than listing each.
5. **Technical Reference is supporting detail.** Place the per-item Test Plan (with test level, code paths, test
   approach, priority justification), Deferred Tests, Dropped Edge Cases, Coverage Summary counts, and Scope under the
   `## Technical Reference` region, below the plain-language spine. A reader who only needs to know what to test and why
   can stop above.

**Fill in all sections:**

1. **Test planning type** — The one header line under the title: `**Test planning type:** {token}: {Purpose}`.
2. **Summary** — Plain-language paragraph plus orienting bullets (scope, coverage health, most significant gap, where to
   start, and how many items the prerequisite sweep blocked). This is the qualitative coverage assessment, promoted to
   the top and written for a non-author. The blocked count belongs in the Summary because a caveat buried under the
   Technical Reference loses every attention contest to a CRIT label above it.
3. **What Needs Testing and Why** — The themes, in plain language, each ending with the test IDs it covers.
4. **What Each Test Covers** — Every meaningful test as a plain-language line led by its TP-ID.
5. **The type's section** — The type file's `## Report section`, when it is not `none`.
6. **Technical Reference → Test Plan** — All items from Step 3, grouped by priority tier. Every test plan item should
   include file:line references from the agent output, and preserve agent detail — carry through the test approach, code
   paths, and risk assessments into the merged output.
7. **Technical Reference → Deferred Tests** — Items the han-core:test-engineer excluded due to brittleness risk.
8. **Technical Reference → Dropped Edge Cases** — Items the han-core:edge-case-explorer intentionally excluded.
9. **Technical Reference → Blocked by a Production Change** — Items the prerequisite sweep moved out of the priority
   tiers, each with the production change it would need, the file that would carry it, and that file's other consumers.
   Write each one as separate work to be ticketed, never as a test this plan asks anyone to write.
10. **Technical Reference → Coverage Summary** — Counts by priority tier.
11. **Technical Reference → Scope** — Test planning type, scope type, file count, branch, language, test framework, and
    the file list.

## Step 5: Review the Output

**In the focused form, skip the two reviewers below** and go straight to the readability editor and the self-check
that follow them. The two reviewers audit a document's structure and its plain-language layer, and a focused answer has
neither BECAUSE it is a few paragraphs rather than a layered document.

In the full-plan form, dispatch two reviewers against the generated test plan, **in parallel**, using the `Agent` tool. The plan is produced
in-channel, so embed the full plan text in each agent's prompt (in place of `{plan text}` below). If the plan was
written to a file, pass that path instead and let the agent read it.

1. **Launch han-core:information-architect agent** — prompt: "Audit the following test plan for findability,
   orientation, and comprehension. The intended audience is an engineer or technically-literate stakeholder who needs to
   understand what needs testing and why before reading the implementation detail. Check: (1) Do the plain-language
   Summary, What Needs Testing and Why, and What Each Test Covers sections appear before the `## Technical Reference`
   region? If the plain-language content is missing or sits below the reference detail, that is a finding. (2) Does the
   Summary paragraph read for someone who has not seen the code — no file paths, TP-IDs, or framework jargon? (3) Does
   the heading list let a scanning reader see where the plain-language overview ends and the deep Technical Reference
   begins? (4) Do the What Each Test Covers lines cross-link to their TP-IDs so a reader can move from plain language to
   detail? Return a list of structural edits; do not return an empty list unless the plan leads with plain language and
   defers the implementation detail.\n\n{plan text}"

2. **Launch han-core:junior-developer agent** — prompt: "Review the following test plan as a generalist teammate who has
   not seen this code. Reading only the plain-language sections (Summary, What Needs Testing and Why, What Each Test
   Covers), can you understand what needs testing and why it matters without dropping into the Technical Reference? Flag
   any plain-language line that is unclear, leans on undefined jargon, assumes context a reader would not have, or
   states a test without conveying what would break if it were missing. Return a list of clarity findings with the
   section and line they apply to; return an empty list only if the plain-language layer stands on its own.\n\n{plan
   text}"

Apply every actionable edit the agents return. For findings that require author judgment (scope or audience ambiguity),
surface them to the user with a recommended resolution; do not silently resolve.

Once every actionable edit is applied and the plan is final, dispatch `han-communication:readability-editor` (one Agent
call) to audit and rewrite the plan's prose against the readability standard. If the plan was written to a file, pass the
editor that file path; if it is in-channel, pass the plan text and apply the returned rewrite. Also pass the named
audience: the engineer who will implement the tests; the editor reads han-communication's own canonical rule, so pass no
rule path. It must preserve every fact and operate on prose regions only — never inside code fences, tables, or the
TP-NNN test identifiers, which must survive unchanged so they still resolve. Apply its rewrite to the plan.

Then run the standardized readability self-check (the shared standard is in your context from
`han-communication:readability-guidance`) over the plan's prose regions only — never inside code fences, tables, or the
TP-NNN identifiers. Confirm each criterion and fix any failure before presenting:

Run the readability rule's standardized self-check, which is already in your context from the `readability-guidance`
invocation above. Correct every failure before presenting. Its fidelity criterion is not optional: the standard governs
how the content is said, and drops a required fact only when the reader asked for less and losing it would not change
what they do next.
