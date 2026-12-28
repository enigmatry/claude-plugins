# Independent review

Run this after the checklists in `SKILL.md` pass, and before you call the Jira tool that creates the issue or rewrites its description. You wrote the draft, so you are the worst reader to spot what it assumes. A reviewer in a fresh context sees only what you hand it. That is how the issue's reader will see it too.

## One reviewer or three

Use **three reviewers**, one per check, when the issue does any of these. Otherwise use **one reviewer** that does all three checks.

1. Has more than 10 acceptance criteria.
2. Changes who can access or do something.
3. Changes how a value is calculated or recorded, when people or other systems make decisions based on that value and a wrong value would not be obvious.
4. Deletes, migrates or bulk-changes stored data.
5. Changes what another system sends or receives.
6. Contains an *Investigation findings (measured)* section.

When in doubt, use three. A short issue can match: judge what it changes, not how small it looks. Tell the user in the chat which you chose and the trigger that decided it, for example "Three reviewers: changes permissions".

## The checks

Each reviewer is a fresh subagent, never a fork of yourself: a fork inherits your reasoning and confirms it. When you use three, dispatch them in parallel. Reviewers read; none of them edits a file.

| Check | What it covers | What the reviewer reads |
|---|---|---|
| **Contract** | The contract is applied consistently. The sections match this issue type. Every required section is present. Each optional section is there only when its condition holds. No heading is invented. The body is exactly the body subset for the template, and every statement in the body also appears in the draft. Users' text in brackets that the body has at a first mention and the draft has elsewhere is not a difference (see *UI language*). Markdown, not wiki markup. The Formatting, Writing style and Content rules hold. | The contract files, the draft file, the body file |
| **Claims** | No unchecked assumption or claim. Every factual statement traces to a source: the code, a Jira issue or comment, `git log`, an attachment, or the requester's own words. A statement without a source is a finding. Four things are exempt: Open questions, a cause labelled as a hypothesis in Technical pointers, a figure labelled as reported, and the wording of a UI text marked *(to review)*. | The draft file, the body file, the sources |
| **Errors** | No plain errors. Issue keys, identifiers, UI labels, actions and messages match the source character for character, in both languages where the issue gives two. An English name that is neither the product's English text nor a code identifier is a finding. A UI text marked *(to review)* has no source to match. Arithmetic and dates work out. Worked-example rows do not contradict each other. No acceptance criterion contradicts Intended behaviour, Expected or a worked-example row. Every fact the body states matches the draft; what the body leaves out is the body subset at work, not an error. Neither is users' text in brackets that the body has at a first mention and the draft has elsewhere. The Markdown renders. | The draft file, the body file, the sources |

**Each reviewer prompt has four parts, in this order:**

1. Its check, copied from its row in the table above. A single reviewer gets all three rows, and works through them one at a time.
2. The issue type, and the paths of the draft file and the body file.
3. What to check against. For the contract check: the paths of the contract files, which are `SKILL.md`, `story.md` or `bug.md` for the issue type, and `ui-language.md` where users see another language than English. For the claims and errors checks: every source you used — Jira keys, file paths, commits, attachments — and the requester's statements quoted verbatim from the chat, because the reviewer cannot see the chat.
4. The return format: a list of findings, each with its location (section and quoted text), what is wrong, and the evidence (a source location, or "no source found"). Or the single line `No findings`.

Hand over sources, not conclusions. Never tell a reviewer what you believe is true or which parts you are unsure of. A reviewer handed your hypothesis returns it confirmed.

## After the review

**Triage every finding against the source yourself.** A finding is a pointer, not a verdict; reviewers can be wrong. Either fix the draft and cut the body again from it, or reject the finding with a one-line reason. An unsourced claim has three outcomes. You find the source, and the claim stays. You cannot find one, and the claim goes. Or the answer is the requester's call, and it moves to Open questions with its options.

**Escalate to separate reviewers when the single one finds an error of fact.** When a single reviewer finds an unsourced claim, a mismatch with a source or a contradiction, and you agree with the finding, fix it and then run the separate claims and errors reviewers on the new files. When the fix changed a section, run the contract reviewer too. This is the second round.

**Re-run a reviewer after a substantive fix.** When a fix changed a fact, a section or an acceptance criterion, run the reviewer for that check again on the new files. A single reviewer that found only contract errors runs again with all three checks. Stop when every reviewer returns `No findings` or only findings you rejected. If a second round still turns up new findings, stop and show them to the user before creating anything.

**Report the review in the chat, never in the issue.** In a line or two, tell the user what the reviewers found and what you changed. List each rejected finding with its reason. Like the duplicate scan, the review is process: it never becomes a section, a note or a comment.

**When no subagent tool is available,** run the three checks yourself, one at a time, re-reading the files cold for each. Say in the chat that the review was not independent.
