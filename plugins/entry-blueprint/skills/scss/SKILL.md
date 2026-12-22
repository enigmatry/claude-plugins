---
name: scss
description: SCSS at Enigmatry — a legacy stylesheet language being retired in favour of native CSS and utility classes. Covers its status (no new .scss), when and how an existing stylesheet is converted, and the rules that still bind a file that stays SCSS — scss-foundation reuse, the global styles tree, the Sass module system, the shared Stylelint contract. Use this when editing or reviewing an existing .scss file, or converting one. New styling is frontend-styling and tailwind, not this.
---

# SCSS (legacy)

> Read `frontend-foundations` first, then `frontend-styling` — it owns markup,
> class naming, selectors, tokens, values and responsive principles for every
> stylesheet, SCSS included. This file carries only what is true because the
> file is SCSS. `frontend-styling` does not describe SCSS; this file points to
> it, never the reverse.

Distilled from Enigmatry's internal **Sass Coding Standard**. For the files
that remain SCSS that standard is still the source of truth; when it and this
file disagree on how SCSS is written, the standard wins.

## Status

SCSS is being retired in favour of native CSS and utility classes
(`frontend-styling`, `tailwind`). A repo may keep most of its styles in SCSS
for a long time, so these are maintenance rules.

- **No new `.scss` file**, partial, mixin, function or Sass variable, and no
  new use of `@enigmatry/scss-foundation`. Do not extend the foundation
  library for an application's need — do not invest in the layer that is
  leaving.
- **A small change to an existing `.scss` file stays SCSS** and follows this
  file. Do not convert a file as a drive-by in an unrelated change.
- **Convert when the change already rewrites most of the component's styles**,
  or moves the component off a legacy component library: replace the file with
  `.css` and/or utilities in that change.
- **A component has one stylesheet language.** Never a `.scss` and a `.css`
  side by side for the same component, and never a half-converted file.
- **Delete what a conversion orphans** in the same change — a partial, mixin or
  variable with no remaining user.

## Converting a file

1. Resolve every Sass variable to its token (a custom property); add the token
   when it is missing, with the value of the Sass variable it replaces.
2. Replace each breakpoint mixin with the matching utility variant or
   `@media (width >= …)`. The foundation's mixins are already `min-width`, so
   the order of rules does not change.
3. Expand each remaining mixin, `@extend` and generated loop into what it
   produces — or into utilities — per `frontend-styling` → *Native CSS, not a
   preprocessor*.
4. Point the component at the new file (or at none) and delete the `.scss`.
5. Compare the screen before and after at each breakpoint with
   `browser-verification`: the conversion is correct when nothing moved.

## Reuse in a file that stays SCSS

**Before writing a declaration by hand, check whether the installed
`@enigmatry/scss-foundation` already exports it**
(`node_modules/@enigmatry/scss-foundation/src`).
`references/scss-foundation-catalog.md` is a non-normative orientation
snapshot — the installed package is the authority. Use what the file already
uses; do not add a near-duplicate locally.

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
  `ms`, `s`. `fr`, `vh`/`dvh` and `ch` are not on it — in an SCSS file, do not
  disable the rule at the call site.
- `max-width` queries are disallowed by the config; breakpoints go through the
  foundation's `responsiveness` module (`apply-on()`, `show-on-mobile()`,
  `show-on-tablet()`), never a literal.

## Vendor overrides in the global tree

`frontend-styling` → *Third-party styles* sets the rule. In an SCSS tree the
overrides stylesheet is `styles/partials/vendors/overrides/`, one folder per
library. **Never `::ng-deep`**, `/deep/` or `>>>` — the shared Stylelint config
tolerates it for old code; that is not permission.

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
- Browser-specific rules that genuinely must be authored go in
  `partials/polyfills/`.

## SCSS unit tests

A changed **public** mixin or function in a library with a sass-true suite
needs its test updated — see `references/scss-unit-tests.md`. Application
component styles are not unit tested.

## Before you finish

Stylelint clean; nothing new added to the SCSS layer; no `::ng-deep`; no vendor
class targeted outside `vendors/overrides/`; and the `frontend-styling` and
`a11y` checks still pass.

## Project delta

- Stylelint setup: `@enigmatry/stylelint-config` in devDependencies, a
  `.stylelintrc.json` that only extends it, and the script that runs it.
  Vendor libraries are excluded via `ignoreFiles`, not by disabling rules.
- Where this project's Sass tokens and its breakpoint file live.
- Whether the repo has a sass-true suite.
- Whether Stylelint is a CI gate.
