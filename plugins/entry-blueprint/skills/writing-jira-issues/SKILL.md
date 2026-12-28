---
name: writing-jira-issues
description: 'Functional analysis and Jira issue authoring — the section contract, formatting and field conventions for stories and bugs. Use this when acting as business/functional analyst: turning a request, test finding, incident or performance investigation into a Story or Bug, writing acceptance criteria, refining or splitting an existing issue, or when asked to "create a ticket", "write a story", "log a bug" or "prepare refinement".'
---

# Writing Jira issues

## Overview

**The analysis is the work; this skill is about its shape.** Reading the code, finding the precedent and naming the open questions happens reliably without guidance. What drifts is *structure*: which sections, in which order, under which names, with which fields set. A well-analysed issue in the wrong shape still forces every reader to re-orient.

So this skill is a **section contract**, not a set of warnings. Assemble the parts listed for your work type, in order.

**Every Story uses one contract.** Capability work, backend work, tooling, a measured performance fix: same spine, different optional sections appended. Do not invent a variant template because the work "feels different" — if a section seems missing, it is an optional one you should be appending, not a new shape.

Bugs use a different register, because a defect report answers different questions.

## When to use

- Turning a request, test finding, production incident or performance investigation into a Story or Bug.
- Refining, restructuring or splitting an existing issue.
- Not for: sub-tasks (see *Never create these*), or PR descriptions (see the repository's `CLAUDE.md`).

## Step 1 — Investigate before writing

Every claim in the issue must trace to something you read. In order:

1. **Related issues, including comments.** Comments routinely amend acceptance criteria. Search for prior art on the same screen or query — prior art on the same area is a cross-check on the **type**, which the Step 2 table decides. It never tells you the format: that is fixed by the contract in Step 3, never copied from an older issue.
   **Always scan for a duplicate, and keep the result out of the issue.** If you find one, stop and tell the user in the chat — give the key and the distinguishing symptom, and let them decide whether to file, amend the existing issue, or drop it. If you find none, say nothing: a clean search is not a finding, and it never becomes a section, a note or a line in the description.
   **A precedent is not a duplicate, and it does belong in the issue.** An earlier issue that established the convention at stake, fixed the same mechanism elsewhere, or set the pattern this work follows goes in Background/context by key. The "say nothing" rule above covers the *search*, not what the search turns up.
2. **`git log` on the area.** Recurring defects usually have a prior fix that names the mechanism.
3. **The code itself.** The handler, the entity, the query, the configuration, the generated output.
4. **Attachments and inline images.** Jira media is auth-gated and cannot be fetched with `WebFetch`. If you cannot open one, **say so and ask for it to be pasted into the chat** — never infer what a mockup shows.

**Correct the requester's vocabulary against the code.** The word a stakeholder uses for a filter, a status or a field is often none of: the label on screen, the key behind it, or the entity property it maps to. Write what exists, and say so when you have substituted a term.

## Step 2 — Decide whether to file, then choose the type

**First ask whether there is an issue at all.** Not every report becomes one. Three outcomes end the work here:

| What you found | What to do |
|---|---|
| The reported thing does not exist — wrong build, wrong screen, wrong word for it | **Do not file.** Report the negative finding to the user in the chat, with the evidence that rules it out and the questions that would settle it |
| It already works, or already exists in the form asked for | **Do not file.** Say so in the chat, and show where |
| A duplicate covers it | **Do not file.** Give the key and the distinguishing symptom, and let the user decide |

**A negative finding is a real deliverable, and it never becomes an issue.** "I searched every branch and this does not exist" is often the most valuable thing an analyst produces, but there is no section for it in either contract — every required Bug section is unfillable when the reported behaviour is not real. Write it up in the chat: what you checked, what rules the report out, and the two or three questions that would resolve it. Never soften a report you cannot evidence into an issue that looks fileable.

**The requester's premise can be wrong, not just their vocabulary.** They may ask for something that exists, describe a screen that has no such control, or report against a branch build. Check the premise before you check the wording. Where the premise is partly wrong — the capability exists but is broken, or exists in a weaker form — say so in the chat, then let reality shape Current behaviour rather than writing the issue the requester imagined.

Once you are filing, choose the type:

| Situation | Type |
|---|---|
| New or changed user-facing capability | **Story** |
| The capability exists but is defective, and the requester is asking for it to work properly | **Story** — the defects go in Current behaviour and Solution |
| Product behaves incorrectly against intended behaviour, nobody asked for a change | **Bug** |
| Internal change, no user-visible behaviour change | **Story** |
| Performance: symptom reported, **cause not yet measured** | **Bug**, plus *What we know / don't* and *Technical pointers* |
| Performance: **cause measured**, specific fix named | **Story**, plus *Investigation findings*, and *Data-equivalence verification* where its condition holds |

**The performance discriminator is "has the cause been measured yet?", not "did a user complain?".** A complaint with no measurement is an investigation: the deliverable is a baseline and a diagnosis, which is Bug-shaped. A measured cause with a named reshape is planned work, which is Story-shaped.

**Do not route on "it breaches the performance norm".** Such norms are usually percentile-based — for example 90% within 1s, 99% within 5s, 99.9% within 10s — so a single anecdote of "about eight seconds" cannot establish a breach at all. Which tier is violated depends on frequency, which is exactly what has not been measured. Cite the norm as the target; never as the trigger.

**Do not determine the parent Epic yourself.** Set a parent only when the user names one; otherwise leave it empty. Never work from a remembered list of Epics, and never infer a parent from what neighbouring issues are parented to — an Epic that looks like a fit routinely isn't, and a wrong parent quietly misfiles the work where the wrong people own it. Many stories have no parent at all, so empty is a correct outcome, not an omission. If you believe the work belongs under an Epic, say so and let the user decide.

## Step 3 — Assemble the sections

**The section lists in `story.md` and `bug.md` are closed. Never invent a section.** If something you want to say has no section, it belongs in an existing one, in a comment, or in the chat — not under a heading you made up. A reader scanning a tracker learns where each kind of information lives; a one-off heading breaks that for everyone, and headings invented to record your own process ("Analysis", "Findings so far", "Duplicates checked", "Assumptions") record work nobody asked to read.

Work you did that produced no finding is not content. Say it in the chat if it matters.

**Match the weight of the issue to the weight of the change.** The contract says which sections exist, not how long they run. A small change gets a short issue: three or four numbered points per behaviour section, a worked-examples table with a handful of rows, acceptance criteria in single figures. Reserve the long form for work that genuinely branches. Following every rule at maximum length produces an issue nobody finishes reading, which fails the same reader the contract is written for. If Current behaviour runs past about eight points, or acceptance criteria past about ten, you are probably describing the subsystem rather than the change.

### Read the contract for your type

**Read one of these now, before you write a section.** It lists the sections, their order, what each holds, and which ones the issue body carries.

- Story → `story.md`
- Bug → `bug.md`

`examples.md` holds a complete worked Bug and Story, draft and body. Read it only when the contract leaves you unsure what a section should look like.

**Changing a contract means changing `examples.md` in the same edit.** A stale example beats the rule it contradicts, because people copy what they can see.

### Two artefacts: the issue body and the attached draft

Every issue you create produces two things.

1. **The issue body.** A lean subset of the contract: the sections marked under "In the body" in the contract's table.
2. **The full draft, as a markdown file, attached to the issue.** Every section the contract calls for, including the ones the body leaves out.

The body is what people read in Jira. Keep it short enough to read in one pass. The attachment carries the complete analysis for whoever picks the work up.

Write the markdown file first, then cut the body down from it. Never write the body first and pad it out afterwards. Cutting keeps the two consistent; padding invents facts that were never analysed. Where users see another language than English, add the users' text the cut removed (see *UI language*). Save the body as a markdown file of its own too: the independent review (see *Verify*) reads both files.

Name the draft for its subject while you write it — `migration-run-summary.md` — then rename it to the issue key once the issue exists. If no attachment tool is available, say so and hand the file to the user to attach, telling them what to rename it to.

Write the description as **Markdown**, not wiki markup — `## Heading` and `-` bullets, never `h2.`.

### Open questions, Out of scope and Reference

These rules are the same for a Story and a Bug.

**Put every open question to the requester while drafting, and drop the ones they answer.** The section carries only what is still genuinely undecided when the issue is created — a product call nobody has made yet, or a decision waiting on someone who is not in the conversation. Creating an issue that still asks something the requester already told you is a drafting failure, not diligence. Most issues end up with no Open questions at all.

**When you cannot reach the requester, keep the questions and hand them over.** Drafting without anyone to ask is normal. Write the section, and list the same questions in the chat so the user can answer them before the issue is created — say plainly that they are unanswered rather than guessing. Never silently pick an answer to empty the section.

**Out of scope vs Open questions** — they collide constantly, so the rule is:

| The item is… | Goes in |
|---|---|
| Undecided, and someone must decide it | Open questions, with the options |
| Decided, and excluded | Out of scope, with the key if it lives elsewhere |
| A separate defect you found while analysing | Out of scope, named as its own Bug — never silently folded into this story |
| The same weakness on a path that has a supported preferred alternative | Nothing. Don't mention it, don't file it |
| Something the requester ruled out that nobody would have expected anyway | Nothing. It's a transcript of the conversation, not a boundary |

**Out of scope is not a log of the requester's decisions.** Apply one test to every bullet: *would a reader who was never in the conversation assume this was included?* If not, drop it. Answering "no logging" or "not that endpoint" when asked settles the scope; it does not earn a line. A section full of exclusions nobody would have expected reads as a considered product boundary while actually being drafting process — the same failure the closed-list rule names, applied to a section instead of a heading. Keep the bullets a reader would otherwise have to ask about, and say the rest in the chat.

**Before spinning a related weakness out into its own issue, ask whether the affected path is one the product wants used at all.** A route that exists as a deliberate low-ceremony escape hatch — a CRUD endpoint that applies only basic business logic, an admin-only bypass, a legacy import — is not held to the same standard as the supported route. When a correct alternative exists and is the preferred way to do the job, a weakness on the lesser path is not a backlog item, and mentioning it in Out of scope reads as an invitation to file it.

**The test is whether an alternative exists, not how rough the path looks.** A one-off operator CLI with no polish is still the only way that data gets in; a weakness there has no preferred alternative to fall back on, so it is a real backlog item. Rough and optional are different things.

**Add Reference only when the implementer has nothing to search on without it.** A well-written body already hands over the identifiers: the verbatim error message, the rule being changed, the entity, the field, the endpoint. Anyone can grep those, so a file list adds nothing and starts going stale the moment the code moves. Include the section only when the relevant code is genuinely unfindable from the issue's own terms — no distinctive string to search for, a generated or configuration-driven path, behaviour spread across a layer a reasonable search would not reach, or a surprising mechanism that needs pointing at. Then give the starting point, not the reading list. If you find yourself adding Reference to compensate for a vague Current behaviour, fix Current behaviour instead.

## Formatting

| | Convention |
|---|---|
| Issue title (the Jira summary field) | Sentence case. No bracketed area tag (`[MigrationTool]: …`) — but name the subsystem in the sentence when the title is meaningless without it. Not to be confused with a Bug's **Summary** section |
| Headings | `##` per section, no repeat of the issue title |
| Acceptance criteria | Numbered flat list |
| Open questions | Prose bullets, each with its options |
| Data-heavy content | Tables, not prose — import models (Field \| Type \| Max Length \| Notes), default values, lookup mappings |

Where a project you are writing into visibly uses something else, follow the project. Check recent issues before assuming.

### UI language

**When the product's users see another language than English, read `ui-language.md` before you write the draft.** It says how to write every label, action, message and example input. When the UI is only in English, skip it.

## Field conventions

| Field | Convention |
|---|---|
| Labels | Leave empty unless the project actively uses them — check recent issues before setting one |
| Components | Same |
| Priority | Projects use the full range. Read recent issues to learn what earns each level, and default to the middle one unless data loss, production impact or a blocked release says otherwise |
| Parent | Only the Epic the user names. Never choose one yourself; empty is a correct outcome |

Where the report came from belongs in a **comment**, not the description. If you are drafting rather than creating the issue, hand the comment over as text alongside the description — don't fold it into the body to avoid the extra step.

## Writing style

Write short sentences. One idea per sentence.

**Explain things in a fixed order.** Four steps, always this sequence:

1. Who acts, and why the thing at stake matters to them.
2. What happens in the flow.
3. What that means for the affected party.
4. Why the current workaround does not solve it.

Give each step its own sentence, or its own small group of sentences. Do not merge them. Skip a step only when it does not apply.

**Two things never go in one sentence:**

- Actor, event, mechanism and limitation together. Split them across the four steps.
- Value, problem and workaround chained through a colon and commas. Use separate sentences.

**A `User story` line holds one role, one capability, one outcome.** No second or third actor. Identifiers and field names are fine when they make the capability concrete — what the line must not carry is a second actor, the mechanism, or a chain of outcomes.

Before:

> As a scheduler user, I want the nightly job to stop failing with an out-of-memory error caused by an unscoped include on the product's standards collection, so that agreements expire and the downstream exports, which currently show stale data, become correct again.

After:

> As a scheduler user, I want expired agreements to be closed automatically, so that reports show current data.

The error, the cause and the stale exports did not disappear. They moved to Current behaviour, Solution and Impact, where each one gets its own sentence.

**Repackage, do not trim.** Splitting a sentence must never drop a fact. If a long sentence carried five facts, the short sentences that replace it carry the same five. Length is not the goal. One idea per sentence is the goal.

**Use plain English.** Pick the ordinary word over the impressive one. Readers scan at speed, and many are not native speakers.

## Content rules

- **One rule beats exhaustive cases.** Where several different causes lead to the same outcome, write one rule that says so instead of a branch per cause. Every extra branch is behaviour to build, translate and test. "A line that does not commit is counted as failed" carries five causes; five criteria naming them separately carry the same meaning at five times the cost, and go stale the moment a sixth cause appears.
- **Worked examples for any rule with arithmetic, boundary or combination semantics.** A notice-period or eligibility rule needs its edges spelled out in prose: *"if today is 31 May, the end date must be 30 June or later."* A rule driven by a combination of inputs — a validation rule, a permission matrix, a status transition — needs the decision-table form instead: one column per input, plus an outcome. In a Story that is the Worked examples section; in a Bug the table goes under Expected. Either way, three examples per branch beats a paragraph.
- **Evidence verbatim, not paraphrased.** Paste the stack trace, the generated SQL, the measurement table, the error message (see *UI language*). Summarising evidence removes the part the developer needs.
- **Label hypotheses as hypotheses.** When you traced a cause statically but could not reproduce it, say so and frame the section as diagnostic steps in priority order — *"starting points, not a verified diagnosis"*. An asserted wrong cause is worse than an honest list.
- **Distinguish measured from reported.** State environment, method and run count for real numbers; mark estimates as estimates and say where they came from.
- **Screenshots inline** at the criterion they illustrate, not collected at the end — except in a dedicated Mockup section.
- **Descoped items struck through**, not deleted, so the decision history survives.
- **Cross-references**: bold keys inline (**ABC-1234**). Always the parent Story/Bug, never a sub-task number.
- **Code**: identifiers, keys and paths in backticks; multi-line in fenced blocks with a language tag.
- **Tense**: present/future. The issue describes what should happen, never what was done.
- **i18n keys follow the convention that dominates the existing keys** in the codebase, not the one proposed in an older issue. Check before inventing a key.
- **UI texts you write are drafts, marked *(to review)***. A text copied from the product's own files carries no mark, and a text the product has in only one language is never translated (see *UI language*). A native speaker confirms before anything lands in a translation file; never hand-edit one from an issue.
- **Roles come from the code that defines them**, never from Jira prose. Issues routinely use role names that do not exist in the product. Write the user story against a role that exists, and flag the mismatch to the requester rather than silently substituting.
- **Don't decide product questions.** A change to *which rows a user sees* is a product decision. Put it in Open questions with the trade-off, not in an acceptance criterion.
- **No acceptance criteria for scenarios that cannot happen in operation — but always report the edge case in the chat first.** Reachable in code is not the same as reachable in practice. The code shows what is possible; the domain expert knows what occurs, and that is their call to make with the finding in front of them. What is being decided is only where it lands: an acceptance criterion, one `Out of scope` bullet, a remark for the tester in a comment, or a Bug of its own. Never drop a finding silently to keep the issue small.

## Never create these

**Where the project's Jira automation generates `Implementation`, `Code review` and `Test` sub-tasks** on creation of a Story or Bug, creating them by hand produces duplicates. Write the parent issue and stop. Check how the project behaves before creating any sub-task.

Create a sub-task by hand only for genuine one-off work outside that triad (e.g. *"Delete test environment databases after merge"*), with a specific summary.

## Verify

### Before you write

- [ ] Every claim traces to code, a comment, `git log`, or an attachment you read.
- [ ] The reported thing exists, and the requester's premise holds. Where it does not → no issue; the negative finding and its evidence go to the user in the chat.
- [ ] Duplicate scan done. One found → raised with the user in the chat. None found → nothing written anywhere. A precedent, as opposed to a duplicate, is cited in Background/context.
- [ ] Issue type chosen from the Step 2 table.
- [ ] Open questions put to the requester where one is reachable, and the answered ones dropped. Where nobody is reachable, they stay in the section and are listed in the chat as unanswered.
- [ ] Vocabulary and role names taken from the code, not from the request.
- [ ] Any attachment you could not open was raised, never guessed at.

### The draft

- [ ] Sections match the contract for this work type; no invented headings.
- [ ] The issue is sized to the change: behaviour sections in single figures, acceptance criteria around ten or fewer, unless the change genuinely branches that much.
- [ ] Every trap the change leaves behind has a Solution bullet, in a Story and in a Bug with a known cause.
- [ ] Story: the first Background paragraph stands alone; Current **and** Intended behaviour both present; what stays the same stated explicitly; the worked-examples table covers the unchanged rows as well as the new ones.
- [ ] Bug: Summary is one or two skimmable sentences, history in Background/context; Expected and Actual functional with evidence verbatim under the lead; cause known → Solution, cause unknown → Technical pointers, never both; Notes lists only negatives you tested.
- [ ] Acceptance criteria individually testable, no item bundling rules with "and", traced to Intended behaviour and the worked examples (or to Expected) — never to Solution.
- [ ] Reachable negative and edge cases covered (empty, none eligible, no permission). Cases that cannot occur in operation were reported in the chat, and the expert's call on where they land was followed.
- [ ] Causes sharing an outcome stated as one rule, not a branch each.
- [ ] Users see another language than English → labels, actions, messages and example input written as *UI language* says; every English name is the product's English text or a code identifier, never your own translation; texts and identifiers copied from the product.
- [ ] Reported figures not promoted to acceptance criteria; measured numbers carry method and environment; unverified causes framed as hypotheses.
- [ ] Optional sections appended only where they apply and dropped rather than left empty; every Out of scope bullet passes the cold-reader test; Reference omitted unless the code is unfindable from identifiers the body already gives.
- [ ] Present/future tense, one idea per sentence, explanations in the fixed order, `User story` holding one role, one capability, one outcome. Sentences repackaged, not trimmed.

### Before you create

- [ ] Full draft written to a markdown file, then attached or handed to the user to attach.
- [ ] Body carries only the body subset for this template, cut down from the draft. Nothing in the body is absent from the attachment. Users see another language than English → every label, action, message and example input has the users' text at its first mention in the body.
- [ ] Description written as Markdown, not wiki markup.
- [ ] Story that adds or changes UI text → i18n table present. Drafted texts marked *(to review)* in either type.
- [ ] Labels/Components per the project; Priority set; Parent only an Epic the user named, otherwise empty.
- [ ] Referenced keys are Stories/Bugs, not sub-tasks.
- [ ] No `Implementation` / `Code review` / `Test` sub-tasks created.

### Independent review

**When both files are written and the checklists pass, read `independent-review.md` and follow it before you create or rewrite the issue.** It decides between one reviewer and three, and says what to hand them. Every finding is fixed or rejected with a reason.
