---
name: a11y
description: Accessibility — WCAG 2.2 Level AA conformance for user-facing UI. Use this whenever building or reviewing a UI component, form, navigation or user-facing HTML/Angular template, or when asked for an accessibility or screen-reader review. It defines what the UI must achieve for users; how markup and stylesheets are built is frontend-styling.
---

# Accessibility — WCAG 2.2 AA

> Read `frontend-foundations` first. `frontend-styling` owns how markup and
> stylesheets are built and the token system; this file owns what they must
> achieve.

**Normative vs house rules.** An unmarked rule in this file is a WCAG 2.2 AA
conformance requirement — in review, a violation is 🟡 IMPORTANT per
`frontend-code-review`. A rule tagged ***(house rule)*** goes beyond normative
WCAG: follow it when writing, but in review flag a violation as a 🟢 suggestion
unless the host project has adopted the rule as its own standard.

## Non-negotiables

- Conform to [WCAG 2.2 Level AA](https://www.w3.org/TR/WCAG22/). Go beyond
  minimum conformance where it meaningfully improves usability.
- **Use the project's component library's patterns.** Do not recreate a component
  it already provides. Inside a migration off that library (`frontend-styling`
  → *The project's stack decides*) the replacement meets every requirement in
  this file. If unsure, copy an existing usage in the repo. The result
  must still have a correct accessible name/role/value, keyboard behaviour, focus
  management, visible label and sufficient contrast.
- **No library component for the job? Prefer native HTML over ARIA.** Add ARIA
  only when native semantics cannot express it — never onto an element whose
  native semantics already work (`required`, not `aria-required`, on an
  `<input>`; `aria-required` only where the control cannot take the native
  attribute).
- **Every element exposes a correct accessible name, role, value, state and
  properties** (WCAG 4.1.2). State that changes — expanded, selected, checked,
  invalid, busy — must change programmatically too, not only visually.
- **Never claim output is "fully accessible."** Generated markup still needs
  manual review and assistive-technology testing.

## Inclusive language and cognitive load

- Respectful, people-first language in user-facing text; no assumptions about
  ability, cognition or experience.
- Plain language, consistent page structure and navigation order, and an
  interface free of unnecessary distraction.

## Structure and semantics

- Landmarks — `header`, `nav`, `main`, `footer` — used for what they mean.
- Headings introduce sections and never skip a level. **One `h1` per page**
  *(house rule — WCAG permits multiple `h1`s)*, normally the first heading
  inside `main`.
- A descriptive `<title>` (SC 2.4.2), formatted "Unique page - section - site"
  *(house rule as to the format — WCAG requires only that the title describe
  the page)*.

## Keyboard and focus

- **Every interactive element is keyboard operable, has clearly visible focus,
  and creates no keyboard trap.**
- Tab order follows reading order and is predictable.
- Hidden content is not focusable (`hidden`, `display: none`,
  `visibility: hidden`). Anything under `aria-hidden="true"` — including its
  descendants — must not be focusable.
- **Static content is never tabbable.** The one exception is `tabindex="-1"` on
  an element that needs programmatic focus.
- **The focused element is never entirely hidden** by content the author put
  on top — a sticky header, footer, banner or non-modal panel (SC 2.4.11).
  Content the user can move is judged at its initial position, and content
  the user opened may cover focus if the user can reveal it without moving
  focus — dismissing the content, scrolling with the keyboard, or changing
  which layer is on top. `scroll-padding` on the scroll container is the usual technique.
- **Focus is placed on purpose when content is removed.** SC 2.4.3 requires a
  focus order that keeps meaning and operability; when the focused element
  disappears — a deleted row, a dismissed message, a closed dialog or panel, a
  replaced step — leaving focus to the browser rarely meets it. The order to
  use *(house rule — WCAG accepts any logical destination)*: a closed dialog
  returns focus to the control that opened it, or to the nearest logical
  control when that one is gone; a removed item hands it to the next item,
  else the previous one, else the list's heading or container
  (`tabindex="-1"`). Verify where focus landed, then press Tab: the next
  stop follows on from there. Leaving the page or wrapping to its start is
  normal only when no tabbable element follows the place focus was put.

### Skip link

WCAG 2.4.1 (Bypass Blocks) requires *a* mechanism to skip repeated blocks; a
skip link as the first focusable element on the page is the house's chosen
technique *(house rule as to the technique — an equivalent bypass mechanism
also conforms)*.

```html
<header>
  <a href="#maincontent" class="sr-only">Skip to main content</a>
</header>
<main id="maincontent" tabindex="-1">
  <h1>…</h1>
</main>
```

```css
.sr-only:not(:focus):not(:active) {
  clip-path: inset(50%);
  height: 1px;
  overflow: hidden;
  position: absolute;
  white-space: nowrap;
  width: 1px;
}
```

### Composite widgets

A component with internal arrow-key navigation (tabs, listbox, menu, grid, date
picker) exposes **one tab stop** and manages focus internally:

- **Do not hand-roll one the project can get ready-made** *(house rule — a
  correct hand-written widget also conforms)*. A headless widget library the
  project already has (Angular Aria in an Angular app, for instance) supplies
  the keyboard model and ARIA; a hand-written one is the last resort. Its
  patterns sit on native controls (a toolbar of `<button>`s); what is wrong is
  using one to replace or repeat semantics a native element already has.
- **`role="toolbar"` is for a group of three or more controls** *(house rule,
  after the ARIA Authoring Practices)*. The role only announces the group: the
  single tab stop and the arrow keys have to be implemented, by the library
  or by focus management. For two buttons that costs more than it gives.
- **Roving tabindex** — exactly one item has `tabindex="0"`, all others `-1`;
  arrow keys swap the attribute and call `.focus()`.
- **`aria-activedescendant`** — the container is focusable and arrow keys update
  `aria-activedescendant="IDREF"`.

## Status messages

A message that appears without a page load and without taking focus — saved,
failed, 12 results, loading, item removed — must reach assistive technology
without moving focus (SC 4.1.3).

That outcome is the requirement; the rules below are the techniques this
house uses to meet it.

- **Put it in a live region**: `role="status"` for success, progress and result
  counts; `role="alert"` for an error the user must act on. Focus stays where
  it is.
- **The region exists before the text does.** A live region inserted together
  with its message is often not announced: render the empty container up
  front and change only its text.
- **The same text twice is announced once.** A request that fails again with
  the same message stays silent unless the region's content actually changes:
  clear it before setting it, or make the text differ (a count, a time).
- **An error state is a message too.** A page that cannot load its data — an
  unknown id, an invalid parameter, a failed request — says so in text, in a
  live region or as the page's main content with focus moved to its heading;
  a blank or endlessly loading page is a failure.
- `aria-busy="true"` is for a region rebuilt in several steps that should be
  read once, when complete; set it back to `false` after the last update, on
  failure too, or the result may never be announced. Do not set it on a region whose intermediate
  updates (progress) are meant to be announced: assistive technology may hold
  them back while it is busy.
- One message per event. Do not announce what focus movement already announces.

## Contrast and colour

- Text contrast ≥ **4.5:1** (large text ≥ **3:1**; large means ≥ 24px regular or
  ≥ 18.66px bold).
- Focus indicators and key control boundaries ≥ **3:1** against adjacent colours.
- **Never rely on colour alone** for error, success, required or selected state —
  add text and/or an icon with an accessible name.
- **Do not invent colours.** Use the project's design tokens. If no palette
  exists, define a small token set and use only those:
  `--color-bg`, `--color-text`, `--color-muted-text`, `--color-link`,
  `--color-border`, `--color-focus`, `--color-danger`, `--color-success`.
- **Avoid alpha for text and key affordances** — contrast becomes
  background-dependent and usually fails.
- Verify contrast in every interactive state: default, hover, active, focus,
  visited, disabled.
- Unsure? Very dark text on very light backgrounds or the reverse. Never
  mid-grey on white.

## Forced colors / High Contrast

- **Never override or disrupt OS accessibility settings.** The UI must adapt to
  Forced Colors mode automatically; avoid hard-coded colours that fight the
  user's system colours.
- Use `@media (forced-colors: active)` only where system defaults fall short, and
  inside it use **system colour keywords** (`ButtonText`, `ButtonBorder`,
  `CanvasText`, `Canvas`) — never fixed hex or RGB.
- In forced colors, box shadows and decorative gradients disappear — do not rely
  on them to convey state.

```css
@media (forced-colors: active) {
  .button { border: 2px solid ButtonBorder; }
}

/* a shadow-based focus ring disappears in forced colors —
   pair it with a transparent outline, which the mode repaints */
.button:focus-visible {
  box-shadow: 0 0 4px 3px rgb(90 50 200 / 70%);
  outline: 2px solid transparent;
}
```

- **`forced-color-adjust: none` needs an explicit justification** and an
  accessible alternative that still works in the mode.
- Icons follow text colour: `fill: currentColor; stroke: currentColor;` — never
  fixed colours inside an SVG.

## Reflow (SC 1.4.10)

At 320px wide, nothing essential may be removed, obscured or truncated, and the
user must not scroll horizontally to read multi-line text. Content that needs
two dimensions (a data table, a map) may scroll sideways inside its own
region; everything in it stays reachable.

- Multi-column layouts stack to a single column; text wraps; controls rearrange
  vertically.
- Content collapsed in the narrow layout must stay available; make it reachable
  **within one click** *(house rule — WCAG requires availability, not a click
  budget)*.
- Responsive primitives with fluid sizing; no fixed widths that force
  two-dimensional scrolling.
- `max-width: 100%` on images, video, canvas and iframes.
- `min-width: 0` on flex/grid children so they can shrink;
  `overflow-wrap: anywhere` for long URLs and tokens.
- Avoid absolute positioning and `overflow: hidden` where they cause content
  loss.
- Every interactive element stays visible, reachable and operable.

## Target size, timing and motion

- **Pointer targets are at least 24×24 CSS px** (SC 2.5.8), or spaced so a 24px
  circle centred on each does not overlap a neighbour. Small icon buttons are the
  usual offender — pad the hit area, do not shrink the icon.
- **Give users enough time** (SC 2.2.1). Any time limit is adjustable,
  extendable, or can be turned off.
- **Moving, blinking or scrolling content** that starts automatically and lasts
  more than 5 seconds can be paused, stopped or hidden (SC 2.2.2).
  **Auto-updating content** (tickers, live feeds) gets no 5-second grace: at any
  frequency and duration it can be paused, stopped, or have its update frequency
  controlled — hiding is not a sufficient mechanism for it.
- **Nothing flashes more than three times per second** (SC 2.3.1), and motion
  respects `@media (prefers-reduced-motion: reduce)`.
- **Time-based media needs alternatives** — captions for video, transcripts for
  audio, audio description where the visual carries meaning of its own.

## Controls and labels

- **Every interactive element has a visible label**, and that label does not
  disappear once the field has focus or a value.
- **The accessible name contains the visible label** — required for voice
  access. If you use `aria-label`, include the visible text inside it.
- Several controls sharing one visible label (many "Remove" buttons) get an
  `aria-label` that keeps the visible text and adds the distinguishing context.

## Forms

- Every control has a programmatic label — prefer `<label for="…">`. The label
  describes the input's purpose.
- Help text is associated with `aria-describedby`.
- Required fields are indicated visually **and** programmatically — the native
  `required` attribute where the control supports it, `aria-required="true"`
  where it does not.
- Error messages explain **how to fix** the problem. Invalid fields carry
  `aria-invalid="true"` (removed when valid) and link their inline error via
  `aria-describedby`.
- **Do not disable the submit button** solely to prevent submission. On submit
  with invalid input, move focus to the first invalid control.

## Graphics, navigation, tables

- Informative images need a meaningful alternative — `alt` on `<img>`,
  `role="img"` plus `aria-label`/`aria-labelledby` on inline `<svg>`. Decorative
  ones are hidden: `alt=""`, or `aria-hidden="true"`.
- Navigation is a `<nav>` landmark; its links are grouped in lists *(house rule
  as to the lists — WCAG requires the structure to be programmatically
  determinable, which a list is the usual way to do)*. **Never `role="menu"` /
  `role="menubar"` for site navigation.** Expandable navigation toggles with a
  `<button>` carrying `aria-expanded`; `Escape` may close it.
- Static tabular data uses `<table>` with `<th>` headers. `role="grid"` is for a
  widget in which the user needs to move between cells with the keyboard —
  because the cells are operated (edited, selected, activated) or hold
  controls. Ask whether the cells are interactive, not whether arrow keys
  could be added. A grid's cells are nested in rows (`row` → `gridcell`) and
  it takes on the composite-widget keyboard contract above. Data that is only
  read stays a `<table>` *(house rule — ARIA also allows a read-only grid)*.

## Final verification

Before finishing, walk the changed UI through each section above and confirm
nothing regressed — the sections are the checklist, and each rule lives only
there:

- *Structure and semantics*
- *Keyboard and focus* (including the bypass mechanism, focus after removal
  and composite widgets)
- *Status messages*
- *Contrast and colour*, *Forced colors / High Contrast*
- *Reflow*, *Target size, timing and motion*
- *Controls and labels*, *Forms*
- *Graphics, navigation, tables*

Then say what was *not* verified. Automated generation catches structure, not
lived experience — recommend manual testing (e.g. Accessibility Insights, a
screen reader pass).

## Project delta

- Which component library is in use, and therefore which patterns are
  off-limits to reimplement.
- Where the colour tokens live and whether a dark or high-contrast theme exists.
- Any a11y linting or automated audit already running in CI.
