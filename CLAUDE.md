# CLAUDE.md

## Commits and pull requests

- Write every commit header and PR title as a Conventional Commits header: `<type>[(scope)][!]: <description>`. Types, scopes and examples are in [CONTRIBUTING.md](CONTRIBUTING.md#commits).
- Check a header with `scripts/check-commit-msg.sh "<header>"` before committing. Don't bypass the hook with `--no-verify`.
- When you open a PR, fill in `.github/pull_request_template.md` section by section. Answer every Privacy line, and delete only the sections that don't apply.
- PRs merge by squash, so the PR title is the commit that lands on `main`.
