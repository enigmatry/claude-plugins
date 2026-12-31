# Page objects and selectors

## New page object (only if no existing one fits)

- Follow the project's base-class convention. Absent one: a standalone `export class XPage` with `constructor(public readonly page: Page)` and type-only imports (`import type { Page, Locator } from '@playwright/test';`).
- **All static locators are `private readonly` fields assigned in the constructor** — never inline in a member body. The one exception is a dynamic locator that needs a runtime parameter, returned as a `Locator`:

```typescript
readonly getRow = (text: string): Locator => this.rows.filter({ hasText: text });
```

  `hasText` with a string matches a case-insensitive substring: it finds the row, it doesn't prove a value. Assert a saved value on the cell itself with `toHaveText`.

  Don't add `.first()` to make a strict-mode error go away: two rows for one unique key can be the bug (a double save), and `.first()` hides it.

- **Members follow the e2e project's lint config and its existing page objects.** Where neither decides, they are `readonly` arrow-function properties — this skill's default, since Playwright calls nothing on a page object by name and a member then stays bound when it is passed around. Declare them after the locator fields they read.
- Scope dialog-only controls so they can't match the page behind the dialog: `page.getByRole('dialog').getByTestId(…)`.
- Member naming: `clickX()`, `fillX(value)`, `selectX(value)`, `getX(): Locator` for assertions, and `armXCapture(uniqueKey): CreateCapture` for creates — a one-line delegate to the project's capture util, never hand-rolled (see `data-teardown.md`).
- Synchronize with `waitForResponse` or `locator.waitFor` — never `waitForTimeout`, and never `waitForLoadState('networkidle')`: a quiet network says nothing about whether the page is ready, and background requests make it arrive late or not at all.
- Page objects never import from `tests/`.
- **Register it wherever the project wires page objects to tests** — typically the fixtures module: add the property to the fixtures type *and* the fixture body. An unregistered page object is invisible to specs.

## Selectors

In order of preference:

1. `page.getByTestId()`. The attribute is the suite's effective `testIdAttribute`, and `data-testid` only when nothing sets it. It can be set in `playwright.config.*` (globally or per project), in a `test.use()`, in a fixtures module (`test.extend({ testIdAttribute: … })`), or with `selectors.setTestIdAttribute()`: search the suite for all four before assuming, and record a non-default attribute in the project notes. Letter case doesn't matter: HTML attribute names are case-insensitive, so `data-testId` written in a template is matched too.
2. No test id on the element? **Prefer adding one to the application code** (kebab-case value) over reaching for a CSS or XPath selector — ask before falling back to either. Where the project notes say e2e work doesn't touch the app, propose a ticket for the missing test id instead of editing it.
3. `getByRole` is fine for standard widgets (options, dialogs).
4. If the app is localized, **never** use text-based selectors (`getByText` / `getByLabel` / `getByPlaceholder`) against translated strings — they break the moment a run uses another language. The same goes for `getByRole` with a translated `name`. An exception exists only where the project notes record it with its reason, such as a locale pinned in `playwright.config.*`; it doesn't extend to other pages.
5. CSS or XPath, once agreed, stays inside a page object. Never select on a UI library's internals (its prefixed class names, its generated markup) or on generated ids. A hosted identity-provider page is the accepted exception: its stable ids may live in the login page object.

Narrow by chaining and filtering (`getByRole('listitem').filter({ hasText: uniqueKey })`), not by a more complex selector.

**Find the selector in the running app before writing it**: through a Playwright MCP server or CLI, or `npx playwright codegen <url>`. Move what codegen generates into a page object; never commit its raw output.
