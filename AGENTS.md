# Repository rules

## Git

`main` ← `dev` ← work branches.

- Branch from an up-to-date `dev` and open the pull request into `dev`.
- Never push to `main`. Releases are pull requests from `dev` to `main`, merged with a merge commit.
- CI runs only for pull requests into `main` and pushes to `release/**`. Run `./scripts/check.sh` before merging into `dev`.
- The pre-push hook runs `scripts/check.sh`. Do not skip it with `--no-verify` unless the owner asks.
- Commits follow Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`).
- The CI job is named `check`. The ruleset on `main` requires that name, so rename both together.
