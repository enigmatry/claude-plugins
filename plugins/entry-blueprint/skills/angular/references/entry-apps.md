# Entry apps

Load this when `package.json` depends on `@enigmatry/entry-components`. It
is the one place that holds what is specific to apps built on the Entry
packages; the component library and the stylesheet language they use have
skills of their own.

## What stays valid

Moving an Entry app to a newer Angular major does not make it a new app.
What the main skill lists under *Older patterns in existing code* holds
here, and two things on top of it are supported and are not findings:

- generated feature modules, with `standalone: false` where the generated
  output needs it;
- Formly, in generated and in existing hand-written forms.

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
- **A custom form control implements one contract, never two**: a
  `ControlValueAccessor`, or one of the signal-form control interfaces
  (`FormValueControl`, or `FormCheckboxControl` for a checkbox-like one) —
  the one the feature's output expects.

## Hand-written code in an Entry app

- **A form follows the forms already in that app.** Signal Forms only where
  the team has chosen them for the app.
- **The generated API clients return Observables.** They are one-shot calls,
  so the main skill's *Async work in components* and *RxJS boundary* apply
  as written: never subscribe to one.
- **Naming and method style come from the shared ESLint config**
  (`@enigmatry/eslint-config`): the class and file suffixes
  (`ProductListComponent`, `product-list.component.ts`) and the
  arrow-function property for class methods.
- **A lint error on code the Angular update added** (`angular-22.md`) is
  settled in the shared config, not by editing or disabling it file by file.
