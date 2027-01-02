# A brand-new Angular app

Load this only when creating a project, or working in one that was started
on this stack. An existing app stays on the stack it has (`frontend-styling`
→ *The project's stack decides*); nothing here is a reason to change it.

## Starting stack

- The current Angular major, zoneless, standalone throughout.
- Tailwind CSS with the theme as the token source (`tailwind`).
- The app's own components on native HTML; **Angular Aria**
  (`@angular/aria`) for the widgets native HTML cannot express.
- Signal Forms for hand-written forms (`forms.md` → *Signal Forms*).
- `httpResource()` for reads; `HttpClient` in a handler for writes.
- Vitest for unit and component specs (`angular-testing`), Playwright for
  end-to-end (`generating-e2e-tests`).
- File and class names as the generator's defaults give them (`angular.json`).
- Lint from the first commit, so that what a rule can check is not left to
  review or to these skills: the Angular rules for OnPush, signal inputs and
  queries, `inject()`, standalone and control flow; a rule against
  experimental APIs; a linter for the utility classes; import boundaries
  between features; no skipped or focused tests.

## Zoneless

- **What a template reads is a signal** — or goes through the `async` pipe.
  A plain field that changes after an await, a timer or an event from
  outside Angular does not update the screen.
- `markForCheck()` remains a supported way to request an update where a
  signal is not possible.
- No `zone.js` import, no `NgZone.run()`, no `fakeAsync` in specs.

## Angular Aria or native

- **Native HTML** for a button, a link, a checkbox, a simple select, a
  disclosure, a dialog and a read-only table.
- **Angular Aria** for a composite widget with its own keyboard model:
  tabs, menu and menubar, listbox, combobox and autocomplete, tree,
  accordion, toolbar, grid. It supplies behaviour and ARIA, not looks: the
  styling is the app's.
- Never hand-roll the keyboard model of a widget it provides. Its patterns
  go on native controls (a toolbar of `<button>`s); do not use one to replace
  what a native element already does. `a11y` holds the requirements either
  way.
