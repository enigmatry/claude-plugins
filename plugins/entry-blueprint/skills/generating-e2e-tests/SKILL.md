---
name: generating-e2e-tests
description: Write, modify, review or diagnose a failing Playwright end-to-end test. Load it first, before exploring the test project or planning. Use only for a Playwright spec — one that imports test/expect from @playwright/test or from a fixtures module extending it, AND lives under the testDir of a playwright.config.* rather than beside a source file (the one definition, in this skill's "What counts as a Playwright spec") — or when the user explicitly asks for a Playwright/e2e test. Covers where expected results come from, coverage scope, spec structure, page objects, isolation and API teardown on shared environments, failure triage, what to do when the app is wrong, and the review checklist. Reads repo-specific facts from the host project's notes. Independent of the application's framework and component library: it builds only on frontend-foundations and typescript. Not for unit tests, component tests, API-only test suites, or interactive browser automation.
---

# Generating a Playwright e2e test

Four rules drive everything:

1. **Specs read like user stories.** Every element interaction goes through a page-object method; a spec file never contains a raw locator call. Assert what the user can see or do, not implementation details such as CSS classes, function names or component state.
2. **Every test cleans up the data it creates** — including when it fails mid-flow. On a shared environment, a test that creates or mutates a record tears it down via API, in the fixture that created it or in `afterEach`. See `references/data-teardown.md`.
3. **Every test must be able to fail.** Assert the real outcome, never a tautology, and prove it once before trusting it green: temporarily leave out the action under test (the Save click) or make its request fail with `page.route`, and see the test go red **at the assertion that proves the outcome**. If it stops at an earlier step or wait, that assertion is still unproven: leave those steps out too and run again. A wrong expected value proves only that the assertion runs. A test that asserts something did **not** happen (invalid input creates no record) can't be proven that way, since leaving out the action keeps it green: prove it with the counterexample instead, valid input through the same steps and the same assertion, which must go red, and clean up what that run created. Afterwards reread the whole spec to confirm it is restored; `git diff` doesn't show an untracked file.
4. **The test project's own documentation wins.** Where the e2e project's `CLAUDE.md` / `AGENTS.md` / `README.md` or its project notes conflict with this skill, follow the project. This skill supplies defaults for what they leave unspecified.

## Project notes

Everything repo-specific lives in the host repo's **project notes** at `<repo-root>/.claude/project-notes/generating-e2e-tests.md`, never in a copy of this skill: the test-id attribute, existing fixtures and helpers, roles and accounts, identity-provider pages, reserved test data, accepted deviations. Read the notes before writing or reviewing a spec.

If the repo has none: while **writing** tests, create the file from `${CLAUDE_PLUGIN_ROOT}/skills/generating-e2e-tests/references/project-notes.template.md`, fill in only what you can verify in the repo, leave the rest as open questions, and tell the user. While **reviewing**, use the template as an inspection checklist and don't create files. Never write a credential into the notes.

## How this skill layers

> Read the `frontend-foundations` skill first — it is the base layer here as
> everywhere — and follow the `typescript` skill for every `.ts` file in the
> suite. Nothing else is needed: an e2e suite drives the application from the
> outside, so this skill names no application framework, component library or
> unit-testing skill, and none of their rules apply to a Playwright spec. Those
> skills point here; this one never points back.

### What counts as a Playwright spec

This is the only definition; other skills point here rather than restating
it. A spec is a
Playwright spec when **both** hold:

1. It imports `test`/`expect` from `@playwright/test`, or from a fixtures module
   that extends Playwright's `test`.
2. It lives under the `testDir` of a `playwright.config.*` (typically `tests/`),
   not beside a source file.

Every other spec is a unit or component spec and belongs to the project's
unit-testing skill — including a colocated spec that imports only a type such as `Page` from
`@playwright/test`, and every colocated spec in a package that also happens to
contain a `playwright.config.*`. Config presence proves an e2e suite exists, not
that a given spec belongs to it.

### Deliberate exceptions

Where an e2e suite departs from `frontend-foundations` and `typescript`. This
is the complete list. Everything not named here — comments, braces, the
allowed casts, the project's class method style, one declaration per file —
applies unchanged, and the reference code in `references/` follows it.

- **Run-unique randomized keys (UUID/timestamp) are required** — fixed values
  collide across parallel workers and concurrent runs. Randomness stays in
  identity keys; assertions remain deterministic. (Unit-test rules forbid
  randomness; they don't apply here, but a reviewer reaching for them should
  know why.)
- **Suite layout (`tests/<verb>-<entity>.spec.ts`) replaces colocation** —
  e2e specs test flows, not source files.
- **Raw duration literals handed to Playwright** — `test.setTimeout(60_000)` on
  a describe, a `{ timeout }` on a `waitFor*`, the named default in the capture
  util. No injected time provider exists in a Playwright suite; these are
  budgets the runner enforces, not logic under test. Name any duration that
  isn't a one-off per-describe budget.
- **Playwright's `test`, not `it`**, with sentence-case `test.step` titles.
  Steps are the structure — they execute and appear in the report — so
  `// Arrange / Act / Assert` comments are never written, the same as everywhere
  else in this plugin.

## Where the expected result comes from

Use the best source there is, in this order:

1. The acceptance criteria, test case or ticket the user gave.
2. A ticket you can find: the Jira key in the commit messages or branch of the code under test. Read it if a Jira tool is available, otherwise give the user the key.
3. The code: validators, permission checks, state transitions, unit tests, UI texts.

**Working from code alone is fine, but such a test proves that behaviour didn't change, not that it is correct.** So:

- Read what the code is meant to do, then check it in the running app. **Never take an expected result only from what the app shows**, or a bug becomes the expected result.
- Stop and ask when code and app disagree, or when the behaviour looks wrong to a user (a total that doesn't add up, a missing permission check, a save without validation). Don't write a test that confirms it.
- End with a short list, *Expected results taken from code — please confirm*, one line per rule with its source file. Record the source (ticket or "code, unconfirmed") in the project's test inventory, so that a later failure can be judged.

## Coverage scope

E2e tests are slow to run and expensive to keep green, so this is not where coverage goes to be exhaustive.

- Cover the **happy path of each user-facing flow**.
- Add an unhappy path only when the failure is **business-critical** — a declined payment, a validation that must block a save, a permission denial.
- Everything else belongs a layer down. Field-level validation, message wording, boundary values, and error branches are unit- or component-test work.

Rule of thumb: one happy path per flow, plus at most one or two crucial negatives. If you're writing a third negative case for the same flow, move it down a layer instead. Never drop a requested case silently: list what you didn't automate and where it belongs.

## Discover only what the change needs

Always read:

- The nearest project instructions (`CLAUDE.md` / `AGENTS.md` / `README.md` in the e2e project, plus the target folder's README if it has one) and the project notes. Reuse the fixtures, helpers and page-object methods they list before building new ones.
- The target spec and its closest sibling spec — that sibling is your template for shape, imports, and naming.

Read these **only when the change depends on them**:

| Read | When |
|---|---|
| `playwright.config.*` | Timeouts, projects, `webServer`, or env loading matter to your change |
| Cleanup helpers, fixtures | The test creates, edits, or deletes data |
| Data generators, static test data | You need a unique value or a shared seed record |
| `package.json` scripts | You're about to run lint or tests |

Don't inventory the whole suite. One close sibling spec beats five archetypes.

## Write the spec

1. **Name it** by the project's convention. Absent one: kebab-case `<verb>-<entity>[-<subentity>].spec.ts`, verb first, one canonical verb per action (`add` — never new/create, `edit` — never update, `delete`, `merge` — never combine, plus specific verbs like `search`, `filter`, `upload`, `toggle`, `navigate`). Standalone flows may use a plain name (`login`, `checkout`).
2. **Import `test` and `expect` from the project's fixtures module** (e.g. `../fixtures`) — never from `@playwright/test` directly when a fixtures module exists, since the fixtures wire up authentication and page objects.
3. **`test.describe('<Title Case Name>', …)`**, one flow per describe. Multi-dialog flows usually need `test.setTimeout(60_000)` (or `90_000`) at the top of the describe — never raise the global config instead.
4. **Authentication** through the project's mechanism (auto-fixture, storage state, explicit fixture). No hand-rolled login in a spec. A saved session (storage state) is a credential: its file stays in a gitignored folder and is never committed. A second role or app gets its own fixture and browser context, never a second login on the same `page`. A negative login test uses an account that doesn't exist: repeated failures lock the automation account out. Never pass a secret to a plain `fill()` when the report is published, because Playwright shows the filled value in the step title; use the project's secret-fill helper, or ask before adding one. Use only tags that already exist in the suite — don't invent `@smoke`/`@regression`.
5. **`beforeEach`** — reset the capture variables, then navigate with the existing navigation helper. Prefer navigating by a unique key (email, code) over a name search that may paginate.
6. **Unique data** from the project's generators, or a timestamp/UUID, so parallel workers can't collide. If the value must later be found through the app's own search, check how that search tokenizes before picking the generator.
7. **Body** — one `test.step('Sentence case description', …)` per logical action; web-first assertions on `Locator`s returned by page-object getters (`await expect(itemPage.getRow(name)).toBeVisible()`). Await every locator action and assertion; never `expect(await locator.isVisible()).toBe(true)`, which doesn't retry. Use `expect.soft` when later checks are still worth reporting. A condition with no locator behind it (a record's state through the API, a downloaded file) is polled with `expect.poll` or `expect(…).toPass()`, never a sleep or a hand-written loop. Never `{ force: true }` on an action: it skips the check that a user could do it.
   - **A save is proven by the saved data**, not by a toast or a closed dialog: reload or reopen the record, then assert the values the test entered.
   - **Absence is asserted only after presence.** `toBeHidden()` and `toHaveCount(0)` pass at once on a page that hasn't loaded. First wait for something on the page that proves the current results are rendered: another row, the empty-state message, a loading indicator that was seen and then went (one that never appeared proves nothing). A response alone isn't proof: `waitForResponse` resolves when the headers arrive, before the page has drawn anything.
8. **Keep the body straight-line** — no `if`/`else`, ternary, `switch` or loop choosing an outcome; a test that branches is two tests. Tests that differ only in literal values become one parameterized test over a case table.
9. **Teardown** for anything the test created or mutated — follow `references/data-teardown.md`.

### Split before the file gets long

One flow per spec file. Split when any of these is true:

- The file passes **~200 lines**.
- It covers more than one user-facing flow — prefer `add-item.spec.ts` / `edit-item.spec.ts` / `delete-item.spec.ts` over one `item.spec.ts`.
- A single describe holds more than ~5 tests.
- It needs more than one teardown shape.
- Helper functions are accumulating in the spec — those belong in a page object or `utils/`.

A 500-line spec isn't a spec, it's a suite. Split it when you touch it.

## When an existing test fails

Read the error and the trace first (`npx playwright show-trace <trace.zip>`). No trace? Rerun that one test with `--trace on`, or step through it locally with `--debug`. Then decide which cause it is and say what the evidence is. A trace can hold tokens and personal data: never attach it to a public place.

| Cause | Evidence | Do |
|---|---|---|
| App bug | Reproduced by hand; breaks a requirement or behaviour that worked before | Leave the test red, report it |
| Requirement changed | A ticket, or the user confirms it | Update the expected value and name the ticket or the confirmation |
| Test data | The record is missing, changed or left over | Fix the setup, not the assertion |
| Environment | Login, network or deployment; unrelated tests fail too | Report it, change nothing |
| Weak test | The app is right; the selector, wait or assertion is wrong | Fix the test, then `--repeat-each 3` |
| Wrong expectation | The requirement didn't change and the app meets it; the test expected something else from the start | Correct the expected value and name the requirement that shows it |

**Change an expected value only on evidence from the requirement**: it changed, or it shows the test was wrong from the start. A changed implementation is not that evidence: if the source was "code, unconfirmed", ask. Can't tell which cause it is? Say so and give the next check, don't pick one.

## When the app is wrong

- **A known app bug fails visibly.** Keep the test asserting the correct behaviour and reference the ticket in the test and in the project's known-bugs list. Don't hide it with `test.fail` or `test.fixme`.
- **Before calling a failure an app bug, reproduce it by hand** in the running app on the test environment. Until then it is a failing test, not a finding.
- **Never change application behaviour to make an e2e test pass.** Report it for a ticket. Adding a test id is the only exception, and only where the project allows it (`references/page-objects-and-selectors.md`).
- **`test.skip` is only for missing environment data, permissions or a disabled feature**, always with a reason. Decide it from configuration or an API, never from whether an element is visible: then a broken feature skips its own test.

## Isolation on a shared environment

Every test must be independently runnable, in any order, concurrently with other runs. Target only the environments the project names for e2e, never production. A suite configured with `workers: 1` still follows these rules: other runs and people share the environment.

- **Default: each test creates its own records** with unique generated keys and deletes them in teardown. No test depends on data another test made. Keys carry a run marker (`e2e-<runId>-…`) so teardown can prove ownership before deleting and a sweep can find what escaped — see `references/data-teardown.md`.
- **Reuse shared seed records for navigation only** — never delete them, never leave them mutated.
- **Teardown for an edit depends on who owns the record.** Edited one the test created? Delete it — no revert, no `ignoreMissing` juggling. Edited a pre-existing one? Read the original value before saving and revert in teardown, knowing a concurrent run can observe or overwrite the intermediate value and that a revert can restore stale data. Prefer creating your own record.
- **Browser selection is a compatibility choice, not isolation.** `--project=chromium`, or a `browserName` skip, does nothing about concurrent Chromium workers, shards, retries, other CI jobs, or another developer on the same environment. Never use it to protect shared state.
- **Don't reach for `test.describe.configure({ mode: 'serial' })` to protect shared state** — it orders tests within one worker and nothing else.
- **If mutating a record the test didn't create is genuinely unavoidable**, that needs a real cross-process lock, not a Playwright construct: an ownership token, a version/ETag check on the read-modify-write, guaranteed release in `finally`, and a lease timeout so a crashed run can't wedge the environment. A lock only binds writers that take it — a suite, a job, or a developer that doesn't can still read or overwrite the intermediate state, so it lowers the odds rather than removing them. Prefer a per-run tenant or an isolated environment. **Ask before introducing any of the three.**
- **External services the team doesn't control** (payment, address lookup, maps) are mocked with `page.route`, unless the integration itself is under test and the service has a test environment. Where the flow opens a popup or a new tab, route on the context (`context.route`), because a page route misses the popup's first request; where the app registers a service worker, block it for the suite (`serviceWorkers: 'block'`), because requests it handles bypass routing. A route on the service's URL doesn't catch a request the app redirects there: when the app's own response sends the browser to the provider (a hosted payment page), use the provider's sandbox or a stub on the environment. Routing only reaches requests the browser makes: a call from the backend needs a sandbox or stub on the environment, so ask how the project handles it. Never mock the application's own API in an e2e test to make it pass. Never trigger a real payment, message or order.
- Optional features skip inside the test, from configuration: `test.skip(!config.features.export, 'Feature is not enabled in this environment');`.

### A read-only suite on fixtures

Some suites create and change nothing: they read fixed seed data, or run the UI
against mocked API responses (fixture files) by design. Record that in the
project notes; for such a suite these rules **do not apply**:

- teardown, the capture util and cleanup helpers (rule 2 and
  `references/data-teardown.md`) — there is nothing to clean up;
- run-marked unique keys — nothing is created that could collide;
- "never mock the application's own API" — where mocked responses are the
  suite's design, not a way to make one test pass.

Everything else holds: page objects and selectors, the proof that a test can
fail, expected results from a source, no mutation of the seed data, and
fixtures that are kept in step with the real API's contract.

## Verify (don't skip)

From the e2e project directory:

- Project lint script → 0 errors (run the auto-fix variant first if there is one).
- Type check → 0 errors: the project's script, or `npx tsc --noEmit` if the suite has a `tsconfig.json`. Never disable `@typescript-eslint/no-floating-promises`; it catches the forgotten `await`. If the suite has no lint, type check or that rule, say so instead of skipping the step silently.
- The new spec on one browser: `npx playwright test tests/<file> --project=<project>` → green, with the project from `playwright.config.*` that matches the spec (the project notes say which, where there are several, such as one with a saved session). The flag filters by project name, so pass it only when the matching project has a name; an unnamed one is run without the flag, even beside named setup projects. Without the flag every project that matches the spec runs, so check that the unnamed one is the only match before calling it a single-browser run. Check the project docs for prerequisites (app running locally? credentials in the process environment?). If credentials are injected by a runner or IDE and a raw terminal run fails on missing env vars, that's **expected, not a bug** — never "fix" it by editing config or hardcoding credentials; ask the user to run it, and report the spec as **not run**, never as passing.
- The same command with `--repeat-each 3` → green every time. One failure is a defect to find; never add retries or a longer timeout to cover it.
- No `test.only`, `test.describe.only` or `page.pause()` left in the diff.
- If a Context7 MCP server is available, check the passing spec against current Playwright guidance through it (`resolve-library-id` → `query-docs`). Ask about the specific locators, assertions and fixture features the spec uses: broad "best practices" queries return advice this skill deliberately rejects (retries, `networkidle`).
- Update any inventory tables the project maintains (covered scenarios, page objects, helpers, test data), in the project notes included.
- For a batch of specs, have an agent that didn't write them review the diff against `references/review-checklist.md`. Reproduce what is testable, then fix or consciously reject each finding, and say which.

## References

Load these when the task reaches them, not upfront:

- `references/data-teardown.md` — fixture-owned records, failure-safe capture of created records, `afterEach` shapes, cleanup-helper contract.
- `references/page-objects-and-selectors.md` — page-object conventions, registration, selector policy.
- `references/troubleshooting.md` — common mistakes, and the reality behind each.
- `references/review-checklist.md` — what to check when reviewing an e2e change.
- `references/project-notes.template.md` — the template for the host repo's project notes.

## File layout (typical Playwright project — verify against the actual one)

- Specs: `tests/<verb>-<entity>[-<subentity>].spec.ts`
- Page objects: `pages/<name>-page.ts` (class `<Name>Page`), registered in `fixtures/index.ts`
- Cleanup helpers and generators: `utils/<entity>-cleanup.ts`, `utils/generators.ts`, a header-replay helper, the capture util (`utils/arm-capture.ts` and its siblings — see `references/data-teardown.md`)
- Static data: `test-data/<entities>.json`
- Test-id additions: the application's frontend source
