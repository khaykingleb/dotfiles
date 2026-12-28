---
name: code-review
description: Performs defect and API-design reviews of code changes, prioritizing API semantics and correctness over tests, documentation, and style. Use when the user asks to review a diff, commit, branch, or pull request, or to check whether review comments were addressed.
---

# Code Review

## Checking out a pull request

For a GitHub PR URL or number, check out the PR locally. The user walks through the review and iterates on the PR in the same tree.

- Use `gh pr view` and `gh pr diff` to retrieve the exact PR. Read its number, title, and base branch. If GitHub access fails, stop and report the access issue.
- Put review worktrees in the `prs` directory one level above the directory that holds the primary checkout. For a primary checkout at `<root>/<group>/<repo>`, use `<root>/prs`.
- Add each worktree from the review clone at `prs/<repo>`. If that clone does not exist, clone the repository there first. Never check out a PR in the review clone itself.
- Name the worktree `<repo>-<number>-<short-slug>`, with three or four words from the PR title as the slug. Find an existing worktree by matching `<repo>-<number>-*`, so a renamed PR keeps its worktree.
- For a new worktree, fetch the review clone, run `git worktree add --detach <path> origin/<base-branch>`, and then run `gh pr checkout <number>` inside the worktree.
- If the worktree already exists, update it to the latest PR head. If it has uncommitted changes or unpushed commits, stop and ask first. Those are the user's edits.
- Work in the worktree, not in another checkout.
- Never remove review worktrees. The user decides when to clean them up.

## Review process

Review the change, not the entire codebase. Establish the intended behavior from the PR, issue, and commits. Inspect every changed production file plus relevant callers, callees, contracts, tests, and history. Compare against the base version to distinguish introduced defects from pre-existing issues. Trace concrete failure paths end-to-end and verify each finding before reporting it.

Before you state a consequence, look for something that already prevents it, including outside the repository, such as storage lifecycle rules, scheduled cleanup, or alerts in the infrastructure repositories.

Review every change through two lenses:

1. Defects: correctness, security, data integrity, compatibility, and failure handling.
2. API design: contracts, field ownership, abstraction boundaries, coupling, naming, presence semantics, compatibility, and rollout behavior.

Prioritize review effort in this order:

1. API semantics: compatibility, contracts, ownership boundaries, and surprising behavior
2. Implementation semantics: correctness, security, concurrency, data integrity, resource handling, and error paths
3. Documentation: inaccurate or missing documentation for changed behavior
4. Tests: meaningful coverage of behavior, failures, and non-obvious edge cases
5. Code style: readability or maintainability issues that automated tooling cannot enforce

Finish with a separate pass over every changed declaration for its type, its name, and missing or inconsistent docs. The search for defects tends to skip these.

For a PR, rely on CI for formatters, linters, type checkers, and the full test suite. Run a focused test only to confirm a suspected defect. For local changes, which have not been through CI, run the formatters, linters, and type checkers that the repository provides.

## API design review

For API, protobuf, schema, and message changes, verify:

- Fields live on the narrowest type that owns them.
- Shared envelopes contain only genuinely cross-cutting data.
- Variant-specific data lives in the relevant command or response.
- Optionality and default-value semantics are intentional.
- Changes remain backward- and forward-compatible.
- Producer/consumer rollout ordering is safe.
- Internal fields are not unintentionally customer-visible.
- Naming communicates each field's meaning and scope.

## Findings

Start the report with this header. Omit the `PR` line for a local review. Keep the `PR` line outside a code block, so the link renders. Put only the `cd` command in the shell block, so the user can copy and run it.

````markdown
PR: [<repo>#<number>](<url>) <title>

```sh
cd <absolute path of the reviewed tree>
```
````

Cite files relative to that tree.

Report both actionable defects and actionable design concerns introduced or exposed by the change. Do not suppress a design concern merely because the current implementation functions correctly. Do not report:

- Purely stylistic preferences
- Pre-existing issues unaffected by the change
- Speculative risks without a concrete failure scenario or design consequence
- Missing tests unless an important behavior or regression is left unverified
- Praise, summaries, or implementation walkthroughs unless requested

### Start with the list

After the header, give only a numbered list of the findings, most important first. Use one line for each, with a label and a short title that states the consequence. Add any verification gaps below the list. If there are no findings, say so plainly.

- `Blocker`: must be fixed before merge.
- `Suggestion`: worth fixing, but does not block the merge.
- `Question`: the answer depends on something the code does not show.
- `Nit`: small improvement to types, naming, or docs.

Then discuss the findings one at a time, in order. Move to the next one when the user has decided to keep, change, or drop the current one. Give the full report at once only when the user asks for it.

### Discuss one finding

Explain it to someone who has not read the code:

1. Start with a scenario in plain words: what someone does, and what goes wrong for them. Name the actual endpoint, function, or job, and explain it the first time it appears.
2. When the change alters existing behavior, show a table with the rows "Before the PR", "After the PR", and "With the fix". Use prose when a table would not make the finding clearer.
3. Say where to look. Separate the lines the PR changed from the older code they affect.
4. Say whether you reproduced it, traced it in the code, or are guessing.
5. Propose a specific fix at the right abstraction level. Show a short diff when that is clearer than words.

### Draft the comment

For a PR, end each finding with a comment the user can paste:

- First fetch the PR head and read the existing comments. Drop a finding that is already fixed. If someone already raised it, draft a reply in that thread.
- Give the file and exact lines, and check that they are in the diff. If the affected code is not in the diff, use the changed lines that cause the problem.
- Write one to three conversational sentences: the problem, then the proposed fix. Start small points with `Nit:` and quick questions with `QQ:`. Leave the table and the longer reasoning in the chat.

### Check an updated PR

When the user asks whether their comments were addressed, first give one line per comment: fixed, partly fixed, answered, or open. Judge by the code, not by replies or resolved threads. Then review the new commits as a fresh change, because a fix can introduce a new defect. List and discuss new findings the same way as in a first review. End with whether you would approve.
