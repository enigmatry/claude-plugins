---
name: angular-material
description: Angular Material at Enigmatry, for projects built on it — which packages count (Material, its date adapters, Formly Material, and the Entry components built on it), that such a project keeps using it for new features and modules, how it is used and styled, and how a component is moved to native elements when the user has asked for that migration and scoped it. Use this whenever a file you write, edit or review imports from @angular/material, uses a mat-* element or a mat* directive (matInput, matTooltip, matButton), an entry-* component, or a Formly form in a project whose Formly adapter is @ngx-formly/material, when building new UI in a project that depends on it, or when replacing any of those.
---

# Angular Material

> Read `frontend-foundations` first. This is the **only** skill that describes
> this library. `typescript`, `angular`, `frontend-styling`, `tailwind` and
> `a11y` do not name it and do not depend on it; this file points to them,
> never the reverse.

**What counts as the library:**

| Package | Where it shows up |
|---|---|
| `@angular/material` | `Mat*` imports, `mat-*` elements, `mat*` directives (`matInput`, `matTooltip`, `matButton`), `MatSnackBar`, `MatDialog` |
| `@angular/material-*-adapter` | the date picker's adapter |
| `@ngx-formly/material` | the field types behind a `<formly-form>` — only when this adapter is the one installed; Formly has others |
| `@enigmatry/entry-components`, `@enigmatry/entry-form` | `entry-*` components and the generated grids and forms — both peer-depend on `@angular/material` |

`@angular/cdk` ships behaviour without a look (drag-drop, overlay, focus
management); it is available with or without the library.

## A project on Angular Material stays on it

- **New features, screens and modules are built with the library** — its form
  fields, buttons, dialogs and tables, and the Entry components on top — like
  the rest of the app. Do not hand-build a native equivalent of a control the
  library provides, and do not introduce another component library or a
  utility framework beside it.
- **Moving off the library is a migration**, done only when the user explicitly
  asks for it and defines the scope — which screens or components
  (`frontend-styling` → *The project's stack decides*). Never migrate a
  component as a side effect of another change, and never suggest it instead of
  the work asked for.
- A project that does not depend on the library does not get it added.

## Using it

- List the Material modules a standalone component needs explicitly in its
  `imports`.
- Query a library component by type (`viewChild.required(MatTable)`), per
  `angular` → *Signals*.
- `MAT_DIALOG_DATA` and the other library tokens are injected with `inject()`.
- **Open dialogs and show notifications through the project's own dialog and
  notification services** where it has them, rather than injecting `MatDialog`
  or `MatSnackBar` in each component.
- A control the library provides must still end up with a correct accessible
  name, visible label and keyboard behaviour — `a11y`.
- Generated grids and forms change when the generator's templates change, not
  by editing the output (`frontend-foundations` → *Generated code*).

## Styling it

- **Theming API first** — the `mat.*` mixins and design tokens — before any
  selector.
- **Global overrides live only in the library's overrides stylesheet**
  (`frontend-styling` → *Third-party styles*), repeating the vendor's selectors
  in the vendor's order. No component stylesheet targets a `mat-` or `mdc-`
  class, and never through `::ng-deep`.
- Its host element may take the project's layout classes; its internals are
  restyled only through the two routes above.

## Migrating a component — inside a scoped migration only

- **The unit is one component**: template, class and stylesheet together, in
  one change. Never a single control inside a form — a form that mixes native
  and library fields looks and behaves broken.
- Replace each control using the table below, then remove every `Mat*` module
  from the component's `imports`.
- **Keep behaviour and accessibility equal.** A native element brings its
  semantics for free; a composite widget (tabs, menu, autocomplete) must meet
  `a11y` → *Composite widgets*. When one control cannot reach parity in the
  change, the whole component stays on the library and you say so — never a
  component left half migrated.
- Generated grids and forms are not migrated by hand; a screen that hosts one
  keeps the library until the generator changes.
- When the last user of a control in the app is gone, remove that control's
  rules from the library's overrides stylesheet and its module import in that
  change. Delete the file only once it is empty, together with the line that
  registers it (`scss` → *Styles folder hierarchy*). Nothing still used
  outside the scope goes.
- Utility classes do not restyle what remains: the library's styles sit outside
  every cascade layer, so for a property both set with normal declarations
  the library's wins over the utility (`tailwind` → *Beside other stylesheets*).
- Compare before and after with `browser-verification`, at every breakpoint and
  with the keyboard.
- The packages leave last: `@angular/material` cannot be uninstalled while
  `@enigmatry/entry-components`, `@enigmatry/entry-form` or
  `@ngx-formly/material` are installed — all three require it as a peer.

| Library control | Native target |
|---|---|
| `mat-form-field`, `mat-label`, `matInput`, `mat-error` | `<label for>` + `<input>` / `<textarea>`; the error is text linked with `aria-describedby`, with `aria-invalid` on the field |
| `mat-button`, `mat-raised-button`, `mat-icon-button` | the same element without the directive: a `<button>` keeps its `type` (`submit`, `reset` or `button`), an `<a>` stays an `<a href>` — the library made a `[disabled]` anchor inert, a native anchor has no disabled state, so render a disabled link as `<a role="link" aria-disabled="true">` with its name, no `href` and no activation handler; an icon-only button needs an accessible name |
| `mat-select`, `mat-option` | `<select>` + `<option>` |
| `mat-checkbox`, `mat-radio-group`, `mat-radio-button` | `<input type="checkbox">` / `<input type="radio">` in a `<fieldset>` with a `<legend>` |
| `mat-button-toggle` | radio inputs, or `<button aria-pressed>` |
| `mat-slide-toggle` | `<input type="checkbox" role="switch">` |
| `mat-datepicker` | `<input type="date">` — its value is an ISO date string, not the adapter's `Date` or date-library object, so convert at the control to keep the form model's type and its validators |
| `mat-autocomplete` | `<input list>` + `<datalist>` when plain suggestions are enough |
| `mat-progress-bar`, `mat-progress-spinner`, `mat-spinner` | `<progress>`; an indeterminate spinner is a CSS animation inside `role="status"` |
| `mat-expansion-panel`, `mat-accordion` | `<details>` + `<summary>` |
| `mat-menu` | a `<button aria-expanded>` and the list it shows; the `popover` attribute once it is Baseline Widely available |
| `matTooltip` | visible text, or a hint linked with `aria-describedby` |
| `mat-tab-group`, `mat-tab` | the tabs pattern: `role="tablist"` with roving `tabindex` |
| `mat-table`, `mat-paginator` | `<table>` with `<th>`; a `<nav>` with previous / next buttons and a page status |
| `mat-icon` | an inline `<svg>` using `currentColor`, `aria-hidden` when decorative |
| `mat-toolbar`, `mat-sidenav`, `mat-drawer`, `mat-nav-list` | `<header>`, `<aside>`, `<nav>` + lists |
| `mat-chip-grid` | a list of items, each with its own remove `<button>` |
| a `MatDialog` dialog | `<dialog>` opened with `showModal()` |
| a `MatSnackBar` message | a live region (`role="status"`, or `role="alert"` for an error) |

## In review

- 🟡 A hand-built native control, another component library or a utility
  framework introduced into a project on this library, outside a migration the user
  scoped.
- 🟡 The library added to a project that did not depend on it.
- 🟡 A component stylesheet targeting a `mat-` / `mdc-` class.
- 🟡 Inside a migration: a half-migrated component, or changes beyond the
  scope.
- Not a finding: new screens built with the library in a project on it, and
  generated output.

## Project delta

- Whether the repo depends on the library, and through which packages.
- The dialog and notification services that wrap it, if any.
- Where the library's theme and overrides stylesheets live.
- Which folders hold generated grids and forms.
- Any migration scope the team has agreed.
