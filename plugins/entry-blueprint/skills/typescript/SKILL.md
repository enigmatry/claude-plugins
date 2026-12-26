---
name: typescript
description: Framework-agnostic TypeScript conventions for codebases on TypeScript 5.x+ compiling to ES2022+ as pure ES modules (a required baseline). Use this when writing or reviewing any .ts file in a project on that baseline, with or without a UI framework. Framework, unit-test and end-to-end rules live in their own skills, which build on this one.
---

# TypeScript

> Read `frontend-foundations` first — it owns naming policy, code shape, file
> organization, failure handling, never-silence-a-signal, security and generated
> code; `code-comments` owns comments. This file carries the TypeScript delta.

**Scope: the language, nothing above it.** Everything here holds in a Node
service, a build script or a plain browser bundle as much as in a framework app.
A rule that only makes sense because of a framework — how a component is
declared, when an Observable is right, which file suffixes the schematics emit —
belongs to that framework's skill, not this one. This file names no framework,
component library or test runner skill: they point here, never the reverse.

Targets **TypeScript 5.x or later** compiling to an **ES2022** baseline. Use
native features; never add polyfills. Pure ES modules only — never emit
`require`, `module.exports`, or CommonJS helpers.

## Casing and sigils

- **PascalCase** for classes, interfaces, enums and type aliases;
  **camelCase** for everything else — **including module-level constants**
  (`defaultPageSize`, not `DEFAULT_PAGE_SIZE`). A framework skill may name an
  exception with its reason.
- **No `I` prefix on interfaces.** Rely on descriptive names.
- **No leading underscore on member names.** Two exceptions, both forced:
  a private backing field for a same-named accessor that carries logic, and an
  unused parameter you are required to declare by an interface or callback
  signature. Never `_` on a name you invent in a method body.

## Files and declarations

`frontend-foundations` already requires kebab-case and one primary declaration
per file. The TypeScript delta:

- **The file is named for the identifier inside it, suffix and all**:
  `TimeProvider` → `time-provider.ts`; `ProductListComponent` →
  `product-list.component.ts`. An identifier with no suffix takes a file with no
  suffix, which is why `routes.ts` is right rather than sloppy.
- **One class per file, one enum per file** — exported or not. A file may also
  declare that class's own input and result types (a request shape and its
  result beside the function that maps between them). **The bound is imports:**
  a class, enum, function or constant that a second file imports gets its own
  file. A type that only accompanies one declaration — its options, its
  result, an alias of a generated type — stays in that declaration's file even
  when it is imported along with it.
- **Which suffixes exist is a framework/tooling question**, not a language one.
  Take the list from the generator's configuration, as the framework's skill
  describes.
- Unit tests are `<subject>.spec.ts` beside `<subject>.ts`. End-to-end specs
  are the named exception: they test flows, not source files, so they follow
  the e2e suite's own layout.

## Type system

- **No `any`, implicit or explicit.** Use `unknown` plus narrowing.
- **Allowed casts — the complete list.** `as const` is a const assertion and
  `satisfies` a check; neither is a cast and neither is restricted. These are the only three named exceptions
  to `frontend-foundations` → *no unchecked `as`*; any other `as` is a finding,
  stated reason or not. Downstream skills reference these — they never broaden
  them.
  1. **The `unknown` double-cast at a library boundary.** When a third-party API
     forces a genuine structural mismatch that no narrowing can bridge:
     `value as unknown as Target`. It is loud, greppable, and confined to that
     boundary.
  2. **The private-member cast in a unit or component spec.** A cast to a
     declared type to reach a private member of the class under test —
     permitted only when the logic is complex enough to warrant direct access
     (the unit-testing skill owns the conditions). An end-to-end spec has no
     class under test and gets nothing from this rule.
  3. **Typing an `any` a library hands you.** Where a library declares a value
     as `any` and the value is the library's own (a component test fixture's
     `nativeElement`), give it the documented type at the point it is read —
     `fixture.nativeElement as HTMLElement` — so nothing downstream is `any`.
     Use the library's typed alternative when it has one. Data from outside
     the program (a parsed JSON body, storage, a message) is not this case: it
     is `unknown` and is validated, per `frontend-foundations`.

  **Never `as any`** in any form, and never reach for a cast to paper over a
  type you could narrow.
- Discriminated unions for state machines and event types.
- Centralize shared contracts; do not duplicate shapes.
- Express intent with utility types — `Readonly`, `Partial`, `Record`,
  `NonNullable`.
- Mark class fields `readonly` when never reassigned after construction —
  injected dependencies, subjects, constants.
- **Check an object, array or function for presence by truthiness** —
  `if (order)`, never `order !== null && order !== undefined` — and read
  through it with `order?.lines`. Its type has no falsy value that means
  anything, so the long form is noise.
- **Compare explicitly only when a falsy value is valid** (`0`, `''`,
  `false`): `!price` would treat a price of `0` as missing. Compare only
  against the nullish members the type has — `!== undefined`, or `!== null`
  for `| null`.

## Class method style

**The project's lint config and existing code decide between arrow-function
properties and plain methods** — follow whichever the project uses. The rest
of this section is for a project on arrow-function properties, where every
class method is declared as a **`readonly` arrow-function property**:

```ts
readonly save = (): void => { ... };
private readonly buildFormModel = (employee: Employee): EmployeeFormModel => { ... };
```

This keeps `this` bound when the member is passed as a callback.

**In such a project, method syntax remains only for:**

- **Members a framework calls by name through an interface** — it looks them up
  on the prototype, so an arrow property is never invoked. (A UI framework's
  lifecycle hooks are the case you will meet most.)
- `constructor` (an ES requirement).
- Getters/setters, `abstract` or overridable members relying on `super`, and
  functions needing an explicit `this` parameter (e.g. chart formatters).

Two consequences worth knowing:

- An arrow-property member is only assigned when its field initializer runs, so
  **declare it before any field initializer that calls it**.
- Arrow properties are **own instance properties, not on the prototype** — so a
  prototype spy (`spyOn(SomeClass.prototype, 'method')`) will not intercept them.
  Spy on the instance instead.

## Async and error handling

**`async/await` is the standard here** — the default for every asynchronous
call, in every project, not a per-repo preference.

- Use `async/await`, never `.then` chains.
- **Never `void` a Promise** to silence `no-floating-promises` — it tells the
  linter the Promise is handled when nothing handles it. The caller neither
  waits for the work nor sees it fail; the rejection stays unhandled and
  is left to the runtime — a global handler, or a terminated process — away
  from the code that could recover.
  Always `await` at the call site.
- **Never an empty catch** — not `catch (_) {}`, not `catch (e) { }`. Catch at
  the boundary that can recover or tell the user; see `frontend-foundations`.
- Route errors through the project's logging/telemetry utility, not bare
  `console.log`.

Where a framework brings its own async primitives — Observables, signals, a
resource loader — the framework skill owns the boundary between them and
`await`.

## Constants and magic numbers

- Name a value whenever the name adds clarity or the value is reused. `0` and
  `1` are the usual carve-out.
- **Time durations go through the project's time abstraction**, never raw
  numeric literals.
- Where a project encapsulates constants as `private static readonly` fields
  rather than module-level `const`, follow it — that split is real between
  repos, so check a neighbour file.

## Module and public-API boundaries

- **Import across a library or feature boundary through its public entry point**,
  never a deep relative path into another module's internals:

```ts
import { createProvider } from '@acme/platform/common';             // ✅
import { createProvider } from '../common/utils/provide-config';    // ❌
```

- **Every symbol a consumer needs is re-exported from the entry point's public
  API file.** A data-contract interface is exported type-only:
  `export type { ProductSummary };`
- In a published package, **removing or renaming an export is a breaking change**
  even if nothing internal uses it.
- Keep transport, domain and presentation layers decoupled behind clear
  interfaces; keep modules single-purpose.

## Project delta

Check these before writing — they legitimately differ between repos:

- **Constant placement** — module-level `const` vs `private static readonly`.
- **File suffixes** — from the framework's generator configuration.
- **Whether the repo publishes packages**, and where its public API files live.
- Which lint rules are CI gates vs warning severity.
