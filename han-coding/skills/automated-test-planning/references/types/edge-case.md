# Test planning type: edge-case

## Purpose

Catalog the boundary and failure-mode tests the code needs, checked across every edge-case dimension.

## Detection signals

- "edge cases", "corner cases", "boundary values", "off-by-one"
- "how can this break", "what inputs break this", "what could go wrong with this input"
- malformed, empty, null, oversized, or unexpected input named as the worry
- a request for an exhaustive or thorough edge-case pass

## Roster

- Always: han-core:edge-case-explorer
- When relevant: han-core:concurrency-analyst, han-core:adversarial-security-analyst

## Instructions

> This is an exhaustive edge-case run. Check all six edge-case dimensions (3A Boundary Values, 3B External Input
> Messiness, 3C Integration Boundaries, 3D Type Coercion and Format, 3E State Dependencies, 3F Error Propagation)
> against every input, and trace each input to its origin rather than stopping at the immediate caller. Report every
> edge case a test could catch at a public seam, at every severity, and name the dimension each one belongs to.
> Concurrency and security specialists: report only the boundary and failure-mode conditions in your domain, not
> general coverage.

## Rules

1. **Every item is an edge case.** Each plan item's `Type` is `Edge case`, and its `Priority justification` names the
   dimension it came from (for example `3A Boundary Values`).
2. **Caller-blind boundaries are dropped.** A boundary value that no real call site or external input can produce goes
   to Dropped Edge Cases with the trigger that would bring it back, BECAUSE an exhaustive pass finds every boundary the
   signature allows and only some of them are reachable.
3. **Collapse boundaries one test can hold.** Several boundary values on one input that a single parameterized test
   covers become one item that lists the values, never one item per value.
4. **The cap still holds.** Exhaustive exploration widens what is checked, not what is kept. The 40-item cap applies,
   and the omitted count says how many lower-priority edge cases fell below it.

## Report section

```
## Edge Cases by Dimension

| Dimension                    | Checked | Tests          | Why nothing was planned |
| ---------------------------- | ------- | -------------- | ----------------------- |
| 3A Boundary Values           | {yes}   | {TP-IDs, or —} | {reason, or —}          |
| 3B External Input Messiness  | {yes}   | {TP-IDs, or —} | {reason, or —}          |
| 3C Integration Boundaries    | {yes}   | {TP-IDs, or —} | {reason, or —}          |
| 3D Type Coercion and Format  | {yes}   | {TP-IDs, or —} | {reason, or —}          |
| 3E State Dependencies        | {yes}   | {TP-IDs, or —} | {reason, or —}          |
| 3F Error Propagation         | {yes}   | {TP-IDs, or —} | {reason, or —}          |
```

Fill one row per dimension, every time. `Checked` is `yes` for every row on this type; a dimension the explorer reports
it could not check reads `no`, with the reason. When a dimension yielded no planned test, `Why nothing was planned`
says whether the code does not touch it or every case in it was dropped, so a reader can tell an empty dimension from
an unexamined one.
