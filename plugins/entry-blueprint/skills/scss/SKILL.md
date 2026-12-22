---
name: scss
description: SCSS at Enigmatry, for projects whose stylesheets are SCSS — scss-foundation reuse, the global styles tree, the Sass module system, the shared Stylelint contract, SCSS unit tests, and how a file is converted to native CSS when the user has asked for that migration and scoped it. Use this when writing, editing or reviewing any .scss file. Technology-neutral markup and styling rules are frontend-styling; a project that uses SCSS stays on SCSS, for new styles too.
---

# SCSS

> Read `frontend-foundations` first, then `frontend-styling` — it owns markup,
> class naming, selectors, tokens, values and responsive principles for every
> stylesheet, SCSS included. This file carries only what is true because the
> file is SCSS. `frontend-styling` does not describe SCSS; this file points to
> it, never the reverse.

Distilled from Enigmatry's internal **Sass Coding Standard** (sections: SMACSS,
General Conventions, File/Folder Hierarchy, Stylelint, Accessibility). For
Enigmatry developers that standard is the source of truth; when it and this
file disagree, the standard wins.

## A project on SCSS stays on SCSS

- **New styles in an SCSS project are SCSS** — a new component, feature or
  module gets a `.scss` file like its neighbours. Do not add a native `.css`
  file or a utility framework beside them; the utility classes the project's
  own SCSS already provides stay in use.
- **Converting SCSS to another technology is a migration**, done only when the
  user explicitly asks for it and defines the scope (`frontend-styling` → *The
  project's stack decides*). Never convert a file as a side effect of another
  change, and never suggest it instead of the work asked for.

## Converting a file — inside a scoped migration only

1. Resolve every Sass variable that holds a design value to its token (a
   custom property); add the token when it is missing, with the value of the
   Sass variable it replaces. A map, a loop variable or a breakpoint is not a
   token: write out what the map or loop generates, and keep breakpoints as
   the literal widths the project defines.
2. Replace each breakpoint mixin with the matching utility variant or
   `@media (width >= …)`. The foundation's mixins are already `min-width`, so
   the order of rules does not change.
3. Replace every remaining Sass feature with its native form
   (`frontend-styling` → *Native CSS* holds the rules for the result):

   | Sass | Native |
   |---|---|
   | nesting | native nesting — `&` is required to attach to the parent |
   | a mixin, `@extend` | what it produces, written out; or a shared class or selector list |
   | `@for` / `@each` class families | the classes written out, or utilities that already exist |
   | arithmetic | `calc()`, `clamp()`, `min()`, `max()` |
   | `rgba($color, .5)` on an opaque colour | `color-mix(in oklch, var(--token) 50%, transparent)` |
   | `transparentize()`, `darken()`, `lighten()`, any other colour function | a token holding the colour Sass computed — a `color-mix()` does not reproduce a subtractive alpha or an HSL lightness change |
   | `@use`, partials | `@import` at the top of the file; `@layer` to order what it brings in |
4. Point the component at the new file (or at none) and delete the `.scss`. A
   component has one stylesheet language: never a `.scss` and a `.css` side by
   side, never a half-converted file.
5. Delete what the conversion orphans — a partial, mixin or variable with no
   remaining user — but nothing still used outside the scope.
6. Compare the screen before and after at each breakpoint with
   `browser-verification`: the conversion is correct when nothing moved.

## Reuse before you write

**Before writing any mixin, function, utility class or breakpoint, enumerate
what the installed `@enigmatry/scss-foundation` actually exports**
(`node_modules/@enigmatry/scss-foundation/src`). Adding a near-duplicate
locally is the most common styling mistake in these repos.
`references/scss-foundation-catalog.md` is a non-normative orientation
snapshot of the catalogue — the installed package is the authority.

If something is *almost* right, extend it in `scss-foundation` (with a test) —
do not fork it into a component.

## Selectors under the shared Stylelint config

`frontend-styling` holds the selector and naming rules. What SCSS adds:

- `@extend` only onto a `%placeholder`, never onto a class.
- Declarations inside a rule are SMACSS-ordered (box → border → background →
  text → other); `stylelint-config-property-sort-order-smacss` autofixes this.
- The shared `@enigmatry/stylelint-config` enforces **independent caps** — on
  selector specificity, nesting depth, compound selectors, classes, type
  selectors and pseudo-classes per selector (IDs, attribute selectors and the
  universal selector at zero), plus a file-length cap. A selector must satisfy
  every one; **the config is the authority for the numbers** — do not restate
  them in prose or assert them from memory in review.
- **Every rule in the shared config is error severity.** A `stylelint-disable`
  is hiding a real failure — the two legitimate uses are a global utility
  needing an extra pseudo-class (the `.sr-only` pattern in `a11y`) and a
  sass-true assertion block.
- Allowed units are the config's list: `px`, `%`, `em`, `rem`, `vw`, `deg`,
  `ms`, `s`. `fr`, `vh`/`dvh` and `ch` are not on it — if a layout needs one,
  extend the shared config rather than disabling the rule at the call site.
- `max-width` queries are disallowed by the config; breakpoints go through the
  foundation's `responsiveness` module (`apply-on()`, `show-on-mobile()`,
  `show-on-tablet()`), never a literal.

## Vendor overrides in the global tree

`frontend-styling` → *Third-party styles* sets the rule. In an SCSS tree the
overrides stylesheet is `styles/partials/vendors/overrides/`, one folder per
library. **Never `::ng-deep`**, `/deep/` or `>>>` — the shared Stylelint config
tolerates it for legacy code; that is not permission.

## Styles folder hierarchy

Adding or reorganizing anything under the global `styles/` folder? **Read
`references/global-styles-hierarchy.md`** for the folder layout, the
only-`main.scss`-compiles rule and the `_index.scss` convention.

## SCSS module system

- **`@use` and `@forward` only.** `@import` is deprecated.
- **Always namespace.** `@use 'sass:math';`, `@use '../variables' as vars;` —
  never `@use … as *`.
- **Omit the extension and the leading underscore** in a load path:
  `@use 'modules/typography/fonts'`.
- **A mixin not meant for use outside its own file is prefixed with `-`**
  (`@mixin -toggle-state`).
- **Don't repeat yourself:** repeated mixin logic becomes a private mixin;
  styles repeated across components become a shared mixin in `modules/`.
- Browser-specific rules that genuinely must be authored go in
  `partials/polyfills/`.

## SCSS unit tests

A new **public** mixin or function in a library with a sass-true suite needs a
test — see `references/scss-unit-tests.md`. Application
component styles are not unit tested.

## Before you finish

Stylelint clean, plus what it cannot check: it came from `scss-foundation` or a
token rather than a literal; no `::ng-deep`; no vendor class targeted outside
`vendors/overrides/`; no other stylesheet technology introduced; and the `frontend-styling` and
`a11y` checks still pass.

## Project delta

- Stylelint setup: `@enigmatry/stylelint-config` in devDependencies, a
  `.stylelintrc.json` that only extends it, and the script that runs it.
  Vendor libraries are excluded via `ignoreFiles`, not by disabling rules.
- Where this project's Sass tokens and its breakpoint file live.
- Whether the repo has a sass-true suite.
- Whether Stylelint is a CI gate.
