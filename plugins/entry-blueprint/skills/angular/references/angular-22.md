# Angular 22

Load this when `@angular/core` in `package.json` is on major 22. It holds only
what differs from the main skill on this version.

## New code

- **OnPush is the default: leave `changeDetection` out** of a new component.
  `ChangeDetectionStrategy.Eager` in new code needs a stated reason;
  `Default` is its deprecated name and is never written.
- **`resource()`, `httpResource()` and Signal Forms are public API.**
- **A new service is `@Service()`**; one provided by a route or a component
  is `@Service({ autoProvided: false })` and listed in those `providers`.
  Existing `@Injectable()` services stay as they are.
- **A dependency that should load lazily** is injected with `injectAsync()`.
- **`provideHttpClient()` needs no `withFetch()`** — it is deprecated because
  fetch is the default backend. `withXhr()` selects the older backend, which
  an app needs where it reports upload progress.
- **Forms**: a hand-written form follows the forms the app already has.
  Signal Forms are for an app that has chosen them (`forms.md`).

## What `ng update` leaves behind

The update to 22 adds code that keeps the old behaviour. It is correct in
existing code, it is **not a review finding**, and it is **never copied into
new code**.

- **`ChangeDetectionStrategy.Eager`** on every component that had no setting.
  Remove it one component at a time, after checking that what its template
  reads is a signal, goes through the `async` pipe, or is followed by
  `markForCheck()`.
- **`strictTemplates: false`** where the project had not set it. Turning
  strict templates on is a change of its own.
- **The wrapper the safe-navigation migration puts around `?.`** in templates.
  Leave it; write plain `?.` in a new template.
- **`withXhr()`** in a `provideHttpClient()` that named no backend. Keep it
  where the app shows upload progress; otherwise it goes in a separate change.

Do not clear these in bulk, and do not silence a lint rule that reports them:
how existing code is treated is decided in the project's lint config.
