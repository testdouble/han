# Test planning type: concurrency

## Purpose

Plan the tests that prove the code behaves when work runs at the same time.

## Detection signals

- "race", "race condition", "concurrent", "in parallel", "at the same time", "two requests at once"
- "deadlock", "lock", "mutex", "contention", "thread safety"
- async, await, promises, goroutines, actors, workers, queues, or timers named as the worry
- duplicate processing, lost updates, or retries under load named as the worry

## Roster

- Always: han-core:concurrency-analyst, han-core:test-engineer
- When relevant: none

## Instructions

> Plan tests for concurrent behavior only: races, lock ordering, shared-resource contention, deadlock, async error
> handling, timers, and retries that overlap. For each test, say how it forces the interleaving it checks, such as a
> latch, a barrier, a controlled clock, or a stubbed queue that releases work in a chosen order. Do not recommend a test
> that relies on sleeps, timing, or repeated runs to make the race happen.

## Rules

1. **Priority follows what the race breaks.** A race on authorization, billing, or data isolation is CRIT. Realistic
   contention under normal load, and an async error that is swallowed, are HIGH. An interleaving that needs an unusual
   ordering to occur is MED. These replace the shared mapping for both agents on this type.
2. **A test must force its interleaving.** An item whose approach only makes the race likely (a loop, a sleep, many
   threads and a hope) is rewritten to force the ordering through a public seam. When no seam lets a test control the
   ordering, the item goes to Blocked by a Production Change, naming the seam it needs (an injectable clock, scheduler,
   or queue) BECAUSE a test that passes most of the time proves nothing about the run where it does not.
3. **Stay on the concern.** A `han-core:test-engineer` item that checks no concurrent behavior is out of this type's
   scope and is dropped, not deferred.

## Report section

```
## Interleavings Covered

| What runs at the same time | What could go wrong | How the test forces the order | Tests    |
| -------------------------- | ------------------- | ----------------------------- | -------- |
| {the competing operations} | {the outcome}       | {latch, barrier, clock, ...}  | {TP-IDs} |
```

One row per shared resource or operation pair the plan covers, in priority order of its highest test. Write the first
two columns in plain language a reader who has not seen the code can follow. An item that went to Blocked by a
Production Change gets no row here.
