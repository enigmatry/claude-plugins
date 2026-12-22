---
name: frontend-styling
description: How new markup and stylesheets are built at Enigmatry — native HTML elements and native CSS (custom properties, nesting, cascade layers, container queries), design tokens instead of literals, and where a style goes. Use this when writing or reviewing any .html template or .css file, or when deciding how to style something new. Utility classes belong to tailwind; an existing .scss file to scss; what the markup must achieve for users — contrast, keyboard, labels, reflow — to a11y.
---

# Front-End Styling — HTML & native CSS

> Read `frontend-foundations` first. This file owns **how** new markup and
> stylesheets are built; `a11y` owns **what they must achieve**. Where they
> meet, `a11y` is the stricter authority.

**New styling is native CSS plus utility classes.** No new stylesheet in a
preprocessor language, and no preprocessor feature brought back through a
plugin. Nothing here depends on a framework, a preprocessor or a component
library, and this file describes none of them: `tailwind` builds on it, and
each technology being retired has one skill of its own that points here —
`scss` for existing stylesheets, `angular-material` for the component library.

## Where a style goes

Take the first that fits:

1. **A native element or attribute that already does it** — `<button>`,
   `<dialog>`, `<details>`, `hidden`, `disabled`. No style at all.
2. **A utility class in the template** (`tailwind`) — spacing, layout, colour,
   typography and state of the element itself.
3. **A rule in the component's `.css` file** — what utilities cannot say
   readably: a selector that depends on a relative (`:has()`, a state on an
   ancestor), `@keyframes`, a `@container` query, markup the component does not
   write itself (rendered HTML, a chart, a map).
4. **A rule in the global CSS** — an element default, or a token. Never one
   component's look.

A cluster of utilities repeated across templates is a missing component, not a
missing class: extract the component.

## Markup

- **A native element beats a styled `div`.** `<button>` for actions, `<a href>`
  for navigation, `<ul>/<li>` for lists, `<table>` for tabular data,
  `<label for>` for labels, `<dialog>` for modals, `<details>/<summary>` for
  disclosure, `<select>`, `<progress>`, the typed `<input>`s.
- **No wrapper element** added only to carry a layout class — use one that
  exists. Grouping siblings that have no semantic parent (label, input, error)
  is fine.
- **No inline `style="…"`** and no script that sets `element.style`. State is a
  class or a native attribute (`aria-expanded`, `disabled`, `open`) that the
  stylesheet reads.
- **No computation in a template.** A property read, a reactive read or a
  form-state query is fine; an operator, a chain, or a call into your own
  component code belongs in the component — a template-invoked function re-runs
  on every render pass.
- Keep templates flat — extract a child component when nesting makes the file
  hard to scan.
- Landmarks, heading order, labels and focus: see `a11y`.

## Native CSS, not a preprocessor

| Instead of | Write |
|---|---|
| a preprocessor variable | a custom property, read with `var(--name)` |
| preprocessor nesting | native nesting — `&` is required to attach to the parent (`&.selected`, `&:hover`) |
| a mixin or `@extend` | a utility class, a shared class, or a selector list — native CSS has no mixin, so do not imitate one |
| `darken()`, `lighten()`, alpha helpers | `color-mix(in oklch, var(--color-accent) 50%, transparent)` |
| preprocessor arithmetic | `calc()`, `clamp()`, `min()`, `max()` |
| generated class families (`@for`, `@each`) | the classes written out, or a utility scale that already has them |
| breakpoint mixins | `@media (width >= 48rem)`, or a `@container` query when the component's own width is what matters |
| partials and `@use` | `@import` at the top of the file, bundled by the build; `@layer` to order what it brings in |

- **Use a feature only when it is [Baseline](https://web.dev/baseline) Widely
  available** for the project's supported browsers. A Newly available feature
  needs a fallback that leaves the UI usable.
- **A runtime number with a bounded set of values is a class per value**, each
  written out in full. Never build a class name by concatenation or
  interpolation — neither a search nor a utility generator finds it.

## Tokens and values

- **Never hard-code a colour, spacing step, radius, font size, z-index, shadow
  or duration.** Use a token — a custom property. A one-off literal is a
  design-system gap, not a shortcut: add the token.
- **Tokens are defined once, globally** — in the project's theme (`tailwind` →
  *Theme* where Tailwind is installed). A component never redefines a global
  value under a new name; it may *set* an existing custom property on itself to
  vary one instance.
- **Name a token for its role** (`--color-accent`, `--spacing-field-gap`),
  never its look (`--color-orange`).
- **A breakpoint is the one place a literal is allowed**, because a custom
  property cannot be read in a media query. Use only the project's defined
  breakpoints — 3 to 6 of them, in one place.
- `rem` for type and spacing that must scale with user font size; `px` only for
  hairlines and things that must not scale.
- **Zero *length* takes no unit** (`margin: 0`) — a `<time>` always needs one
  (`transition-duration: 0s`).
- **Modern colour syntax**: `rgb(0 0 0 / 50%)`, no named colours. Numeric
  `font-weight` (`600`, not `semibold`).
- `currentColor` for icon fills and strokes.
- **No hand-written vendor prefixes** — the build adds them.
- Contrast thresholds and why alpha on text fails: see `a11y`.

## Class naming

Hand-written classes follow the house convention — SMACSS thinking, no BEM, no
category prefixes:

- **Up to three words**, one or two is the target; **`a-z` and hyphens only**.
- **Name the module and its role, never its appearance**: `.product-card`,
  `.product-card-title`. A state is a plain adjective on its own class
  (`.selected`, `.expanded`) — not `is-selected`, not `product-card__title`.
- **Greppable in full** — never assemble a name with `&-`.

## Selectors and the cascade

- **Class selectors only.** No id selector, no attribute selector for styling
  hooks, no bare tag outside the global element defaults, no tag + class
  (`input.field`).
- **Nesting: three levels maximum, two is the target.** Avoid the `+`, `>`, `~`
  and `*` combinators — they couple the stylesheet to today's markup.
- **`!important` is disallowed**, and so is specificity raised to win a fight.
  Order is decided by `@layer`; keep shared rules at zero specificity with
  `:where()`.
- **A rule outside every `@layer` beats any rule inside one, whatever its
  specificity.** Legacy global stylesheets and third-party component styles are
  usually unlayered, so when an old rule overrides the new style, take that
  element out of the old rule's reach — migrate it, or narrow the old selector.
  Never `!important`.

## Third-party styles

Use the library's own theming or configuration API first. A global override
lives in one overrides stylesheet per library, repeating the vendor's selectors
in the vendor's order, loaded after it — the only place a vendor class may be
targeted. A component stylesheet never targets one.

## Layout and responsive

- **Mobile-first**: the base rule is the smallest screen; larger ones are added
  with `width >=`. Never `max-width` or `width <` queries.
- **Prefer intrinsic layout** — `flex-wrap`, `grid` with `minmax()` and
  `auto-fit`, `clamp()` — over a breakpoint, and a `@container` query over a
  media query for a reusable component.
- A custom element is `display: inline` until told otherwise: set `block`,
  `flex` or `grid` on it before sizing it.
- Transitions ≥ 100ms, removed or reduced under
  `@media (prefers-reduced-motion: reduce)`.
- The 320px reflow requirements are in `a11y` → *Reflow*.

## Files

- A component's styles are a `.css` file beside it, or none when utilities
  cover it.
- Global CSS has one entry stylesheet. It is never imported from, or into, a
  legacy stylesheet tree.
- **Keep files small** — one component or one concern, rarely past ~100 lines.

## Before you finish

A token or utility rather than a literal; no inline style; no new wrapper; no
`!important`; no vendor class targeted outside the overrides stylesheet; names
are two or three full kebab-case words, greppable in full; nesting ≤2 where
possible and no `>`/`+`/`~`; mobile-first; reduced motion honoured; the `a11y`
checks still pass; and the change was looked at in a browser
(`browser-verification`).

## Project delta

- Whether a lint gate covers `.css`, and which tool. A Stylelint setup that
  globs only preprocessor files checks nothing here — then review and
  `browser-verification` are the only checks.
- Where the global CSS entry and the tokens live, and the project's breakpoints.
- The supported browser set.
- Which legacy styling technologies are still in the repo, and therefore which
  of `scss` and `angular-material` apply.
