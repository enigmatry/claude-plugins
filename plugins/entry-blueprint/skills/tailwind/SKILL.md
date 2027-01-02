---
name: tailwind
description: How Tailwind CSS utility classes are used at Enigmatry — utilities in templates, complete class names, theme tokens instead of arbitrary values, variants for state and breakpoints, no @apply unless the project's own rule allows it, the theme as the single token source, and how utilities coexist with other stylesheets during a migration. Use this when writing or reviewing utility classes in a template, the theme, or the global CSS entry, in a project that has Tailwind installed, or when the user has asked for and scoped a migration to Tailwind. A project without Tailwind does not get it otherwise. Written for Tailwind 4. Builds on frontend-styling.
---

# Tailwind CSS

> Read `frontend-styling` first — it owns markup, the technology-neutral
> styling rules and *The project's stack decides*. This file carries only what
> is true because of Tailwind.

## Before you write a utility

- **The project's `package.json` is the authority for whether, and which,
  Tailwind is installed.** If `tailwindcss` is not listed, this project does
  not use Tailwind and this skill does not apply: write the feature — a new
  one included — in the stack the project has. Do not write utility classes,
  do not hand-write CSS that imitates them, and do not install or propose
  Tailwind. Introducing it is a migration, done only when the user explicitly
  asks for it and defines the scope (`frontend-styling` → *The project's stack
  decides*).
- **Look up the installed major's documentation instead of writing from
  memory** — class names, variants and the configuration format changed between
  majors. Everything below assumes the CSS-first configuration of Tailwind 4
  (`@import "tailwindcss"`, `@theme`, `@utility`, `@custom-variant`,
  `@source`); there is no `tailwind.config.js` unless the entry stylesheet
  loads one with `@config`.

## Utilities

- **Utilities go in the template's `class` attribute**, on the element they
  style.
- **Class names are complete, static strings.** Tailwind finds classes by
  scanning source text, so `'text-' + color` or `` `col-span-${n}` `` produces
  nothing. Choose between whole names — a class binding in the template, or a
  lookup in the component that returns full class names.
- **Use the scale and the theme, not arbitrary values.** `w-[137px]` or
  `text-[#336699]` is a literal with extra syntax: use the token, and add it to
  the theme when it is missing. An arbitrary value is acceptable only for a
  value that is genuinely one of a kind (a `calc()` against a measured
  sibling) — never for a colour.
- **State and breakpoints are variants**, not extra CSS: `hover:`,
  `focus-visible:`, `disabled:`, `aria-expanded:`, `aria-invalid:`,
  `data-[state=open]:`. Prefer an `aria-*` or `data-*` variant over a toggled
  class — the look then cannot drift from the state assistive technology reads.
- **Responsive variants are mobile-first**: the bare utility is the smallest
  screen, `sm:`/`lg:`… add from that width up. Never a `max-*:` variant —
  the same rule as no `max-width` query (`frontend-styling` → *Layout and
  responsive*).
- **No `!` important modifier.** `frontend-styling` → *Native CSS* says what to
  do when an unlayered rule wins.
- **No `@apply`**, unless the project's own rule allows it somewhere (usually
  the global stylesheet only) — then that rule wins. A repeated cluster of utilities is a missing component —
  extract it; a rule that needs real CSS is
  written as CSS with `var(--token)`. A project-wide single-purpose class is
  declared with `@utility`, so variants work on it.
- **Keep a class list readable**: order it layout → box model → typography →
  colour → state variants → responsive variants, and split the element into a
  child component before the list needs wrapping twice.

## Theme

- **The `@theme` block in the global CSS entry is the single source of design
  tokens.** Every theme variable is also a custom property (`--color-accent` →
  `bg-accent`, `var(--color-accent)`), which is how hand-written CSS and
  utilities stay on the same values.
- **Tailwind emits only the theme variables it sees used.** A token read only
  with `var()` from a component stylesheet that is compiled separately can be
  missing from the output: declare such tokens in `@theme static`.
- **In a migration, tokens mirror the existing design — they do not redesign
  it.** A token takes its value from the existing token it replaces, and the
  breakpoints are the project's existing ones.
- Tokens are named by role (`frontend-styling` → *Tokens and values*):
  `--color-accent`, not `--color-orange`. Do not keep the default palette beside the project's
  tokens — an unused scale is an invitation to use it.
- **A theme variant is a class on an ancestor** that sets theme custom
  properties under itself; never a parallel set of utilities or a
  `@custom-variant` per theme.
- A token is added in the change that first needs it. Do not pre-populate the
  theme.

## Beside other stylesheets, during a scoped migration

Only inside the scope the user defined; outside it the previous stack stays as
it is.

- **Everything Tailwind emits is inside a cascade layer; an existing global
  stylesheet and a component library's own styles usually are not.** For a
  property both set, the utility loses (`frontend-styling` → *Native CSS* has
  the precedence rule); a property the older rule leaves alone is unaffected.
- **Utilities are global, so check for name collisions before the first one
  ships.** An existing class such as `.hidden` or `.container` on a screen
  outside the scope gains Tailwind's declarations as soon as that utility is
  generated. Where names collide, give Tailwind a prefix (`prefix(tw)`) and
  limit detection to the migrated folders (`source(none)` plus `@source`).
  Two consequences: utilities are then written `tw:flex`, and theme variables
  are emitted as `--tw-color-accent`, so hand-written CSS reads
  `var(--tw-color-accent)`. And the one-line `@import "tailwindcss"` brings
  Preflight with it — where Preflight stays off, import the
  theme and the utilities separately, each into its layer, with the prefix on
  both and the source limit on the utilities, followed by the scoped
  `@source` lines:

  ```css
  @layer theme, base, components, utilities;
  @import "tailwindcss/theme.css" layer(theme) prefix(tw);
  @import "tailwindcss/utilities.css" layer(utilities) prefix(tw) source(none);
  ```

  Without the `layer()` assignments the utilities are unlayered and can
  override existing unlayered styles, depending on specificity and source
  order. Put utilities on elements you own.
- **A third-party component gets no utilities on its internals.** Its host
  element may take placement utilities only (margin, flex or grid placement,
  width).
- **An element is styled by utilities or by the previous stack's classes, not
  both.** Migrate the element whole.
- **Whether Preflight (Tailwind's base reset) is imported is decided once, in
  the global CSS entry.** It restyles headings, lists and buttons app-wide,
  including on screens nobody migrated — never add or remove it inside a
  feature change.

## Project delta

- The installed Tailwind major, the global CSS entry that holds `@theme`, and
  whether Preflight is on.
- In a migration: its agreed scope, and the existing token file a new theme
  token takes its value from.
- The theme classes, if any.
- Whether a class-sorting formatter or a lint rule for utilities runs.
