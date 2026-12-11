<p align="center"><img src="https://global.media.stux.games/logo.png" height="80" alt="Stux.Games"></p>

# Changelog

All notable changes to GameServerManager are documented here.

This project is in its pre-stable stage and uses [Semantic Versioning](https://semver.org) on `0.x.y`. Its first stable
release will be its first [Date Versioning](https://datevers.ing) release (`vYY.MM.DD`, the UTC release date), and every
release after it will be too.

## v0.1.1 - 2026-12-11

### Changed

- The README's `version` field covers both of the game's versioning stages: its SemVer version (`0.1.0`) while it's
  pre-stable, then the SemVer form of its Date Version (`26.12.11` → `26.12.1100`)

## v0.1.0 - 2026-12-11

The first numbered release, after the server manager had been running unversioned for Flappie Race.

### Added

- The Stux.Games release setup: `test` → `staging` → `main` branches, this changelog, `VERSION.md`,
  `CONTRIBUTING.md` and the `commit.sh`/`commit.bat` release scripts
- Unit tests for picking the supported game versions, run by a new CI workflow on every push and pull request

### Changed

- The README explains the `version` field: the game's Docker image tag, which for Flappie Race is the SemVer form of
  its Date Version (`26.12.11` → `26.12.1100`), and which versions are supported. It also has the Stux.Games logo and
  a Versioning section

### Fixed

- The supported game versions are the newest 5 real version tags on Docker Hub. Branch tags (`latest`, `main`,
  `staging`, `test`) and short tags (`26`, `26.12`) used to fill the 5 places it read, so only one version was
  supported and older clients were wrongly told to update
- A request when Docker Hub lists no versions gets a `503` instead of an error, and the manager checks Docker Hub again
  first. Docker Hub requests time out after 10 seconds

### Removed

- The README's links to the Flappie Race and FlappieRaceBackend repositories, which are private now
