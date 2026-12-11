<p align="center"><img src="https://global.media.stux.games/logo.png" height="80" alt="Stux.Games"></p>

# Contributing to GameServerManager

## Running it locally

You need Python 3.12, [pipenv](https://pipenv.pypa.io) and Docker (the manager starts game servers as containers).

```bash
pipenv install
pipenv run uvicorn app.main:app --reload       # starts the manager on port 8000
pipenv run python -m unittest discover -s tests   # runs the unit tests (CI runs these on every push and pull request)
```

Update dependencies with `./update_deps.sh`, which also regenerates `requirements.txt` for the Docker image.

## Branches and going live

- Work and releases happen on `test`, or on a feature branch merged back into it. The commit scripts refuse to run on
  `staging` or `main`; push a release with `git push origin test --tags`
- `staging` is pre-production. It changes only through a merged pull request from `test`
  (`gh pr create --base staging --head test`)
- `main` is live. It changes only through a merged pull request from `staging`
  (`gh pr create --base main --head staging`)
- Nothing is pushed straight to `staging` or `main`. Pull requests need CI to pass, and Leo merges them
- Every push builds a Docker image tagged with its branch name (`test`, `staging`, `main`), and every release tag
  (`v0.1.0`) builds one tagged with its version (`0.1.0`, `0.1`, `0`)

## Versioning

This project is in its pre-stable stage and uses [Semantic Versioning](https://semver.org) on `0.x.y`. Its first stable
release will be its first [Date Versioning](https://datevers.ing) release (`vYY.MM.DD`, the UTC release date), and
every release after it will be too. There is no `1.0.0`.

## Making a release

1. Add the release to the top of [CHANGELOG.md](CHANGELOG.md), with its sections in this order: Added, Changed, Fixed,
   Removed, Security, Deprecated
2. Bump [VERSION.md](VERSION.md) (just the version, no `v`)
3. Update the README if anything it describes changed
4. Run `./commit.sh` (or `commit.bat` on Windows) on `test`. It commits, and tags the commit `v` + the version
5. `git push origin test --tags`, then open the pull requests above
