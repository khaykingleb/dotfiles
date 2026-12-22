# Git

- Commit messages follow Conventional Commits (enforced by semantic-release): `type(scope): description`. Scope is required; use `scope/ticket` when a ticket number is available. Types: `feat`, `fix`, `refactor`, `test`, `chore`, `docs`, `ci`, `build`, `perf`, `revert`. Breaking changes: `feat!:` or `BREAKING CHANGE:` footer.
- Write PR titles and commit subjects for a reader who never saw the work. Name things by what they are and whose they are, such as "our own KMS key", not by shorthand coined while working, such as "the cluster key".
- Let configured commit hooks run normally. Do not run `pre-commit run --all-files` before every commit. Run focused checks while iterating, and run the full suite only before final PR handoff, when explicitly requested, or when repository policy requires it.
- Never add AI attribution, branding, or co-author trailers to commits or pull requests, including `Co-authored-by` and “Generated with” messages.
- Always create pull requests as drafts. Do not mark them ready for review unless the user explicitly requests it in the current conversation.
- Treat “comment on the PR” as a top-level comment and “comment on lines, entries, or changes” as inline diff comments. Ask which form the user wants when the request is ambiguous.
- Add inline comments only on meaningful decisions or diff hunks. Explain context, rationale, or tradeoffs instead of restating the changed line.
- Put the overall change summary in the PR description or a top-level comment rather than repeating it across inline comments.
