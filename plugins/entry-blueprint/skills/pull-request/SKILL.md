---
name: pull-request
description: Create an Azure DevOps pull request titled after its Jira ticket, using the Squash merge strategy with auto-complete off. Use when the user asks to open, create, publish, or raise a PR, or to send the current branch for review.
---

# Pull Request

Read the project identifiers (Jira project key, Atlassian cloud ID, Azure DevOps org/repo/project, default branch) from the **"Known identifiers"** section of the host project's `CLAUDE.md`. If that section is missing, ask the user for them rather than guessing.

## Create

Create the PR in Azure DevOps from the current branch, targeting the default branch:

- **Title:** `<TICKET-ID> - <Jira ticket title>` (uppercase ticket ID, space-dash-space separator). Fetch the ticket title if it isn't in context — never invent it.
- **Description:** the direct Jira link, then a short summary — one paragraph of a few sentences on what changed and why, for a reviewer who hasn't read the ticket. Not a changelog, not a bullet list, no section headings.
- **Draft:** no, unless the user asks for one. A draft PR runs no build validation until it is published, so a missing validation build on a draft is expected.

The description has two paragraphs, so pass it where a multi-line value survives:

- **ADO MCP** `repo_pull_request_write` `action: "create"` keeps the description intact. It sets no merge strategy; set squash right after with `az repos pr update --id <id> --squash true`.
- **`az repos pr create`** with `--squash true` sets the merge strategy in the same command. Its `--description` goes through `az.cmd` on Windows: from PowerShell a multi-line value keeps only its first line, silently. With a multi-line description, create through the MCP instead.

With `--squash`, `az repos pr create` creates the PR and then updates it in a second request. If the command fails or times out, look for the PR before retrying (`az repos pr list --source-branch <branch> --target-branch <default> --status active`) and finish only the missing steps on it, so no duplicate PR is opened.

## Verify the completion options — do not skip this

A plain create sets neither option the way this workflow needs: Azure DevOps treats an unset merge strategy as no-fast-forward, and an org or project setting can enable auto-complete at creation time without being asked. After creating the PR, **read it back** (`az repos pr show --id <id> --query "{mergeStrategy:completionOptions.mergeStrategy, autoCompleteSetBy:autoCompleteSetBy}"`) and confirm:

- `completionOptions.mergeStrategy` is squash. Compare it case-insensitively: the REST API serializes this enum in camelCase, so a correctly-updated PR reads back as `"squash"`, not the `Squash` spelling used in the portal and the docs. Matching the literal `Squash` reports failure on a PR that is in fact set correctly. The MCP `update` with `mergeStrategy: "Squash"` and `autoComplete: false` stores nothing, so set squash with `az repos pr update --squash true`.
- `autoCompleteSetBy` is `null` — this workflow completes PRs manually after review. If it came back non-null because a project setting queued it, cancel auto-complete with `az repos pr update --id <id> --auto-complete false` and read back again.

Leave the draft state out of every update: returning a published PR to draft resets every reviewer's vote.

If the read-back doesn't show both, report that plainly instead of claiming success.

Confirm the PR URL to the user.
