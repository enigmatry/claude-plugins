# Review checklist for e2e changes

Read the project notes first: an accepted deviation recorded there is not a finding.

**Can the test be trusted?**

- Each expected result has a source: ticket, test case, or "code, unconfirmed". None was copied from what the app shows.
- It asserts the real outcome and would fail if the behaviour broke. A save is checked in the saved data, not in a toast.
- Every "is not there" check first proves that the content had loaded.
- No `.first()` or `.nth()` that hides a duplicate.
- The red check failed at the assertion that proves the outcome, not at an earlier step. A "did not happen" test was proven with a counterexample.
- A changed expected value names the requirement that changed, or the one that shows the old value was wrong.
- It asserts what the user sees, not CSS classes or component state.
- Lint and type check pass. Every locator action and assertion is awaited; no `expect(await …)` on a locator state.
- No `waitForTimeout`, `networkidle`, `page.$`, `{ force: true }` or added retries. No `test.only` or `page.pause()` left in.
- The body is straight-line; no branch chooses an outcome.
- A known app bug is asserted as correct behaviour with its ticket, not hidden with `test.fail` / `test.fixme`. `test.skip` has a valid reason and doesn't depend on whether an element is visible.

**Is it safe on a shared environment?**

- It targets only the environments the project names for e2e.
- It calls no real external service, unless that integration is under test on a test environment; the app's own API isn't mocked, except in a suite that is read-only on fixtures by design (`SKILL.md` → *A read-only suite on fixtures*).
- It mutates no record it didn't create. Created data has a unique, run-marked key and a decided cleanup.
- No credential, token or personal data in the code, the notes or a report step title; no saved session file committed.

**Is it maintainable?**

- No raw locator in a spec or test helper; page objects import nothing from `tests/`.
- No translated text as a locator, no UI-library internals, no generated ids. The stable ids of a hosted sign-in page are fine inside the login page object.
- Where the suite has a fixtures module, `test` and `expect` come from it and new page objects are registered there.
- It reuses existing fixtures and helpers, and the project's inventory is updated.
