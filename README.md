# Enigmatry Claude Code Plugins

Claude Code plugin marketplace by [Enigmatry](https://github.com/enigmatry).

## Plugins

| Plugin | For | Scope |
|---|---|---|
| [`entry-blueprint`](#entry-blueprint) | Projects built on the Enigmatry Entry Blueprint: skills, hooks and MCP servers | Project, shared through the repository |
| [`statusline`](#statusline) | Any developer: a status line with usage and reset times, on by default, `/statusline:off` to turn it off | User, each developer's own choice |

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

### statusline

A status line for Claude Code, on one line and right-aligned to the terminal:

```
⎇ features/BP-1715-review-harness | context (Fable, high): 40% | daily: 12% (in 3+ h) weekly: 30% (on 27/12) | codex (gpt-6.3, xhigh) daily: 42% (in 2 h) weekly: 31% (on 28/12) | v2.1.300
```

| Segment | Shows |
|---|---|
| `⎇ <branch>` | The current git branch, or the short commit hash on a detached HEAD |
| `context (<model>, <effort>): N%` | How full the context window is, with the session's model and effort |
| `daily: N% (…) weekly: N% (…)` | Claude usage in the 5-hour and the 7-day window, each with its reset: `(in 3+ h)`, `(in 40 m)`, or `(on 27/12)` when it is a day or more away |
| `codex (<model>, <effort>) daily: … weekly: …` | The same for the Codex CLI, with its default model. A plan with one monthly window shows `monthly:` |
| `v<version>` | The Claude Code version |

A segment without data is left out: no branch outside a git repository, no
Claude usage until the first reply of a session, no Codex segment on a machine
without the Codex CLI. The Codex figures come from the CLI's own files under
`~/.codex` and are as recent as its last run; nothing is sent anywhere.

#### Install it

The plugin is personal, so install it at user scope and leave it out of a
project's `.claude/settings.json`:

```sh
claude plugin marketplace add enigmatry/claude-plugins
claude plugin install statusline@enigmatry --scope user
```

It needs PowerShell 7.4 or later (`pwsh`) on `PATH`, on Windows, macOS or
Linux, and `git` for the branch segment.

The status line is on by default, and it never takes the place of one you
already have:

| Your `settings.json` | After the next session start |
|---|---|
| has no `statusLine` | The plugin's status line is on. Claude says so in one line, with how to turn it off |
| has another `statusLine` | Yours stays. Claude says once that `/statusline:on` switches to the plugin's |

#### Turn it off or on

Type these in Claude Code:

| Command | What it does |
|---|---|
| `/statusline:off` | Turns the status line off and keeps it off, through later sessions and plugin updates. The `statusLine` you had before comes back; without one, the key is removed. The installed script is deleted |
| `/statusline:on` | Turns it on, also over another status line, which is remembered for `/statusline:off`. Use it too if you pasted an earlier copy of this status line by hand |

Both take effect in the running session, because Claude Code reloads
`settings.json` by itself.

The status line shows from the first session after the install; if you do not
want it, `/statusline:off` in that session is all it takes. Disabling or uninstalling
the plugin does not turn the
status line off, because nothing runs to undo the setting: run
`/statusline:off` first.

#### What it changes on your machine

Claude Code reads `statusLine` from settings, not from a plugin, so a
SessionStart hook sets it up in your Claude Code user folder (`~/.claude`, or
`CLAUDE_CONFIG_DIR`):

| File | Change |
|---|---|
| `enigmatry-statusline.ps1` | The script, copied again whenever it differs from the one the plugin ships. It belongs to the plugin: an edit made there is overwritten when the next session starts |
| `settings.json` | Only the `statusLine` key, as described above. The previous file is saved beside it as `settings.json.bak-<timestamp>`. A file that is not valid JSON is left as it is |
| `enigmatry-statusline.json` | Whether you turned the status line off, and the `statusLine` to put back |
| `enigmatry-statusline.lock` | Empty; held while the plugin changes the files above, so that two sessions do not do it at once |

On a machine with the Codex CLI, the status line also keeps what it last read
in `statusline-rollout-cache.json` and, when it has to fall back to the Codex
logs, `statusline-sqlite-cache.json`, both in `~/.codex`.

The hook runs when a session starts or is resumed, not on `/clear` or a
compaction.

To have your own variant, copy the script under another name and point
`statusLine` at the copy; the plugin then leaves it alone.

#### Updates and removal

With `autoUpdate` on for the marketplace, a new plugin version arrives by
itself and the next session start installs its script. To update on demand:

```sh
claude plugin update statusline@enigmatry
```

To remove it, run `/statusline:off`, then uninstall:

```sh
claude plugin uninstall statusline@enigmatry
```

`enigmatry-statusline.json`, `enigmatry-statusline.lock` and the
`settings.json.bak-<timestamp>` copies stay in the user folder, and the two
cache files in `~/.codex`; delete them if you like.

#### Changing the status line

Edit `plugins/statusline/scripts/statusline-command.ps1` and bump `version` in
`plugins/statusline/.claude-plugin/plugin.json`; without a new version no
machine picks the change up. To render it:

```powershell
'{"workspace":{"current_dir":"."},"context_window":{"used_percentage":40},"model":{"display_name":"Model"},"version":"0"}' |
    pwsh -NoProfile -File plugins/statusline/scripts/statusline-command.ps1
```

It must print one line. `Install-StatusLine.ps1 -ClaudeHome <empty folder>`
runs the session-start hook against a scratch folder in place of `~/.claude`;
add `-Action On` or `-Action Off` for what the two commands do.

## Installation

The `entry-blueprint` plugin, for a project (see [statusline](#install-it) for
the status line):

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
