# Test planning type: standard

## Purpose

Plan the behavioral tests the change needs, across coverage gaps and its riskiest edge cases.

## Detection signals

- a request for a test plan, or for the tests a branch, file, or directory needs, with no narrower concern named
- "coverage gaps", "what's untested", "what tests should I write"
- a finished implementation plan and the tests to write for it
- a question about whether a named test or spec context is worth writing

## Roster

- Always: han-core:test-engineer, han-core:edge-case-explorer
- When relevant: han-core:concurrency-analyst, han-core:adversarial-security-analyst

## Instructions

none

## Rules

1. **Breadth before depth.** The plan covers the behaviors a caller depends on first. Edge cases come from
   `han-core:edge-case-explorer` in its focused mode, which hunts only crashes, data corruption, and systemic failures.
   Never ask it for exhaustive exploration on this type BECAUSE the `edge-case` type exists for that, and a standard
   plan that carries the full catalog buries its coverage gaps under it.
2. **Specialists stay inside their signal.** Concurrency and security items enter only when their agent's signal fired
   on the file list. They are the slice of each concern a coverage plan needs, not the full plan the `concurrency` and
   `security` types produce.

## Report section

none
