# Project notes — e2e tests, <project name>

Project-specific companion to the shared `entry-blueprint:generating-e2e-tests` skill. The skill is the org standard; everything here is specific to this repo. Fill in only what you can verify in the code or the running app — leave a heading as an open question rather than guessing, and delete headings that don't apply. Never write a credential here: name the variable, not its value.

## Suite

Path of the test project. Whether the suite is read-only on fixtures (fixed seed data or mocked API responses). The document with the run commands and prerequisites. Environments e2e tests may target. Playwright projects and when a spec belongs to which (logged in, logged out, phone), including any list in `playwright.config.*` a new folder must be added to.

## Reuse before you build

- **Fixtures**: name and what it gives.
- **Helpers**: name, file and what it does.
- **Page objects**: only the methods whose name doesn't explain them.
- **Specs to copy**: one per style (logged in, login flow, parameterized).

Keep this list current. When it outgrows the rest of the file, move it to its own file and link it.

## Requirements

Where expected results come from: Jira project key, test-case location, functional documentation. Where each test's source is recorded.

## Selectors

- Test-id attribute, if it isn't `data-testid`. How common test ids are.
- Whether e2e work may add a test id to the app, or a ticket is needed.
- Languages of the UI, and whether the locale is pinned.

## Login and roles

Identity providers, which one is automated, and the page object that holds its ids. Roles, the environment-variable prefix of each, and the fixture that opens it. What must exist in the app for an account to work.

## External services

Each outside service the flows touch (payment, mail, lookup, login provider): whether the browser or the backend calls it, and whether e2e uses a mock, a sandbox or the real test environment.

## Test data

Reserved tenants and seed records, and which of them must never change. How records are created and deleted. Records that can't be deleted, and what a run leaves behind. The sweep that catches leftovers, if there is one, and whether a failed cleanup is only an annotation because of it (the skill's default fails the test).

## App behaviour that trips tests up

Timing, routing, dialogs, live connections and other facts found the hard way.

## Known bugs

Where the list lives, or ticket, affected test and expected behaviour.

## Accepted deviations

Deliberate departures from the skill, each with its reason and where it applies (translated-text locators on a legacy page, method syntax in page objects, `expectX()` members).
