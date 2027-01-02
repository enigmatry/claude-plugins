# Angular 21

Load this when `@angular/core` in `package.json` is on major 21. It holds only
what differs from the main skill on this version.

- **Change detection is set explicitly.** Every new component declares
  `changeDetection: ChangeDetectionStrategy.OnPush`; a component without the
  setting is checked eagerly on this version. The exception the main skill
  names — a host of dynamically created children that rely on eager checking
  — leaves the setting out here, and says why.
- **`resource()` and `httpResource()` are used here**, although the framework
  still labels them experimental on 21: they are the house's way of loading
  data on this version too. Where the project's lint config reports
  experimental APIs, the config decides — raise it rather than disabling the
  rule inline.
- **Signal Forms are experimental on 21. Do not start a form on them**; use
  the form style the app already has.
- **Services are `@Injectable({ providedIn: 'root' })`**; `@Service()` does not
  exist yet.
- **Zone or zoneless follows the app, and the bootstrap providers say
  which**: an app that calls `provideZoneChangeDetection()` is a zone app and
  stays one; changing that is a migration of its own. `zone.js` among the
  dependencies proves nothing by itself — zoneless is this version's default
  — and `TestBed` has defaults of its own.
- **Moving to 22 is `ng update`, in a change of its own** — never as part of a
  feature. `angular-22.md` lists what the update leaves behind.
