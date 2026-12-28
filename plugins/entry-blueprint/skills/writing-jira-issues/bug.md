# Bug contract

The sections of a Bug for `writing-jira-issues`. `SKILL.md` holds the rules both types share: the two artefacts, *Open questions, Out of scope and Reference*, formatting and style.

## Sections

● always · ○ optional · — not there. "In the draft" is the attached markdown, "In the body" is the Jira description.

| Section | In the draft | In the body |
|---|---|---|
| Summary | ● | ● |
| Background/context | ○ history only | — |
| Steps to reproduce | ● | ● |
| Expected | ● | ● |
| Actual | ● | ● short prose, evidence verbatim |
| Impact | ● | ● |
| Acceptance criteria | ● | ● |
| Notes | ● (drop when you tested no negatives) | — |
| What we know / don't | ○ cause unknown | — |
| Solution | ○ cause known | — |
| Technical pointers | ○ cause unknown | — |
| Out of scope | ○ | — |
| Open questions · Dependencies | ○ | — |
| Reference | ○ gated | — |

## What each section holds

```
Summary             What goes wrong, in which screen, under which combination of settings. An
                    abstract: one or two sentences someone can triage from a list view. It
                    deliberately compresses Actual — that duplication is the point.
Background/context  Optional. Only when the defect has history a reader needs: the change it
                    regressed from, a precedent issue that established the pattern, a prior fix
                    that did not cover this path. Omit it for a defect that stands on its own —
                    most do.
Steps to reproduce  Role/permission needed, then numbered steps. Split into labelled cases when several inputs trigger it.
Expected            The correct behaviour as a rule. Functional — what the user should see or get.
Actual              The incorrect behaviour, precisely enough to become a test. Leads functional in
                    a sentence or two; verbatim evidence (stack trace, generated SQL, log excerpt)
                    goes beneath it, in the body as well as the draft.
Impact              Who is affected and what they can no longer trust. This drives priority.
Acceptance criteria Numbered flat list, each independently verifiable. Include the negative cases —
                    what must stay untouched — and a criterion covering the reproduction from
                    Steps to reproduce. Where the cause is unmeasured, the first criterion records
                    a baseline — row count, environment, method, run count. A reported figure is
                    never the baseline.
Notes               Which inputs trigger it and — importantly — which do not. Tested only, so drop
                    the heading when you tested no neighbouring cases. This is the one required
                    section that disappears when it would be empty.
```

Optional, appended in this order after **Notes**:

```
What we know / don't Any bug whose cause is unknown, not only a performance one. A table:
                    reported (not measured) · verified by reading code · not known · missing
                    instrumentation. Pairs with Technical pointers — that lists the candidates,
                    this bounds what is established.
Solution            Where the cause is known and an approach has been chosen. What to change, plus
                    one bullet per trap: code downstream that assumes what the change removes.
                    Numbered when there are alternatives, priority order, core change separated
                    from optional follow-ups.
Technical pointers  Where the cause is unknown. Candidate causes in priority order, each with the
                    real code and file:line, prefixed "starting points from static reading, not a
                    verified diagnosis." Never alongside Solution — see the routing table below.
                    On an unmeasured performance bug this is the bulk of the issue.
Out of scope        Decided exclusions a reader would otherwise assume are included — with the
                    issue key if the work lives elsewhere. Not a log of the requester's decisions.
Open questions      Undecided things, each with its options. Never decide one silently.
Dependencies        Only when something genuinely follows or feeds this, by key.
Reference           Gated, see `SKILL.md`. Cap it at where to start.
```

**Every negative in Notes must be one you tried.** A tested negative bounds the defect: it points at the mechanism, sizes the fix, and stops the implementer bouncing the ticket after a neighbouring case works. An assumed one ("probably doesn't affect exports") reads identically and closes off investigation on no evidence — drop it rather than hedge it.

**Summary is an abstract, Background/context is history — they are not the same job.** Summary exists so someone can triage from a list view, so it stays at one or two sentences and compresses what Actual says at length. Background/context adds what Actual cannot: where this defect came from. A three-paragraph Summary carrying mechanism, row counts and precedent has stopped being skimmable — split the history out. Note the asymmetry with a Story: a Story's abstract is its `User story` line, and a Story always needs Background/context because a change needs justifying, whereas a defect justifies itself.

**Expected and Actual are the Bug's functional description.** They hold behaviour, never a cause — the same standard Intended behaviour meets in a Story. "Expected: the query joins on the active agreement" is a cause masquerading as a requirement; write what the user should see or get.

**The prohibition is on causes, not on observations.** A stack trace, a log excerpt or the generated SQL is what actually happened, so it belongs in Actual: lead with the functional failure in a sentence or two, then paste the evidence verbatim beneath it. Never summarise it away to keep the section "functional".

**Technical pointers is gated on the cause being unknown**, not on the quality of the functional description. Where the cause *is* known, its content belongs in **Solution** instead:

| Situation | Section |
|---|---|
| Cause known, approach chosen | **Solution** — what to change, and the trap it leaves behind |
| Cause unknown, finding it is the deliverable | **Technical pointers** — candidate causes in priority order |
| Cause obvious from the behaviour, no approach decided yet | Neither. Expected/Actual is enough |

Never both. A technical guess alongside a chosen approach only anchors the developer on the guess. For an ordinary defect the cause is usually implied by the behaviour, so Technical pointers rarely applies here; when it does, see *Label hypotheses as hypotheses* in `SKILL.md`.

**An unmeasured performance bug:** Summary names the endpoint, the reported figure, and that it is unverified. Expected quotes the tier being targeted. Actual states the report as reported, naming the assumption it rests on. Technical pointers carries the weight.

**Never promote a reported figure to an acceptance criterion.** A second-hand "about eight seconds" is not a baseline. The first criterion records one; until then the figure stays labelled as reported wherever it appears.
