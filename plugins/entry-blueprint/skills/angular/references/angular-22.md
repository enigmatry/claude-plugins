# Angular 22

Load this when `@angular/core` in `package.json` is on major 22. It holds only
what differs from the main skill on this version.

## New code

- **OnPush is the default: leave `changeDetection` out** of a new component.
  `ChangeDetectionStrategy.Eager` in new code is only for the exception the
  main skill names (a host of dynamically created children that rely on
  eager checking); `Default` is its deprecated name and is never written.
- **`resource()`, `httpResource()` and Signal Forms are public API.**
- **A new service is `@Service()`**; one provided by a route or a component
  is `@Service({ autoProvided: false })` and listed in those `providers`.
  Existing `@Injectable()` services stay as they are.
- **An auto-provided service that should load lazily** is injected with
  `injectAsync()`. It does not apply to a service with
  `autoProvided: false`: its code loads with a feature only when the
  `providers` entry sits behind the lazy import — in the lazily imported
  route file, component or feature NgModule — not in an eagerly loaded route
  table that imports it.
- **`provideHttpClient()` needs no `withFetch()`** — it is deprecated because
  fetch is the default backend. `withXhr()` selects the older backend, which
  an app needs in the browser where it reports upload progress. Never on the
  server: server-side providers stay on fetch.
- **Forms**: Signal Forms may be used on this version; whether a given app
  uses them is its own choice (`entry-apps.md`, `new-apps.md`), and a
  hand-written form otherwise follows the forms the app already has.

## What `ng update` leaves behind

The update to 22 adds code that keeps the old behaviour. It is correct in
existing code, it is **not a convention finding**, and it is **never copied
into new code**. It is still reviewed for correctness like any other code.

- **`ChangeDetectionStrategy.Eager`** on every component that had no setting.
  Remove it one component at a time, after checking that what its template
  reads is a signal, goes through the `async` pipe, or is followed by
  `markForCheck()` — and the same for any child it creates dynamically.
- **`strictTemplates: false`** where the project had not set it. Turning
  strict templates on is a change of its own.
- **The wrapper the safe-navigation migration puts around `?.`** in templates.
  Leave it; write plain `?.` in a new template.
- **`withXhr()`** in a `provideHttpClient()` that named no backend. Keep it
  in the browser providers where the app shows upload progress; otherwise it
  goes in a separate change. Two places where what the update wrote is a
  defect, not a leftover: beside `withRequestsMadeViaParent()`, which throws
  in development mode as soon as those providers are evaluated and passes
  unnoticed in a production build, and in server-side providers.

Do not clear these in bulk, and do not silence a lint rule that reports them:
how existing code is treated is decided in the project's lint config.
