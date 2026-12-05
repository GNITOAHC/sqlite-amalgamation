# sqlite-amalgamation

An automatically updated mirror of the [SQLite amalgamation](https://sqlite.org/amalgamation.html).

## Contents

| File           | Description                                   |
| -------------- | --------------------------------------------- |
| `sqlite3.c`    | The whole SQLite library as one C source file |
| `sqlite3.h`    | Public API header                             |
| `sqlite3ext.h` | Header for loadable extensions                |
| `shell.c`      | Source for the `sqlite3` command-line shell   |
| `VERSION`      | The SQLite version these files come from      |

## How it stays up to date

The [`Update SQLite`](.github/workflows/update.yml) workflow runs every day at 03:00 UTC. It:

1. Reads the latest amalgamation entry from the machine-readable data on <https://sqlite.org/download.html>.
2. If it is newer than `VERSION`, downloads the zip and checks its size and SHA3-256 hash against what sqlite.org lists.
3. Commits the updated sources, creates the tag `vX.Y.Z` (matching SQLite `X.Y.Z`), and publishes a GitHub Release with the official `sqlite-amalgamation-*.zip` attached.

To run it by hand, go to **Actions → Update SQLite → Run workflow**, or run:

```sh
gh workflow run update.yml               # check now
gh workflow run update.yml -f force=true # re-download and re-release the current version
```

If the current `VERSION` has no tag yet (for example, right after the first push), the workflow creates the tag and release on its next run.

GitHub turns off scheduled workflows in public repos after 60 days without activity. When the last commit is older than 50 days, the workflow re-enables itself through the API.

To update locally: `scripts/update.sh` (needs `curl`, `unzip`, `python3`).

## Usage

Pin a version as a git submodule:

```sh
git submodule add https://github.com/<owner>/sqlite-amalgamation third_party/sqlite
git -C third_party/sqlite checkout v3.54.1
```

Or download `sqlite-amalgamation-*.zip` from the [Releases](../../releases) page.

## License

SQLite is in the [public domain](https://sqlite.org/copyright.html).
