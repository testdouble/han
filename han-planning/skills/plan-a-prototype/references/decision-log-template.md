# Decision Log: {Prototype Name}

<!--
Template for {folder}/artifacts/decision-log.md. Copy it whole and delete these comments.

This one file holds three records for the prototype plan at ../prototype-plan.md:

- Decisions (D#): every decision settled while planning, including which research threads ran.
- Review findings (F#): every finding the review team raised, merged by substance, and how each was resolved.
- The escalation register: every question taken to the user, the answer, and where it landed.

Numbers are assigned in order and never reused, so the plan's inline links keep resolving. Each entry's heading is
"### D3: Short title" or "### F2: Short title", which gives anchors like #d3-short-title. When an entry changes, update
the plan sections that cite it and the entries it links to, in the same pass.

A decision whose answer the user's request supplied directly, with no alternative worth weighing, may use the short
form: one bullet under "Short decisions". Every other decision uses the full form.
-->

## Decisions

### Short decisions

- D{N}: {title}. {One-sentence outcome.} Referenced in plan: {sections}.

### D{N}: {Short title}

- **Question:** {the question the decision answers}
- **Outcome:** {what was decided}
- **Settled by:** {evidence | user input | research report}
- **Rationale:** {why this answer}
- **Evidence:** {file paths, research report paths, or the user's words, each with its trust class per the evidence
  rule; or "No evidence at any tier" when there is none}
- **Rejected alternatives:** {each alternative a reasonable engineer might have chosen, with why it lost; or "None"}
- **Serves:** {L# learning questions or workflows this decision exists for}
- **Driven by findings:** {F# ids, or "None"}
- **Referenced in plan:** {plan section headings that cite this decision}

## Review Findings

<!-- Empty until Step 8. One entry per merged finding. -->

### F{N}: {Short title}

- **Raised by:** {every originating reviewer identifier, for example JD-3, V2, SA-1}
- **Finding:** {what the reviewer found, in one or two sentences}
- **Class:** {major | minor}
- **Unverified:** {what could not be inspected and why, or "No"}
- **Resolution:** {what changed in the plan, or why nothing did}
- **Resolved by:** {evidence | user input | cut | deferred}
- **Affected decisions:** {D# ids, or "None"}

## Escalation Register

<!-- One row per question taken to the user in Steps 5 and 8. Write "No questions were escalated" when there were none. -->

| Question                | Answer                        | Landed in                    |
| ----------------------- | ----------------------------- | ---------------------------- |
| {the question as asked} | {the user's answer, verbatim} | {D# or F#, and plan section} |
