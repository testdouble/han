# Test planning type: security

## Purpose

Plan the negative tests that prove an attack through the code's entry points is refused.

## Detection signals

- "security tests", "negative tests", "abuse cases", "attack", "exploit"
- authentication, authorization, permissions, roles, or access control named as the worry
- injection, XSS, CSRF, SSRF, path traversal, or unsafe deserialization named as the worry
- tenant isolation, data leaks, PII exposure, secrets, or session handling named as the worry

## Roster

- Always: han-core:adversarial-security-analyst
- When relevant: han-core:edge-case-explorer

## Instructions

> Plan negative security tests only. Each test drives an attack through a public entry point, such as a request, a
> message, an upload, or a public method, and asserts that the attack is refused and leaks nothing. Say for each whether
> the attack succeeds against the code as it stands today. Return test recommendations, not a threat model. Edge-case
> explorer: report only hostile-input boundaries an attacker controls.

## Rules

1. **Every security item is CRIT and uncapped.** Items from `han-core:adversarial-security-analyst` land at CRIT, keep
   their SEC-### cross-reference, and do not count toward the 40-item cap. Edge-case items keep the shared mapping.
2. **Record whether the attack works today.** Each item's `Priority justification` ends with `Fails today: yes` when
   the attack succeeds against the current code, or `Fails today: no` when the test would guard a defense that already
   holds. A test that fails today documents an open vulnerability. The plan never includes the fix; the fix is separate,
   urgent work, and the Summary's most-significant-gap bullet names it.
3. **The prerequisite sweep still runs.** A test that fails today can still be written, so it stays in the plan. A test
   that cannot be written until shipped code changes, such as a missing seam to reach the entry point, goes to Blocked
   by a Production Change like any other item.

## Report section

```
## Open Vulnerabilities

- **{TP-ID}** (from {SEC-###}) — {what an attacker can do today, in one plain sentence}. The fix is separate work.
```

List every item whose justification ends `Fails today: yes`, in priority order. When none does, write the single line
`No tested attack succeeds against the code as it stands.` This section leads the reader to the work that cannot wait
for the tests.
