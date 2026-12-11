<p align="center"><img src="https://global.media.stux.games/logo.png" height="80" alt="Stux.Games"></p>

# Game Server Manager - Generic Server Managing API

A game server manager which uses Docker to run and manage each server instance, written in Python with the FastAPI framework. 
This allows game clients to request a server to be created using a REST API.

Originally written for Stux.Games' multiplayer game Flappie Race ([stux.games](https://stux.games)), where it runs
alongside [GameServerList](https://github.com/StuxGames/GameServerList).

## API Overview
- `POST /api/manager/request`: request to create a new game server
  - Expects the following JSON fields:
    - `name` (string) - the name of the game server for the server browser
    - `list` (bool) - if the game should appear in the server browser
    - `version` (string) - the game version to run: one of the game's Docker image tags, as a full
      `major.minor.patch` version. While Flappie Race is pre-stable that's its SemVer version as it is (`0.1.0`).
      From its first stable release it uses [Date Versioning](https://datevers.ing), and the tag is the SemVer form of
      its Date Version: `26.12.11` → `26.12.1100`, `26.12.11-1` → `26.12.1101`, which keeps same-day releases in order
      (`26.12.1101` > `26.12.1100` > `26.12.11`)
  - Returns the following JSON if successful:
    - `port` (int) the port the created game server is using, which the game client should connect to
  - Which versions it runs: the newest 5 version tags of the game's Docker image (`stuxgames/flappierace`). Branch tags
    (`latest`, `main`, `staging`, `test`) and the short tags CI adds (`26`, `26.12`) aren't versions and are skipped.
    An older version gets `426 Upgrade Required`, an unknown one `400`, and if Docker Hub lists no versions at all,
    `503 Service Unavailable`

# Tests
The version picking is unit tested: `python -m unittest discover -s tests` (CI runs it on every push and pull request).

# Requirements
The following must be installed and setup to use this repo correctly:
- Docker - For running and managing game servers
- pipenv - For managing Python packages

# Updating Dependencies
Run the `./update_deps.sh` script to update everthing using `pipenv` and generate a new `requirements.txt`
Make sure everything still works and then commit these files if they were updated:
- Pipfile
- Pipfile.lock
- requirements.txt (required for the Dockerfile to simplify installation)

## Versioning

This project is in its pre-stable stage and uses [Semantic Versioning](https://semver.org) on `0.x.y`; its first stable
release will be its first [Date Versioning](https://datevers.ing) release. See [CHANGELOG.md](CHANGELOG.md) for every
release and [CONTRIBUTING.md](CONTRIBUTING.md) for how releases and the `test` → `staging` → `main` branches work.
