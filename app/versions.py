"""Which game versions the manager runs, picked from the tag names of the game's Docker image."""

import semantic_version as semver


def supported_versions(tag_names, keep):
    """The newest `keep` tags that are full versions (major.minor.patch), newest first.

    Branch tags (latest, main, staging, test) and the short tags CI adds (26, 26.12) aren't versions, so they're
    skipped instead of using up places. Flappie Race tags its images with the SemVer form of its Date Version
    (26.12.11 -> 26.12.1100, 26.12.11-1 -> 26.12.1101), so they sort in release order: 26.12.1101 > 26.12.1100 > 26.12.11.
    """
    versions = set()
    for name in tag_names:
        try:
            versions.add(semver.Version(name))
        except ValueError:
            continue
    return sorted(versions, reverse=True)[:keep]
