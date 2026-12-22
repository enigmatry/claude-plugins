---
name: tailwind
description: How Tailwind CSS utility classes are used at Enigmatry — utilities in templates, complete class names, theme tokens instead of arbitrary values, variants for state and breakpoints, no @apply, the theme as the single token source, and how utilities coexist with legacy stylesheets. Use this when writing or reviewing utility classes in a template, the theme, or the global CSS entry. Builds on frontend-styling, which decides whether a style is a utility at all.
---

# Tailwind CSS

> Read `frontend-styling` first — it owns markup, native CSS and *Where a style
> goes*. This file carries only what is true because of Tailwind.

## Before you write a utility

- **The project's `package.json` is the authority for whether, and which,
  Tailwind is installed.** If `tailwindcss` is not listed, no utility class
  generates anything: say so and stop — do not write utilities that silently do
  nothing, and do not hand-write CSS that imitates them. Installing it is a
  change of its own.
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
  `text-[#F1702F]` is a literal with extra syntax: use the token, and add it to
  the theme when it is missing. An arbitrary value is acceptable only for a
  value that is genuinely one of a kind (a `calc()` against a measured
  sibling) — never for a colour.
- **State and breakpoints are variants**, not extra CSS: `hover:`,
  `focus-visible:`, `disabled:`, `aria-expanded:`, `aria-invalid:`,
  `data-[state=open]:`. Prefer an `aria-*` or `data-*` variant over a toggled
  class — the look then cannot drift from the state assistive technology reads.
- **Responsive variants are mobile-first**: the bare utility is the smallest
  screen, `sm:`/`lg:`… add from that width up. Never a `max-*:` variant to undo
  a wider style.
- **No `!` important modifier.** `frontend-styling` → *Selectors and the
  cascade* says what to do when a legacy rule wins.
- **No `@apply`.** A repeated cluster of utilities is a component
  (`frontend-styling` → *Where a style goes*); a rule that needs real CSS is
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
- **In a migration, tokens mirror the existing design — they do not redesign
  it.** A token takes its value from the legacy token it replaces, and the
  breakpoints are the project's existing ones.
- **Name by role**: `--color-accent`, `--color-status-warning`, not
  `--color-orange`. Do not keep the default palette beside the project's
  tokens — an unused scale is an invitation to use it.
- **A theme or white-label variant is a class on an ancestor** that sets theme
  custom properties under itself; never a parallel set of utilities or a
  `@custom-variant` per customer.
- A token is added in the change that first needs it. Do not pre-populate the
  theme.

## Living beside legacy stylesheets

- **Everything Tailwind emits is inside a cascade layer; a legacy global
  stylesheet and a component library's own styles usually are not.** Unlayered
  rules win over layered ones regardless of specificity, so a utility on an
  element those rules also target will lose. Put utilities on elements you own.
- **A third-party component gets no utilities on its internals.** Its host
  element may take placement utilities only (margin, flex or grid placement,
  width).
- **An element is styled by utilities or by legacy classes, not both.** Migrate
  the element whole.
- **Whether Preflight (Tailwind's base reset) is imported is decided once, in
  the global CSS entry.** It restyles headings, lists and buttons app-wide,
  including on screens nobody migrated — never add or remove it inside a
  feature change.

## Project delta

- The installed Tailwind major, the global CSS entry that holds `@theme`, and
  whether Preflight is on.
- The legacy token file a new theme token takes its value from.
- The white-label or theme classes, if any.
- Whether a class-sorting formatter or a lint rule for utilities runs.
