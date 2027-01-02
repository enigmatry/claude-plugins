---
name: angular
description: Angular authoring conventions, written modern-first (signals, standalone, inject()), with the rules that differ per installed Angular major (21, 22) and for existing versus brand-new apps in reference files. Use this when writing or reviewing Angular components, services, directives, pipes, interceptors, guards, resolvers or Angular templates (control flow, bindings, i18n), including generators that emit them. Unit and component specs are covered by angular-testing, Playwright e2e specs by generating-e2e-tests; markup and stylesheets by frontend-styling and the skill of the project's styling technology.
---

# Angular

> Read `frontend-foundations` first (cross-cutting rules) and `typescript`
> (language delta — casing, types, class method style, `async/await`). This file
> owns everything that is true *because of Angular*: the component model, member
> visibility, artifact suffixes, lifecycle hooks, templates, RxJS and forms.
> It names no component library and no stylesheet language: the examples use
> the app's own components, and a component library has a skill of its own
> that loads when the project depends on it. The one exception is
> `references/new-apps.md`, which names the stack a brand-new app starts on.
>
> It holds the house's choices and the known traps, not a description of the
> framework: how an API works comes from the documentation of the installed
> version, or from the Angular team's own `angular-developer` skill where the
> project has it. Where that and this file differ on a choice, this file wins.

Written modern-first: signals, standalone, `inject()`, control-flow blocks.
Notes marked *(NgModule projects)* apply only when the repo is genuinely still
on that pattern.

## Read the project first

Before writing or reviewing, read `package.json` once and load what matches:

- **The `@angular/core` major** → `references/angular-21.md` or
  `references/angular-22.md`. Where the declared range allows more than one
  major, take it from the lockfile or the installed package. The two files
  cover the supported majors. **An older major** uses `angular-21.md` — its
  rules (explicit OnPush, `@Injectable`) are the safe ones there — and every
  API this file names is first checked to exist in the installed package. **A
  newer major** uses `angular-22.md`, checked the same way. This file holds what is true on both; a rule
  that differs by version lives only there.
- **`@enigmatry/entry-components` among the dependencies** →
  `references/entry-apps.md`.
- **A project being created, or one started on the new-app stack** →
  `references/new-apps.md`.

Before calling an API experimental, deprecated or stable, look it up in the
installed package (`node_modules/@angular/*`), not in memory: the status
changes between majors.

## Older patterns in existing code

An app does not become a new app by moving to a newer Angular. In existing
code these are supported and are **not findings**: NgModules and
`standalone: false`, `zone.js`, `@Input()` / `@Output()`, `*ngIf` / `*ngFor`,
class-based interceptors and guards, reactive forms, lifecycle hooks.

New hand-written code uses the modern form this file describes. Existing code
is converted when you are already changing it, or in a migration the user
asked for and scoped — never wholesale as a side effect.

## Component structure

- **Standalone is the default from Angular 19** — do **not** write
  `standalone: true`; it is redundant metadata the style guide tells you to omit.
  List every module or standalone dependency the template uses —
  `ReactiveFormsModule` included — explicitly in `imports`.
- **Every new component is OnPush.** Whether that is written or implied
  depends on the Angular major — see the version file. Never `Default`. The
  one exception is a component that hosts, dynamically, children that rely
  on eager checking; it says so where it sets the strategy.
- **`inject()` for all DI** — never constructor injection. A decorator that
  cannot be avoided (`@Inject(SOME_TOKEN)` demanded by a framework base class) is
  the only exception; treat any new case as worth questioning.
- **`inject()` goes in a field initializer** (or the constructor). The
  constructor holds nothing else except registrations that need the injection
  context: `effect()`, `afterNextRender()`, `afterRenderEffect()` and
  `DestroyRef.onDestroy()`.
- **A constant holding an `InjectionToken` is UPPER_SNAKE_CASE**
  (`API_BASE_URL`), however it is created — the named exception to
  `typescript`'s camelCase constants, because it sits in `providers` beside
  Angular's own (`LOCALE_ID`, `APP_ID`).
- Keep components thin — business logic belongs in injected services.
- **Do not introduce lifecycle hooks in new code.** A signal-based alternative
  exists for every common case (table below).
- **Selectors carry the project's prefix** — `app-*` for an application,
  the library's own prefix for library code, and `[prefix-*]` for attribute
  directives. A selector without it is a finding.
- *(NgModule projects)* Match the existing feature-module structure and do not
  convert modules wholesale as a side effect of another change. When you do
  convert a component, **remove it from its NgModule's `declarations` and move
  its dependencies into the component's own `imports`** in the same change. A
  dependency that only ships as an NgModule is no obstacle: a standalone
  component imports the module itself.

## Member visibility

Pick the narrowest that works. The compiler enforces the top and bottom of this
scale, so it is not merely stylistic.

- **`private`** — the default. Anything the template does not reference.
- **`protected`** — a member used **only by this component's own template**.
  Angular's template type-checker can read protected members, so this keeps
  template-only state and handlers out of the class's public surface and marks
  them at a glance. Applies to signals, `computed()`, and handler methods alike.
- **`public`** — only the component's actual contract: `input()` / `output()` /
  `model()`, and anything a parent, a directive or a test genuinely calls.

```ts
readonly productId = input.required<number>();                 // contract → public
protected readonly isExpanded = signal(false);                 // template only
protected readonly toggle = (): void => this.isExpanded.update(v => !v);
private readonly service = inject(ProductService);             // internal
```

A `private` member referenced from the template is a template type-check error —
that is the mechanical backstop. There is no equivalent check pushing `public`
down to `protected`, so that one is on you and on review.

## Artifact file suffixes

`typescript` names the file after the identifier inside it, suffix and all.
**Which suffixes exist is the project's choice: take it from `angular.json`
and the lint config, not from upstream docs or from this file.** A project on
the dotted set uses `.component.ts`, `.service.ts`, `.pipe.ts`,
`.directive.ts`, `.interceptor.ts`, `.guard.ts`, `.resolver.ts`, plus
`.model.ts` for a class that is none of those, `.interface.ts` and `.enum.ts`
— with class names to match (`ProductListComponent`). A project on the newer
defaults uses none (`product-list.ts`, `ProductList`). Angular changed
its schematic defaults in v20 — suffix-less components and services,
hyphenated guards — and a repo that configured the older dotted suffixes did so
on purpose, so `ng generate` will agree with the config and the docs will not.

A lazy feature's route table is a bare `routes.ts`; the folder carries the
identity.

## Signals

Prefer signals over a component-level `BehaviorSubject` for local reactive state.

Visibility follows the section above: the contract is public, everything the
template reads is `protected`, the rest is `private`.

```ts
readonly productId = input.required<number>();          // replaces @Input
readonly label = input('default label');
readonly selected = output<Product>();                  // replaces @Output + EventEmitter
readonly value = model<string>('');                     // two-way binding

protected readonly count = signal(0);
protected readonly increment = (): void => this.count.update(v => v + 1);
protected readonly doubled = computed(() => this.count() * 2);        // lazy, memoized
protected readonly pageSize = linkedSignal(() => this.defaultPageSize());  // writable, resets with its source

private readonly table = viewChild.required(ProductTable);  // replaces @ViewChild
private readonly rows = viewChildren(RowComponent);
```

- **Never `@Input()` / `@Output()` decorators in new code.**
- **`computed()` over a getter** for anything derived from signals: a getter
  re-runs on every access — and from a template, on every change-detection cycle
  — whereas `computed()` is lazy and memoized. Converting a getter means
  updating every reference to call it (`value` → `value()`).
- **`linkedSignal()`** when the value must be locally writable *and* reset when
  its source changes. `computed()` when it is read-only.
- **`effect()` is for side effects leaving Angular** — `localStorage`, imperative
  DOM, a third-party chart. Never use it to derive state; that is `computed()`.
- **`toSignal()`** converts an Observable; subscription and cleanup are
  automatic. Use `{ initialValue: … }` for async sources, `{ requireSync: true }`
  for synchronous ones.
- **Query a directive/component by type, not by template-reference string.**
  `viewChild.required(ProductTable)` returns the table, checked at compile time. A
  string ref resolves to whatever the ref points at — the component instance
  when the element hosts a component, the `ElementRef` otherwise — and a plain
  attribute directive is reachable only via `{ read: TheDirective }` or its
  `exportAs`. A generic on a string query (`viewChild<ProductTable>('table')`) makes
  the wrong assumption compile and fail at runtime.

**The one getter worth keeping** reads from *classic* reactive forms
(`FormControl`/`FormGroup`/`FormArray`), whose `.value` is a plain snapshot with
changes flowing through `valueChanges` — a `computed()` over it would cache and
go stale. Signal Forms remove even that exception — see `references/forms.md`
for their status before migrating a form onto them.

## Replacing lifecycle hooks

| Old pattern | Modern replacement |
|---|---|
| `ngOnInit` — fetch data, initialize state | field initializer + `resource()` / `httpResource()` |
| `ngOnChanges` — react to input changes | `input()` signal + `computed()` or `effect()` |
| `ngOnDestroy` — clean up subscriptions | `takeUntilDestroyed()` or `DestroyRef.onDestroy()` |
| `ngAfterViewInit` — access child elements | `viewChild()` / `viewChildren()` |
| `ngAfterViewInit` — DOM work after rendering | `afterNextRender()` once, `afterRenderEffect()` when it follows a signal |
| `ngAfterContentInit` — projected content | `contentChild()` / `contentChildren()` |

```ts
// ✅ modern
export class ProductListComponent {
  private readonly service = inject(ProductService);
  readonly categoryId = input.required<number>();
  protected readonly products = resource({
    params: () => this.categoryId(),
    loader: async ({ params: id }) => await firstValueFrom(this.service.getProducts(id)),
  });
}
```

If a hook is genuinely unavoidable (a third-party library needing imperative
init), declare it as a **plain method** — the framework calls it by name.

## Async work in components

**Never make a lifecycle hook `async`** — Angular ignores the returned Promise.
**Never fire-and-forget a Promise**, in a hook or the constructor; a bare
`someAsync().catch(...)` is error-swallowing racing against rendering.

Prefer, in this order:

1. **`resource({ params, loader })`** for *data loading* tied to the component
   lifecycle, on every supported Angular major. It owns the Promise and
   exposes `value()` / `hasValue()` / `status()` / `error()` / `isLoading()`.
   The loader must be **side-effect free** — it re-runs whenever `params`
   change and on `reload()`. For a direct HTTP read use
   **`httpResource(() => url)`**, which builds the request from signals. Both
   are for reads only — a POST, PUT or DELETE is awaited in a handler.
2. **`computed()`** for data derived from signals; `toSignal()` only to read a
   real stream (*RxJS boundary*).
3. **A route resolver (`ResolveFn`)** so data is ready before activation.
4. **An app-level initializer** for app-wide async startup, or an explicit
   user-triggered handler for a one-shot side effect.

```ts
// a generated client that returns an Observable
protected readonly employee = resource({
  params: () => this.employeeId(),
  loader: async ({ params: id }) => await firstValueFrom(this.client.getEmployee(id)),
});

// a direct call
protected readonly run = httpResource<Run>(() => `/api/runs/${this.runId()}`);
```

- **Never `rxResource()`.** Data loading stays on signals and `async/await`;
  RxJS is for streams (*RxJS boundary*).
- **A superseded load is discarded, not always cancelled.** When `params`
  change, `resource()` ignores the older result, so the screen never shows
  stale data — but a request started with `firstValueFrom` keeps running.
  Where the request itself must stop (a costly search, a typeahead), use
  `httpResource()`, which cancels it, or pass the loader's `abortSignal` to a
  call that accepts one.
- **Reading `value()` after a failed load throws.** Guard with `hasValue()`,
  or branch on `error()` first.
- **Every screen that loads data handles its states**: loading, empty,
  failed with a way to retry (`reload()`), loaded — and out of date, when a
  reload is running over data already shown (`isLoading()` while `hasValue()`):
  keep the old data visible and say it is being refreshed.

## RxJS boundary

`typescript` makes `async/await` the standard async style. This is where that
meets Angular's Observables — and RxJS lives here, not in the language skill,
because deciding when an Observable is the right shape is an Angular question.

- **An Observable that emits once and completes is a Promise wearing a
  costume** — an HTTP call, a one-shot translation lookup, anything
  `firstValueFrom`-compatible. `await firstValueFrom(...)` it.
- **`.subscribe()` is for true streams only**: Subjects, event buses, router
  events, WebSockets — something that emits repeatedly over time. Always pair
  with `takeUntilDestroyed()`.
- Prefer `toSignal()` over `takeUntilDestroyed()` when the value is consumed by a
  template or a `computed()`.
- Never store a subscription solely to `.unsubscribe()` it when `firstValueFrom`
  would do.
- **A request that is superseded is not a reason for RxJS** — a typeahead, a
  list reloaded as its filter changes. A bare `await firstValueFrom(...)` in a
  handler lets an older response land after a newer one; make it a
  `resource()` or `httpResource()` keyed on the signal that changes (*Async
  work in components*), not a `switchMap` pipeline.
- Reaching for an Observable to model a single value is the anti-pattern this
  section exists to stop. A repo that pipes everything through RxJS is **debt,
  not a local convention**: leave existing code unless you are already in it, and
  write new code the standard way.

## Control flow in templates

Use the built-in blocks. `*ngIf`, `*ngFor` and `*ngSwitch` — and their
de-sugared `[ngIf]` / `[ngForOf]` / `[ngSwitch]` forms — are banned in new code.
`*ngTemplateOutlet` becomes the attribute form `[ngTemplateOutlet]`. Use
`ng-container` only as a non-rendering grouping wrapper, not where `@if`/`@for`
would do.

```html
@if (isLoading()) { <app-spinner /> } @else { <app-product-list [products]="products()" /> }

@for (item of items(); track item.id) { <app-item [item]="item" /> }
@empty { <p i18n>No items found.</p> }

@defer (on viewport) { <app-heavy-chart [data]="chartData()" /> }

@let currentStatus = status();
@switch (currentStatus) {
  @case ('open') { <app-open-badge /> }
  @case ('closed') { <app-closed-badge /> }
  @default never;
}
```

End an `@switch` over a closed union with `@default never;` where the installed
version supports it: the compiler then reports a case that is missing. The
check does not work on a signal read or a function call, so capture the value
with `@let` first.

### Choosing a `@for` track expression

`track` is required. Pick in this order, and **never track the object itself**:

1. **A stable domain id** — `track item.id`. Reading it through a form control is
   fine: `track group.controls['productId'].value`.
2. **A unique primitive from the item** — only if genuinely unique; duplicate
   keys throw `NG0955`.
3. **`track $index`** — when items are repeatable primitives or no stable key
   exists.

**Never `track item`.** Object identity is unique but not *stable*: it dies
whenever the array is rebuilt — an HTTP refresh, a `.map()`, a `computed()`
re-derive, a `FormArray` reset — so every row is destroyed and recreated, losing
focus, scroll position and in-flight animations.

**Tier 3 is not free.** `$index` makes keys positional, so a reused row receives
a *different item*. Any component inside that row must reset its per-item state
(timers, buffers, rendered output) when its input changes — an `effect()` on the
input, not only cleanup on destroy.

## Component styling

What goes *into* a stylesheet or a `class` attribute belongs to
`frontend-styling` and the skill of the project's styling technology. What
Angular adds:

- **A new component's stylesheet is in the language the project's stylesheets
  already use** (`frontend-styling` → *The project's stack decides*) — the
  schematics default in `angular.json` normally says which.
- **State is a class binding** — `[class.selected]="isSelected()"`, or `[class]`
  bound to a `computed()` — or an attribute binding (`[attr.aria-expanded]`)
  where the project's styling reads state from attributes. No `[style.x]`,
  `[style.--name]`, `[ngStyle]` or `style="…"`, for a value known only at
  runtime either (`frontend-styling` → *Markup* says what to do then).
- **The host element is styled through a class, never `:host`.** No `:host`,
  `:host()` or `:host-context()` in a component stylesheet. Give the host a
  class — `host: { class: 'order-panel' }` in the decorator — which also
  replaces a wrapper element inside the template.
- **That class is styled where the element is rendered**: in the stylesheet of
  the component whose template contains it, because the host carries that
  parent's encapsulation attribute. A host that no template renders — a
  routed page, a component created dynamically such as a dialog's content —
  is styled through its class in the global styles, the exception
  `frontend-styling` → *Where a style goes* names. A rule for the host class in the component's
  own stylesheet never matches. An ancestor-driven variant is a class the
  parent binds on the element, not a selector reaching up.
- **Encapsulation stays on.** Never `::ng-deep`, `/deep/` or `>>>`.
  `ViewEncapsulation.None` leaks styles globally and needs a written reason.
- **When markup moves to another component, the rules styling it move in the
  same change** — encapsulation makes the rule left behind stop matching
  without any error.

## Forms

Working on a form — typed controls, `patchValue` casts, validation display,
server-side errors, Signal Forms? **Read `references/forms.md`** before writing;
it carries the rules.

## Error handling

- Wrap an awaited API call in `try/catch` **when the failure is something the
  user caused and can act on** — deleting a record that cannot be deleted right
  now. That is the boundary that can recover, because it can tell the user.
- **Do not wrap calls whose failure only a broken client could produce** (an
  undefined enum value, a malformed id) — nothing on screen would change; let
  those reach the global error handler.
- Where the project has a global error interceptor, HTTP failures are handled
  once there. **Do not add a duplicate notification** for them; handle a specific status per feature only
  when the feature genuinely does something different.
- Surface user-facing errors through the project's notification service
  (snackbar/toast/dialog). Reserve `console.error` for background/infrastructure
  failures with no UI.

## i18n

- Every user-facing string is translated. **Never ship a bare literal.**
- **Reuse before adding.** Search for an existing key first; generic labels (OK,
  Yes, No, Cancel, Save) always come from the shared namespace.
- **One key per concept**, no duplication, **no abbreviations**, 4–5 words
  maximum — nest for longer concepts.
- **Always give an explicit `@@` id.** Angular will generate a hash id from the
  source text if you omit one, but that id changes the moment anyone edits the
  wording and cannot be shared between two call sites — so the translation is
  silently orphaned or duplicated.

```ts
$localize`:@@shared.ok:OK`
$localize`:@@employees.employee-list.title:Employees`   // ✅ scoped, kebab-case
$localize`OK`                                            // ❌ auto-id: fragile, unshareable
```

In a template the equivalent is `i18n="@@shared.ok"`. Run the project's
extraction script after adding strings.

## Generated API clients

Import generated types and services through the project's path alias
(`@api`, …), and regenerate rather than editing — see `frontend-foundations` →
*Generated code* for the rule and the project delta below for the command.

## Project delta

Confirm these against the repo before writing:

- Angular major, and with it the version file to load; whether the app is
  zoneless.
- Standalone vs NgModule, and any component that must stay in an NgModule,
  with the verified reason.
- The selector prefix.
- i18n mechanism — `$localize` vs `ngx-translate` — and the extraction script.
- The notification service and the global error interceptor's exact behaviour.
- The codegen tool, its path alias, and its regenerate command.
