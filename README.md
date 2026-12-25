# Enigmatry Claude Code Plugins

Claude Code plugin marketplace by [Enigmatry](https://github.com/enigmatry).

## Plugins

### entry-blueprint

Skills, workflows, MCP servers, format/build and code-review hooks for .NET 10 + Angular
vertical-slice projects built on the
[Enigmatry Entry Blueprint](https://github.com/enigmatry) starter template.

#### Skills

| Skill | Use for |
|---|---|
| `entry-blueprint:aspnet-rest-apis` | .NET Web API features: MediatR, Autofac, FluentValidation, vertical slices |
| `entry-blueprint:csharp-unit-tests` | C# tests: NUnit 4, Shouldly, FakeItEasy, Verify, builders and code books; integration-test profiles in its references |
| `entry-blueprint:generating-e2e-tests` | Playwright e2e specs, framework-independent: expected results, page objects, API teardown, shared-environment safety, failure triage, review checklist |
| `entry-blueprint:code-comments` | Any file that can hold a comment, build, config and pipeline files included: when a comment is allowed, and where explanation goes instead |
| `entry-blueprint:frontend-foundations` | Every front-end task: naming, code shape, failure handling, security |
| `entry-blueprint:typescript` | Any TypeScript file: naming, type system, async/await, module boundaries |
| `entry-blueprint:angular` | Angular components, services, directives, templates: signals, standalone, `inject()`, data loading, component styling, forms, i18n; reference files per Angular major (21, 22), for Entry apps and for brand-new apps |
| `entry-blueprint:angular-testing` | Unit and component specs on Vitest, incl. migrating a repo off Jest/Jasmine/Karma |
| `entry-blueprint:frontend-styling` | Any template or stylesheet, whatever the stack: staying on the project's stack, semantics, tokens, class naming, selectors; native CSS where the project uses it |
| `entry-blueprint:tailwind` | Projects with Tailwind installed, or a scoped migration to it: utility classes, the theme as token source (Tailwind 4) |
| `entry-blueprint:scss` | Projects on SCSS: scss-foundation, SCSS modules, Stylelint contract, SCSS unit tests; converting a file in a scoped migration |
| `entry-blueprint:angular-material` | Projects on Angular Material and the Entry/Formly components built on it: using and styling it; migrating a component in a scoped migration |
| `entry-blueprint:browser-verification` | Checking a UI change in a real browser: flows, breakpoints, reflow, keyboard, before/after for a migrated screen |
| `entry-blueprint:a11y` | UI components and templates: WCAG 2.2 Level AA |
| `entry-blueprint:frontend-code-review` | Reviewing front-end code (a PR, diff, branch or named files): skill per file type, severity tiers, what not to flag |
| `entry-blueprint:azure-devops-pipelines` | Azure DevOps pipeline YAML |
| `entry-blueprint:code-review-blueprint` | Reviewing changes before declaring work done |
| `entry-blueprint:writing-jira-issues` | Writing or refining a Jira Story or Bug as functional analyst: section contract, acceptance criteria, field conventions, attached full draft |
| `entry-blueprint:jira-branch` | Creating a git branch from a Jira ticket (assigns + transitions the ticket) |
| `entry-blueprint:pull-request` | Creating an Azure DevOps PR with Squash merge, completed manually after review |
| `entry-blueprint:baseline-security-audit` | A Baseline Security audit of the project (19 checks, OWASP Top 10:2025 and ASVS 5.0), optionally creating Jira stories; only when the request names Baseline Security |

The front-end skills are layered so a rule lives in exactly one file:
`frontend-foundations` is the base every code-authoring one points at
(`browser-verification` is a procedure, not a rule set); `typescript` is
deliberately framework-free; `angular` carries the framework delta and
`angular-testing` the spec delta. Styling is layered the same way: `frontend-styling` is technology-neutral,
and each technology — `scss`, `tailwind`, `angular-material` — is described in
exactly one skill that builds on it. **A project stays on the stack it has**:
an Angular Material project builds new features with Angular Material, an SCSS
project writes SCSS, and a project without Tailwind does not get it. Moving to
native elements, native CSS or Tailwind happens only when the user explicitly
asks for it and defines the scope. Comment rules are not front-end only, so they
live in `code-comments`, which the front-end and .NET skills point to. The set
picks a side in two places —
`async/await` over single-value Observables, and **Vitest as the standard
runner** (a repo on Jest/Jasmine/Karma gets migrated, not extended;
`angular-testing/references/migrate-to-vitest.md` carries the API mapping).
Repo-specific facts belong in the host project's `CLAUDE.md`, a thin
per-project skill, or the project notes a skill reads
(`.claude/project-notes/<skill>.md`) — never in these shared skills.

#### Hooks

C# style is not described in a skill: the host project's `.editorconfig` is the
standard and the tooling applies it deterministically.

- **PreToolUse** (`Edit`/`Write` of a `*Fixture.cs` or `*Tests.cs` file): blocks
  test-file edits until `entry-blueprint:csharp-unit-tests` is loaded, so the
  test conventions apply even when Claude doesn't pick the skill up by itself. A
  load counts once the `Skill` tool call succeeds (PostToolUse) or the user runs
  `/csharp-unit-tests` (UserPromptExpansion). Tracked per session, and per
  subagent, since a subagent doesn't inherit the skills its parent loaded. A
  custom agent that writes C# tests needs the `Skill` tool, also when it
  preloads the skill through `skills:`.
- **PostToolUse** (`Edit`/`Write` of a `.cs` file): runs `dotnet format whitespace`
  on that file in folder mode (no project load, fast). If the file changed,
  Claude is told to re-read it before the next edit.
- **Stop**, `dotnet format` gate: when uncommitted `.cs` files exist, runs
  `dotnet restore`, then `dotnet format --severity info` on them (whitespace,
  style, and analyzer fixes, including `suggestion`-level `.editorconfig` rules)
  and then `dotnet build`. Blocks the stop when any step fails, with the errors
  in the reason. The blueprint builds with `TreatWarningsAsErrors`, so a style
  rule at `warning` that has no code fix also blocks here.
- **Stop**, code-review gate: blocks Claude from finishing while uncommitted
  `.cs`/`.ts`/`.html` files exist that haven't been through
  `entry-blueprint:code-review-blueprint`.

Both Stop gates block at most once per batch of changes (loop-guarded via
`stop_hook_active`). The format hooks are no-ops without the .NET SDK on `PATH`
or without an `.editorconfig` / solution at the project root.

> **Windows note:** the hooks run as POSIX `sh` scripts and require Git Bash
> (installed with Git for Windows). Without it the hooks fall back to PowerShell
> and the gates fail open — everything else keeps working, they are just not
> enforced.

##### Choosing which hooks run

`ENIGMATRY_ENABLED_HOOKS` in the `env` block of a project's `.claude/settings.json`
decides which hooks run there:

| Value | Hooks that run |
|---|---|
| not set, or `all` | every hook, including hooks added in later plugin versions |
| `none` | none |
| a list, e.g. `format-on-edit, code-review-gate` | only the named hooks; a hook added in a later plugin version stays off until the project adds it |

A hook is named after its script without `.sh`; separate names with spaces or
commas. A list therefore lets a project keep auto-update on without a new hook
switching itself on:

```json
{
  "env": {
    "ENIGMATRY_ENABLED_HOOKS": "format-on-edit"
  }
}
```

| Name | Hook |
|---|---|
| `require-test-skill` | PreToolUse gate on C# test edits |
| `format-on-edit` | PostToolUse `dotnet format whitespace` |
| `dotnet-format-gate` | Stop `dotnet format` and build gate |
| `code-review-gate` | Stop code-review gate |

Like any `env` entry in a shared settings file, it takes effect once a teammate
trusts the folder. A developer can set their own value in
`.claude/settings.local.json`, which takes precedence over the shared one.

A new hook script must source `hook-enabled.sh` right after reading its input,
as the existing ones do, or this switch cannot turn it off.

#### MCP servers

The plugin ships these MCP servers used by the workflow skills:

- `azure-devops` — [@azure-devops/mcp](https://www.npmjs.com/package/@azure-devops/mcp) for the `enigmatry` organization

#### Project configuration for the workflow skills

`entry-blueprint:jira-branch` and `entry-blueprint:pull-request` read
project-specific identifiers from a **"Known identifiers"** section in the host
project's `CLAUDE.md`. Add one like this:

```markdown
## Known identifiers

- Jira project key: `BP`
- Atlassian cloud ID: `yourcompany.atlassian.net`
- Azure DevOps org/repo: `yourorg/your-repo`
- Azure DevOps project: `Your Project Name`
- Default branch: `master`
```

`entry-blueprint:baseline-security-audit` needs an Atlassian (Jira) MCP server to create
stories and a SonarQube MCP server for its Code Quality check; neither ships with
this plugin. Without them the audit still runs and reports those parts as not
verifiable. It also reads the shared Bicep files from the CICD Azure Infra
repository in Azure DevOps and asks once for the project folder.

`entry-blueprint:csharp-unit-tests` reads repo-specific testing facts (fixture
base classes, builder and code-book locations, clock seams, integration profile,
known legacy) from **`.claude/project-notes/csharp-unit-tests.md`** at the host
repository root. The skill creates it from its bundled
[project-notes template](plugins/entry-blueprint/skills/csharp-unit-tests/references/project-notes.template.md)
the first time it writes tests in a repo that has none (never during a review),
filling in only what it can verify. A project's choices on the skill's
project-selectable points go in that file, never in a copy of the skill. The skill body carries the common
and unit-test rules; integration-test profiles and harness guidance live in its
`references/integration-tests.md`, loaded only when a task touches them.

`entry-blueprint:generating-e2e-tests` does the same for a Playwright suite:
it reads the test-id attribute, existing fixtures and helpers, roles, reserved
test data and accepted deviations from
**`.claude/project-notes/generating-e2e-tests.md`**, created from its bundled
[project-notes template](plugins/entry-blueprint/skills/generating-e2e-tests/references/project-notes.template.md)
the first time it writes tests in a repository. No credential goes in it.

## Installation

```
/plugin marketplace add enigmatry/claude-plugins
/plugin install entry-blueprint@enigmatry
```

The repository is public, so no git credentials are needed to add the
marketplace or to receive updates.

### Team setup

Add to your project's `.claude/settings.json`. Once a teammate trusts the repo,
Claude Code registers the marketplace, enables auto-update for it, and reports
the plugin as not installed together with the install command to run — an
externally sourced plugin is never downloaded without that explicit step:

```json
{
  "extraKnownMarketplaces": {
    "enigmatry": {
      "source": { "source": "github", "repo": "enigmatry/claude-plugins" },
      "autoUpdate": true
    }
  },
  "enabledPlugins": {
    "entry-blueprint@enigmatry": true
  }
}
```

```sh
claude plugin install entry-blueprint@enigmatry --scope project
```

### Updates

With `autoUpdate` set as above, Claude Code refreshes the marketplace and the
installed plugin in the background after startup whenever the plugin's `version`
is bumped, then asks you to run `/reload-plugins`. To update on demand:

```sh
claude plugin update entry-blueprint@enigmatry
```

## License

[MIT](LICENSE)
