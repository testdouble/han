# Test planning type: characterization

## Purpose

Plan the tests that pin what the code does today, so a planned refactor can prove it changed nothing.

## Detection signals

- a planned refactor, restructure, rewrite, extraction, cleanup, or migration of code that is thin on tests
- "characterization tests", "golden master", "approval tests", "snapshot the current behavior"
- "pin the current behavior", "safety net before I change this", "lock in what it does now"
- legacy or untested code that has to change

## Roster

- Always: han-core:test-engineer
- When relevant: han-core:edge-case-explorer

## Instructions

> This plan pins what the code does today so a planned change can prove it changed nothing. Recommend tests that
> record the current observable output for given inputs, including output that looks wrong: pin it, flag it as a
> suspected defect, and never recommend changing it. Choose seams the planned change will keep, meaning the public entry
> points callers use, not the internal methods the change will move or rename. When the request names the planned
> change, cover the code it will touch first.

## Rules

1. **The planned change is the YAGNI evidence.** A test passes the YAGNI rule's first gate when the planned change
   touches the behavior it pins. When the request names no planned change, the file list stands in for it, and the
   Summary says so.
2. **Expected values come from running the code.** Each item's `Test approach` says to run the code with the stated
   input and record what it returns as the expected value, never to work the value out from reading the code BECAUSE a
   value derived by reading pins what the reader believes, not what the code does. For large or structured output,
   name an approval or snapshot test.
3. **Priority follows the planned change.** CRIT is behavior callers depend on that the change touches and no test
   covers. HIGH is touched behavior with partial coverage. MED is behavior next to the change. LOW is behavior the
   change does not touch. These replace the shared mapping on this type.
4. **Suspected defects are pinned, not fixed.** A pinned value that looks wrong stays in the plan as written, its
   `Priority justification` says `Suspected defect`, and it is listed in the report section below.
5. **A missing seam is a production change.** When the only way to observe a behavior is to change shipped code first,
   such as breaking a hard-wired dependency, the item goes to Blocked by a Production Change. Name the smallest seam
   that would expose the behavior, so the person running the refactor can make that one change safely before the rest.

## Report section

```
## Suspected Defects Pinned

- **{TP-ID}** — {what the code does today, and why it looks wrong, in one plain sentence}.
```

List every item whose justification says `Suspected defect`. When none does, write the single line
`No pinned behavior looked wrong.` These tests pass today on purpose; whoever owns the code decides separately whether
the behavior is a bug.
