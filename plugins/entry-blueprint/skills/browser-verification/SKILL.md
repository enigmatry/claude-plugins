---
name: browser-verification
description: Verifying a front-end change in a real browser before calling it done — run the app, use the changed flow like a user, measure layout at each breakpoint and at the 320px reflow width, check console, network, keyboard and media preferences, and compare before and after when a screen is migrated. Use this after any change to templates, styles or component structure, before reporting the work as finished.
---

# Verify UI changes in a browser

Lint, build and unit tests passing is not evidence that a UI change works: run
the app and test it in a browser Claude can drive (a Playwright or Chrome
DevTools MCP server, or Claude in Chrome). If no browser automation is
connected, or it keeps failing, say the UI was **not** verified instead of
reporting the change as done.

1. **Lint** with the project's check script and read the **warnings** too: they
   do not fail the build.
2. **Run** the app as the project documents (its `CLAUDE.md`/`AGENTS.md`); for
   the backend, the lightest way that serves the screen you changed.
3. **Open** a new tab — never reuse the user's tabs — and load the app.
4. **Use the changed flow like a user**: the happy path and at least one
   failure path (invalid input, an empty state). Warn the user before an action
   that opens an `alert` / `confirm` / `prompt`: it can block the automation.
5. **Console and network**: read the console for the app's errors and the
   network log for failed calls — an error page may hide the real status code,
   so check the response.
6. **Measure, don't eyeball**:
   - Resize to each side of the project's breakpoints and to the reflow width
     (320 CSS px) — at 320 nothing is cut off or unreachable, and nothing
     scrolls sideways except content that needs two dimensions (a data table,
     a map), which scrolls inside its own region. Confirm with
     `window.innerWidth`: on a scaled display the window size is in device
     pixels.
   - Compare `getBoundingClientRect()` of the affected elements (alignment,
     size, overflow).
   - Tab through the changed UI: reading order, visible focus, no trap.
   - For colour, focus or motion changes, emulate `forced-colors: active` and
     `prefers-reduced-motion: reduce`; say so when the tooling can't.
   - Markup moved between components: re-measure it — a style rule left behind
     silently stops matching.
7. **A migrated screen is compared with itself.** When a component moves from
   one styling technology or component library to another, capture
   it on the base branch and on the change at the same widths and states
   (default, hover, focus, invalid, disabled), and under one non-default theme
   where the project has themes. The migration is right when the differences
   are the intended ones; list them.
8. **Close** the tab you opened.
9. **Report** what you ran, the flows exercised, the widths and what you
   measured; name what you could not verify.

## Project delta

- How the app and its backend are started locally, and the URL.
- Which browser automation the repo configures.
- The breakpoints, and the theme or white-label classes to test under.
