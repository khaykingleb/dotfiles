# Worktrees

- Use an explicit directory name for every new worktree. Never accept a generated or implicit name.
- Put every new worktree in a `<repository>-worktrees` directory beside the primary checkout. Do not repeat the repository name in the worktree's own directory name.
- For ticketed work, name the directory `<ticket-id-lowercase>-<ticket-title-slug>`, for example `infra-worktrees/mosh-3722-deploy-shaping-platform-api-to-qa`. Otherwise, use a short slug of the work, for example `khaykingleb-com-worktrees/redesign`.
- Use the ticket's configured Git branch name when available.
- Before creation, verify that neither the target directory nor branch already exists.
- Create the worktree from the intended, freshly fetched base branch.
