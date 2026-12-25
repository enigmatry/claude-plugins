# Entry apps

Load this when `package.json` depends on `@enigmatry/entry-components`. It
is the one place that holds what is specific to apps built on the Entry
packages; the component library and the stylesheet language they use have
skills of their own.

## What stays valid

Moving an Entry app to a newer Angular major does not make it a new app.
These are supported, and in existing code they are not review findings:

- generated feature modules, NgModules and `standalone: false` where the
  generated output needs them;
- reactive forms and Formly;
- `zone.js` with `provideZoneChangeDetection()`;
- `@Input()` / `@Output()`, `*ngIf` and class-based interceptors.

New hand-written code uses the modern form the main skill describes.
Existing code changes when someone is already working in it, or in a
migration the user asked for and scoped.

## Generated code

- **Never edit a generated file.** Change the C# code-generation
  configuration and regenerate with the project's command.
- **Find out which output a feature uses before advising on its form.** The
  generator has two: the Formly output (components in a generated NgModule),
  and the signals output (standalone, OnPush components, Angular 22 and
  later; check that the installed generator version offers it).
- **"Signals" there means the components' inputs and outputs.** The signals
  output builds its forms on plain reactive forms. Do not add Signal Forms to
  a generated form.
- **Never move a feature from one output to the other as a side effect.** It
  is a migration, one feature at a time, when the user asks for it.
- **A custom form control is a `FormValueControl` or a
  `ControlValueAccessor`, never both** — pick the one the feature's output
  expects.

## Hand-written code in an Entry app

- **A form follows the forms already in that app.** Signal Forms only where
  the team has chosen them for the app.
- **The generated API clients return Observables.** A read is
  `resource()` with `await firstValueFrom(client.call(...))` in the loader; a
  write is awaited the same way in its handler. Never subscribe to one.
- **Naming and method style come from the shared ESLint config**
  (`@enigmatry/eslint-config`): the class and file suffixes
  (`ProductListComponent`, `product-list.component.ts`) and the
  arrow-function property for class methods.
- **A lint error on code the Angular update added** (`angular-22.md`) is
  settled in the shared config, not by editing or disabling it file by file.
