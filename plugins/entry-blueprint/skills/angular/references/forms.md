# Angular Forms

Load this when the change builds or edits a form — controls, validation,
server-side errors, or form configuration.

## Controls and binding

- Typed `FormControl<T>` over untyped; it removes most casts. Initialize a static
  readonly control with `{ value: x, disabled: true }`.
- `patchValue()` against a typed model is the classic place Angular's types will
  not line up. Use the double cast `typescript` allows —
  `value as unknown as typeof this.form.value` — never `as any`.
- Bind with `formControlName` / `formArrayName` / `formGroupName`.

## Validation display

Validation display reads form state directly in the template — that is the
sanctioned exception to *no calls in a template* (`frontend-styling`), because
classic form state is not a signal:
`@if (form.controls.field.hasError('required')) { <p class="field-error">…</p> }`.

## Submission

Classic forms; a Signal Form submits as its own section describes.

- Submit through the form's submit event (`(ngSubmit)`), not a click handler on
  the button, so Enter works.
- The submit button stays enabled; an invalid submit marks every control as
  touched (`markAllAsTouched()`), shows the errors and moves focus to the first
  invalid control (`a11y` → *Forms*).
- While the request is in flight, block a second submit and show that it is
  pending; re-enable on success and on failure.
- The save itself is a one-shot call in the handler (`angular` → *RxJS
  boundary*), never an effect.

## Server-side validation

Server-side validation errors are pushed back onto the form, on the control
they belong to, not shown as a toast — use the project's helper for mapping
them, and its form-errors component.

## Organization

- Custom validators live in one shared location, not beside each feature.
- Form configuration (a form library's field config, codegen) belongs in the configuration, not in the
  component.

## Signal Forms

**Signal Forms** (`@angular/forms/signals`) make value and state signals,
removing the classic-forms getter exception described in the main skill. Whether
a form may be started on them is decided by the version file and, for the
kind of app, by `entry-apps.md` or `new-apps.md`; this section is how to
write one. A project on classic forms stays on them; moving a form over is a
change of its own, not a side effect.

```ts
protected readonly model = signal<Login>({ email: '', password: '' });
protected readonly loginForm = form(this.model, path => {
  required(path.email, { message: $localize`:@@login.email-required:Enter your email` });
  email(path.email, { message: $localize`:@@login.email-invalid:Enter a valid email` });
});
```

- **The model is a signal the component owns**; the form is a view of it.
  Bind with `[formField]="loginForm.email"` (import `FormField`), and the
  `<form>` element with `[formRoot]`.
- **Validation lives in the schema function**, not the template: the built-in
  rules (`required`, `email`, `min`, `max`, `minLength`, `maxLength`,
  `pattern`), `validate()` for a custom rule, `valueOf()` to read another
  field for a cross-field rule, `validateHttp()` for a server check. Every
  synchronous rule runs — validation does not stop at the first failure — and
  an async rule runs only once the synchronous ones pass.
- **One schema per form.** Every rule of the form is in the schema function
  passed to `form()`; none is added from a handler or a child component.
- **Read state as signals** in the template: `touched()`, `invalid()`,
  `errors()`, `pending()`. Show an error once the field is touched or the
  form has been submitted, not before. `valid()` is false while an async
  rule is pending.
- **A failed submit moves focus to the first invalid field**, and the submit
  button is never disabled to block invalid input (`a11y` → *Forms*).
- **Wire the submit, `[formRoot]` alone does not**: either give the form its
  action in the options (`form(model, schemaFn, { submission: { action } })`),
  which `[formRoot]` then runs on submit, or call `submit(form, action)` from
  a handler on the native `(submit)` event — there is no `ngSubmit` here. Both mark the fields touched, skip the action while the
  form is invalid, and expose `submitting()` for the pending state. A pending
  async rule does not hold the submit back by default: with
  `submit(form, { action, ignoreValidators: 'none' })` a pending rule makes
  the submit return `false` instead — it does not resume by itself, the user
  submits again once validation has settled. Server-side errors are returned from the action, each naming
  the field it belongs to, and clear when the user edits that field.
