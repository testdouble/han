# Review Team and Briefs

The review team for a prototype plan is fixed at three reviewers. Step 7 of the skill dispatches them from this file.

## The team

| Reviewer                         | Identifier prefix | What it tests                                                                  |
| -------------------------------- | ----------------- | ------------------------------------------------------------------------------ |
| `han-core:junior-developer`      | `JD`              | Whether a developer could build the prototype from the plan without guessing.  |
| `han-core:adversarial-validator` | `V`               | Whether the prototype would run, and whether running it answers its questions. |
| The architect (chosen below)     | `SA`              | Whether the structure is the smallest one that runs every workflow for real.   |

**Choosing the architect.** Use `han-core:software-architect` when the prototype lives in one codebase or one
deployable, which is the usual case. Use `han-core:system-architect` instead when the core implementation crosses a
service or process boundary the prototype must exercise for real (two services talking, a queue between them, a
third-party API whose integration is a learning question). Name the choice and the reason in the message that launches
the team.

This skill selects nothing beyond the architect slot, so a config's `## Extra Agents` list does not apply to it.

## What each reviewer receives

Every reviewer receives the plan path `{folder}/prototype-plan.md`, the decision log path
`{folder}/artifacts/decision-log.md`, the boundary record path, every research report path, and the shared brief below,
verbatim. Then add the reviewer's own focus:

- **Architect.** Also pass Step 2's discovery record, because both architects work from findings rather than their own
  discovery. Ask it to treat the plan's Components, Core Logic, and Build Steps as the proposed structure and the
  discovery record as its findings. Ask whether any component, layer, or abstraction exists that no workflow needs to
  run, and whether anything a workflow needs is missing. Ask for a pseudocode sketch of any structural change it
  recommends.
- **Junior developer.** Run it in artifact-review mode over the whole plan. Ask it to find every place a builder would
  have to guess: unstated prerequisites, a build step that does not end runnable, a demo step with no observable
  result, a learning question that the overview and the demo script describe differently, and any term used before it
  is defined.
- **Adversarial validator.** Map its two targets onto this plan: the "evidence" is the discovery record and the
  research reports, and the "planned fix" is the prototype plan. Ask it to assume the plan fails, and to test these
  claims first: that the library, service, or API the plan relies on does what the plan says (check the research
  report's sources and the repository), that the core logic sketch would run, that each demo step actually answers its
  learning question rather than an easier adjacent one, and that nothing the plan fakes is the thing a learning question
  tests.

## The shared brief

> You are reviewing a prototype plan, not a production feature plan. A prototype is throwaway learning code: the least
> working code that runs each workflow for real and answers the learning questions in the plan's "Questions It Answers"
> table. Shortcuts the plan lists under "What Is Real and What Is Faked" are intentional; challenge one only when it
> fakes the thing a learning question tests. Do not recommend production concerns (scaling, monitoring, rollout,
> security hardening, a broad test suite) unless a learning question is about one, because they add code the prototype
> does not need. Recommending that something be removed is as valuable as recommending that something be added.
>
> Number every finding with your identifier prefix. For each one, cite the plan section and the evidence (a file path
> with a line, a research report section, or a quote from the plan), and say what should change. When a finding rests
> on something you could not inspect, end it with one line: `Unverified: could not inspect {the input}, because {the
reason}.` Write no files.
