# Story contract

The sections of a Story for `writing-jira-issues`. `SKILL.md` holds the rules both types share: the two artefacts, *Open questions, Out of scope and Reference*, formatting and style.

## Sections

● always · ○ optional · — not there. "In the draft" is the attached markdown, "In the body" is the Jira description.

| Section | In the draft | In the body |
|---|---|---|
| User story | ● | ● |
| Background/context | ● | first paragraph only |
| Current behaviour | ● | ● |
| Intended behaviour | ● | ● |
| ↳ Worked examples | ● (drop when the rule does not branch) | ● |
| Acceptance criteria | ● | ● |
| Solution | ● | — |
| Out of scope | ● | — |
| Open questions | ○ | — |
| Mockup · Copy & i18n | ○ UI change | — |
| Investigation findings (measured) | ○ you have measurements | — |
| Data-equivalence verification | ○ the change reshapes a query whose rows reach a consumer | — |
| Dependencies | ○ | — |
| Reference | ○ gated | — |

Optional sections go in the order of the table, after **Out of scope**.

## One contract for every Story

What varies between stories is which *optional* sections get appended, plus one spine section: Worked examples.

```
User story          As a <role that exists in this product>, I want <capability>, so that <outcome>.
Background/context  What today's behaviour is and why it is wrong, then where the rest of the
                    product already does it correctly, then any precedent by key. Two or three
                    paragraphs, no code. The first paragraph must stand alone — it is the only
                    one the issue body carries, so it has to work as the whole justification.
Current behaviour   Numbered. What happens now — error messages verbatim, see *UI language* — and
                    what the user or system is left with as a result.
Intended behaviour  Numbered. What must happen instead, including everything that stays the same,
                    said explicitly ("nothing changes for these cases"). Bold every key term, and
                    write every UI label as *UI language* says. The unchanged neighbours are the
                    half a reader cannot infer.
  Worked examples   A `###` sub-heading under Intended behaviour holding a decision table.
Acceptance criteria Numbered flat list. One per worked-examples branch, plus what gets stored, plus
                    the test expectation. Each independently verifiable by someone who read nothing
                    else.
Solution            Implementation-shaping notes: what changes, what drives the condition, and
                    every trap the change leaves behind. Two or three structural bullets, plus one
                    bullet per trap — never drop a trap to keep the section short.
Out of scope        Decided exclusions a reader would otherwise assume are included — with the
                    issue key if it lives elsewhere.
```

**The Current/Intended split is what makes the shape work.** A reader who knows neither can diff the two and see exactly what changes. Never collapse them into a single "Solution as rules" section — that forces every reader to reconstruct the delta themselves.

**Intended behaviour is the contract; Solution is advice.** Intended behaviour states what the system must do, is verifiable by someone who never opens the code, and would still be true if the feature were rebuilt in a different stack. Solution describes *this* codebase as it stands: what to touch and what will bite. Acceptance criteria are written off Intended behaviour and the worked examples, never off Solution.

**Solution must name the trap.** Its highest-value bullet is usually the one identifying code downstream that assumes a guarantee the change removes — a value that can now be absent, an ordering that no longer holds, a branch that becomes reachable. That bullet is invisible to every user and untestable as behaviour; omitting it means the implementer discovers it via a crash.

**Worked examples are a decision table, not prose.** One column per input that steers the rule, plus an Outcome column. Mark the rows whose result changes. Include the unchanged rows — they are the regression set, and the acceptance criteria are written straight off the rows:

| Input A | Input B | Input C | Outcome |
|---|---|---|---|
| no | – | empty | Rejected — "<the exact error message>" |
| yes | Type 1 | empty | **Accepted (new)** |
| yes | Type 1 | filled | Accepted — value retained alongside the flag |
| yes | – | empty | Rejected — "<the exact error message>" |

Cover, at minimum: each branch of the new rule, each branch that must stay unchanged, and the boundary where the two meet.

**Omit Worked examples when the rule does not branch on inputs.** A query reshape, a performance fix, a change with one outcome for every case — there is nothing to tabulate, and a one-row table is noise.

## Optional sections

Append only the ones that apply. Drop the heading entirely when it does not apply — an empty heading reads as unfinished work, not as a considered "none". A backend or tooling story typically uses none of them.

```
Open questions      Undecided things, each with its options. Never decide one silently.
Mockup              UI change. Screenshots, one per state, captioned. If none exists yet, keep the
                    heading and use it to name the states you need — never infer an unseen mockup.
Copy & i18n         UI change. Table of new keys, each with its text in every UI language the
                    product has. Drafted texts marked (to review), see *UI language*.
Investigation findings (measured)   Where you have measurements. Environment, method and run count,
                    then a before/after table.
Data-equivalence verification       Where the change reshapes a query whose rows reach a consumer —
                    a screen, an export, an API response. How output was proven unchanged. Not for
                    a count, an existence check or any query whose rows nobody sees; an
                    acceptance criterion covers those.
Dependencies        Only when something genuinely follows or feeds this, by key.
Reference           Gated, see `SKILL.md`. Cap it at where to start; a twenty-file list is a reading
                    assignment.
```

**A measured performance fix:** Current behaviour carries the real query in a fenced block, Intended behaviour the proposed one plus any alternative already rejected, with the reason. Acceptance criteria turn technical — execution plan, snapshots passing unmodified, before/after timings in the PR.

**A user-facing story** is the base contract plus Mockup and Copy & i18n. The mockup illustrates the states; it does not replace the rules.
