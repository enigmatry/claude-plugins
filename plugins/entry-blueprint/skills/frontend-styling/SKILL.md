---
name: frontend-styling
description: How markup and stylesheets are built at Enigmatry, whatever the project's stack — staying on the stack the project already uses, semantic markup, design tokens instead of literals, class naming, selectors and the cascade, mobile-first layout, third-party styles — plus the rules for native CSS in a project that uses it. Use this when writing or reviewing any .html template or stylesheet. What is specific to one stylesheet language, utility framework or component library lives in that technology's own skill; what the markup must achieve for users — contrast, keyboard, labels, reflow — in a11y.
---

# Front-End Styling

> Read `frontend-foundations` first. This file owns **how** markup and
> stylesheets are built; `a11y` owns **what they must achieve**. Where they
> meet, `a11y` is the stricter authority.

This file is technology-neutral. What is true only because of one stylesheet
language, utility framework or component library lives in that technology's
own skill, which builds on this file. This file names and describes none of
them.

## The project's stack decides

**Write in the stack the project already uses, for new features and modules as
much as for edits.** A stack is the stylesheet language, the utility framework
if any, and the component library if any; read it from `package.json` and the
existing stylesheets and templates, not from preference.

- A project whose stylesheets are written in a preprocessor keeps writing in
  it — never a native `.css` file beside them.
- A project without a utility framework does not get one — nor classes written
  to imitate one. The utility classes its own stack already ships stay in use.
- A project built on a component library gets that library's components for
  new screens too — never a hand-built native equivalent beside them.
- A project already on native CSS, a utility framework or native elements
  keeps to those.

**Changing any part of the stack is a migration, and a migration happens only
when the user explicitly asks for it and defines its scope** — which screens,
components or files. Outside that scope the old stack still rules; inside it,
follow the target technology's skill and migrate each unit whole. Never start,
widen or continue a migration as a side effect of another change, and never
propose one in place of the work that was asked for. Asked to migrate without
a scope? Ask for it — a scope written in the repo's notes counts only when the
user points to it.

## Where a style goes

Take the first that the project's stack offers:

1. **An element, attribute or component that already does it** — a native
   element (`<button>`, `<details>`, `hidden`, `disabled`) or the project's
   component for the job. No style at all.
2. **A utility class in the template** — one the project's stack already
   provides.
3. **A rule in the component's stylesheet** — the component's own look, and
   what utilities cannot say readably.
4. **A rule in the global styles** — an element default, a token, a shared
   class. Never one component's look, with one exception: the class of a
   component's root element that no template renders (a routed page, content
   created at runtime), which only the global styles can reach. Keep that
   rule to the element's own box.

## Markup

- **Use the semantic element.** `<button>` for actions, `<a href>` for
  navigation, `<ul>/<li>` for lists, `<table>` for tabular data, `<label for>`
  for labels — or the project's component library equivalent where the project
  has one (see `a11y` → *Non-negotiables*). Never a styled `div`.
- **No wrapper element** added only to carry a layout class — use one that
  exists. Grouping siblings that have no semantic parent (label, input, error)
  is fine.
- **No inline `style="…"`, no style binding and no script that sets
  `element.style`** — not for a value known only at runtime either (a progress
  width, a measured position). When a case seems to need one, **stop and ask
  the user**: they find another way or grant an exception for that case, and
  it is never introduced without them. One already in the code is not copied.
  State is a
  class the stylesheet reads. Where the project's utility framework styles
  from a native or ARIA attribute through its variants, that attribute is the
  state — hand-written stylesheets still select by class.
- **No computation in a template.** A property read, a reactive read or a
  form-state query is fine; an operator, a chain, or a call into your own
  component code belongs in the component — a template-invoked function re-runs
  on every render pass.
- Keep templates flat — extract a child component when nesting makes the file
  hard to scan.
- Landmarks, heading order, labels and focus: see `a11y`.

## Tokens and values

- **Never hard-code a colour, spacing step, radius, font size, z-index or
  breakpoint.** Use the project's token layer, in the form its stack defines
  it. A one-off literal is a design-system gap, not a shortcut.
- **Tokens are defined once, globally**, and named for their role (`accent`,
  `field-gap`), never their look (`orange`).
- `rem` for type and spacing that must scale with user font size; `px` only for
  hairlines and things that must not scale.
- **Zero *length* takes no unit** (`margin: 0`) — a `<time>` always needs one
  (`transition-duration: 0s`). Precision to 2 decimals.
- **Modern colour syntax**: `rgb(0 0 0 / 50%)`, short hex, no named colours. Numeric
  `font-weight` (`600`, not `semibold`).
- **No hand-written vendor prefix on a standard property** — the build adds
  them.
- Contrast thresholds, icon colours and why alpha on text fails: see `a11y`.

## Class naming

Hand-written classes follow the house convention — SMACSS thinking, no BEM, no
category prefixes. SMACSS was chosen deliberately: kebab-case reads better than
`underscore__case`, and BEM pushes toward fixed HTML structure and long names.

- **Up to three words**, one or two is the target. Needing more means the
  component should be split.
- **`a-z` and hyphens only** — no numbers, no underscores, no PascalCase.
- **Name the module and its role, never its appearance.**

| Category | How it is named | Example |
|---|---|---|
| Base | bare element selector, global element defaults only | `button { … }` |
| Layout | the region itself | `.sidebar`, `.page-content` |
| Module | the component | `.product-card` |
| Sub-module / variant | module name plus a word | `.product-card-title`, `.product-card-compact` |
| State | the state, as a plain adjective | `.selected`, `.loading`, `.expanded` |
| Theme | the theme | `.dark`, `.compact` |

- A state is its own class (`.product-card.selected`) — not `is-selected`, not
  `product-card__title`.
- **Greppable in full** — never assemble a name with `&-`.

## Selectors and the cascade

- **Class selectors only.** No id selectors, no attribute selectors. The single
  exception is base HTML-element styling in the global element defaults, and
  those files contain *no* class selectors — never mix the two.
- **Nesting: three levels maximum, two is the target.**
- **Avoid the `+`, `>`, `~` and `*` combinators.** They couple the stylesheet
  to the HTML. A plain descendant selector is right in the large majority of
  cases.
- **`!important` is disallowed.** If you need it, the selector above it is
  wrong.

## Third-party styles

**Never mix vendor styles with custom ones.** Use the library's own theming or
configuration API first. Beyond that there are exactly two sanctioned ways to
override a third-party style, and the choice is about scope:

1. **Globally** — one overrides stylesheet per library that repeats **the same
   selectors in the same order** as the vendor, loaded after it. This is the
   only place a vendor-generated class may be targeted.
2. **Locally** — introduce **your own class** and override with a deeper
   selector under it. Never by piercing a framework's style encapsulation,
   so under scoped styles this reaches only elements in your own template:
   what a vendor component renders inside itself is changed through its
   theming API or the global overrides stylesheet.

## Layout and responsive

- **Mobile-first with `min-width`.** Never a `max-width` query.
- **An application defines 3–6 breakpoints in a single place and sticks to
  them** — never a literal width that is not one of them.
- **Prefer intrinsic layout** (`flex`, `grid`, `clamp()`, `minmax()`,
  `auto-fit`) over a breakpoint whenever the layout can adapt by itself.
- Transitions ≥ 100ms; reduced motion per `a11y`.
- The 320px reflow requirements are in `a11y` → *Reflow*.

## Files

- Component styles live beside their component; everything global lives under
  one styles folder.
- **Keep files small** — one component's styles or one concern, rarely past
  ~100 lines.

## Native CSS

Applies where the project's stylesheets are native `.css` — by its own choice,
or inside a migration the user scoped. It does not apply to a project on a
preprocessor.

- **Native features only** — no preprocessor feature brought back through a
  plugin. Nesting is native: `&` is required to attach to the parent
  (`&.selected`, `&:hover`). There is no mixin, so do not imitate one: share a
  class or a selector list.
- **Derived values are computed by the browser**: `calc()`, `clamp()`,
  `min()`, `max()`; a translucent variant of an opaque token is
  `color-mix(in oklch, var(--color-accent) 50%, transparent)`.
- **Queries use range syntax** — `@media (width >= 48rem)` — or a `@container`
  query when the component's own width is what matters.
- **Files are combined with `@import`** at the top of the file, bundled by the
  build.
- **Tokens are custom properties** (`--color-accent`), read with `var()`. A
  breakpoint is the one place a literal is allowed, because a custom property
  cannot be read in a media query — use only the project's defined ones.
- **Use a feature only when it is [Baseline](https://web.dev/baseline) Widely
  available** for the project's supported browsers. A Newly available feature
  needs a fallback that leaves the UI usable.
- **Order between groups of rules is decided by `@layer`**; specificity still
  decides inside one layer, so keep shared rules at zero specificity with
  `:where()`. For the same property, a normal declaration outside every
  `@layer` beats one inside a layer whatever its specificity — so where
  layered and unlayered styles meet, take the element out of the unlayered
  rule's reach rather than reaching for `!important`.
- **A runtime number with a bounded set of values is a class per value**, each
  written out in full. Never build a class name by concatenation.

## Before you finish

The change stays in the project's stack, and inside the scope when it is a
migration; a token rather than a literal; no inline style; no new wrapper; no
`!important`; no vendor class targeted outside the overrides stylesheet; names
are one to three full kebab-case words, greppable in full; nesting ≤2 where
possible and no `>`/`+`/`~`; mobile-first; the `a11y` checks still pass; and
the change was looked at in a browser (`browser-verification`).

## Project delta

- The project's stack: stylesheet language, utility framework, component
  library — and any migration scope the team has agreed.
- Which style linter runs, on which files, and whether it is a CI gate.
- Where the tokens and the breakpoints live.
- The supported browser set.
