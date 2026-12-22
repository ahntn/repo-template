# repo-template

GitHub setup for new repositories. Language-neutral.

## Use it

```bash
gh repo create my-project --template ahntn/repo-template --private --clone
```

```bash
cd my-project && ./scripts/bootstrap.sh
```

Needs the [GitHub CLI](https://cli.github.com/), signed in.

## Then

- Put your checks in `scripts/check.sh`.
- Add language setup to `.github/workflows/ci.yml`.
- Add your package manager to `.github/dependabot.yml`.
- Replace this README.

## What is in it

| Path | Purpose |
|---|---|
| `.github/workflows/ci.yml` | Runs `check.sh` for pull requests into `main` and `release/**` pushes |
| `.github/workflows/delete-merged-branch.yml` | Deletes merged work branches, keeps `main` and `dev` |
| `.github/dependabot.yml` | Monthly Actions updates into `dev` |
| `.githooks/pre-push` | Runs `check.sh` before each push |
| `scripts/bootstrap.sh` | Merge settings, `dev` branch, hook, `main` ruleset |

GitHub does not allow rulesets on private repositories on the free plan; `bootstrap.sh` then skips that step.
