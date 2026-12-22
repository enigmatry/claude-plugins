---
name: angular-material
description: Angular Material at Enigmatry — a legacy component library being retired in favour of native HTML elements. Covers which packages count (Material, its date adapters, Formly Material, and the Entry components built on it), what may still be added, how a component is migrated, the native replacement for each control, and how the library is styled while it remains. Use this whenever a file you write, edit or review imports from @angular/material, uses a mat-* element or attribute, an entry-* component or a Formly form, or when replacing any of those.
---

# Angular Material (legacy)

> Read `frontend-foundations` first. This is the **only** skill that describes
> this library. `typescript`, `angular`, `frontend-styling`, `tailwind` and
> `a11y` do not name it and do not depend on it; this file points to them,
> never the reverse.

## Status

Enigmatry front ends are moving off Angular Material to native HTML elements
styled per `frontend-styling` and `tailwind`. The move is gradual — a repo may
have the library in most of its templates — and this skill governs the time in
between.

**What counts as the library:**

| Package | Where it shows up |
|---|---|
| `@angular/material` | `Mat*` imports, `mat-*` elements and attributes, `MatSnackBar`, `MatDialog` |
| `@angular/material-*-adapter` | the date picker's adapter |
| `@ngx-formly/material` | the field types behind a `<formly-form>` |
| `@enigmatry/entry-components`, `@enigmatry/entry-form` | `entry-*` components and the generated grids and forms — both peer-depend on `@angular/material` |

`@angular/cdk` is not part of the retirement: it ships behaviour without a
look (drag-drop, overlay, focus management), so it stays available.

## What may be added

- **A new component or screen uses none of it.** Native elements first —
  `frontend-styling` → *Markup*.
- **A component that does not use the library today never starts to.**
- **A component that already uses it may get one more of a control it already
  has** — a seventh `mat-form-field` in a form of six. A form that mixes native
  and library fields looks and behaves broken, so consistency inside one
  component wins until that component is migrated whole.
- **No new kind of library control** in such a component, no new override
  stylesheet, no new theme customisation.
- **No new direct `MatDialog` or `MatSnackBar` injection.** Go through the
  project's dialog and notification services. Where a project has none, the
  first new need introduces one whose signature names no library type, so the
  later replacement touches one file.

## What is not migrated by hand

Generated grids and forms. They change when the generator's templates change,
not by editing the output (`frontend-foundations` → *Generated code*). A
hand-written screen that hosts a generated form keeps the library until then.

## Migrating a component

- **The unit is one component**: template, class and stylesheet together, in
  one change. Never a single control inside a form.
- Replace each control using the table below, then remove every `Mat*` module
  from the component's `imports`.
- **Keep behaviour and accessibility equal.** A native element brings its
  semantics for free; a composite widget (tabs, menu, autocomplete) must meet
  `a11y` → *Composite widgets* — when that cannot be done in the change, the
  library control stays.
- Convert the component's stylesheet in the same change (`scss` → *Converting a
  file*).
- When the last user of a control in the app is gone, delete its override
  stylesheet and its module import in that change.
- Compare before and after with `browser-verification`, at every breakpoint and
  with the keyboard.

| Library control | Native target |
|---|---|
| `mat-form-field`, `mat-label`, `matInput`, `mat-error` | `<label for>` + `<input>` / `<textarea>`; the error is text linked with `aria-describedby`, with `aria-invalid` on the field |
| `mat-button`, `mat-raised-button`, `mat-icon-button` | `<button type="button">` (an icon-only button needs an accessible name) |
| `mat-select`, `mat-option` | `<select>` + `<option>` |
| `mat-checkbox`, `mat-radio-group`, `mat-radio-button` | `<input type="checkbox">` / `<input type="radio">` in a `<fieldset>` with a `<legend>` |
| `mat-button-toggle` | radio inputs, or `<button aria-pressed>` |
| `mat-slide-toggle` | `<input type="checkbox" role="switch">` |
| `mat-datepicker` | `<input type="date">` |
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

## Styling it while it remains

- **Theming API first** — the `mat.*` mixins and design tokens — before any
  selector.
- **Global overrides live only in the library's overrides stylesheet**
  (`frontend-styling` → *Third-party styles*), repeating the vendor's selectors
  in the vendor's order. No component stylesheet targets a `mat-` or `mdc-`
  class, and never through `::ng-deep`.
- **Utility classes do not restyle it.** Its styles sit outside every cascade
  layer and win over any utility (`tailwind` → *Living beside legacy
  stylesheets*); a library component's host takes placement utilities only.

## In code that still uses it

- List the Material modules a standalone component needs explicitly in its
  `imports`.
- Query a library component by type (`viewChild.required(MatTable)`), per
  `angular` → *Signals*.
- `MAT_DIALOG_DATA` and the other library tokens are injected with `inject()`.

## Removing the packages

The packages leave last. `@angular/material` cannot be uninstalled while
`@enigmatry/entry-components`, `@enigmatry/entry-form` or
`@ngx-formly/material` are installed — all three require it as a peer.

## In review

- 🟡 A new `@angular/material` import, `mat-*` element or attribute, `entry-*`
  component or Formly form in a component that had none.
- 🟡 A new kind of library control in a component, a new direct `MatSnackBar`
  or `MatDialog` injection, a new override stylesheet.
- 🟡 A component stylesheet targeting a `mat-` / `mdc-` class.
- 🟡 A half-migrated component: native and library form controls in one form.
- Not a finding: existing usage in code the change does not migrate, one more
  instance of a control the component already has, and generated output.

## Project delta

- Whether the repo still depends on the library, and through which packages.
- The dialog and notification services that wrap it, if any.
- Where the library's theme and overrides stylesheets live.
- Which folders hold generated grids and forms.
