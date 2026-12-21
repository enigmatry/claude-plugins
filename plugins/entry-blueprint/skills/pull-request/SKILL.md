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
- **Draft:** no, unless the user asks for one. A draft PR doesn't trigger build validation automatically until it is published, so a missing validation build on a draft is expected.

Before creating, and before retrying a create that failed or timed out, look for an active PR from the branch: `az repos pr list --org <org> --project "<project>" --repository <repo> --source-branch <branch> --target-branch <default> --status active --query "[].pullRequestId"`. A create can succeed on the server while the call reports an error. If a PR exists, finish only the missing steps on it, so no duplicate PR is opened.

Create it with the ADO MCP `repo_pull_request_write` `action: "create"`, which keeps the two-paragraph description intact. Keep the description out of `az repos pr create --description`: `az.cmd` passes it through cmd.exe, and from PowerShell a multi-line value keeps only its first line, silently.

Then set the merge strategy: `az repos pr update --id <id> --org <org> --squash true`. The command writes the deprecated `squashMerge` flag and the server stores `mergeStrategy: "squash"` from it. The MCP can't do this step: its `update` with `mergeStrategy: "Squash"` and `autoComplete: false` stores no merge strategy.

## Verify the completion options — do not skip this

A plain create sets neither option the way this workflow needs: Azure DevOps treats an unset merge strategy as no-fast-forward, and an org or project setting can enable auto-complete at creation time without being asked. After setting squash, **read the PR back** (`az repos pr show --id <id> --org <org> --query "{isDraft:isDraft, mergeStrategy:completionOptions.mergeStrategy, autoCompleteSetBy:autoCompleteSetBy, description:description}"`) and confirm:

- `completionOptions.mergeStrategy` is squash. Compare it case-insensitively: the REST API serializes this enum in camelCase, so a correctly-updated PR reads back as `"squash"`, not the `Squash` spelling used in the portal and the docs. Matching the literal `Squash` reports failure on a PR that is in fact set correctly.
- `autoCompleteSetBy` is `null` — this workflow completes PRs manually after review. If it came back non-null because a project setting queued it, cancel auto-complete with `az repos pr update --id <id> --org <org> --auto-complete false` and read back again.
- `description` holds both the Jira link and the summary paragraph. A lost summary is the silent failure; `az` output may drop non-ASCII characters such as `→`, so judge the paragraphs, not each character.
- `isDraft` is what the user asked for.

Leave the draft state out of every update: returning a published PR to draft resets every reviewer's vote.

If the read-back doesn't show all of these, report that plainly instead of claiming success.

Confirm the PR URL to the user.
