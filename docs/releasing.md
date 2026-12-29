# Releasing

[Back to the README](../README.md)

Users install with `brew install reidg44/tap/aretheydown`. The formula downloads a prebuilt binary from this repo's GitHub release. You never bump the version by hand.

## Release a new version

1. Push your work to `main`. The `Release` workflow (`.github/workflows/release.yml`) opens or updates a pull request titled `chore: release vX.Y.Z`. It bumps `version` in `Cargo.toml` and `Cargo.lock` and adds the new commits to `CHANGELOG.md`.
2. Merge that pull request. For different wording or a bigger version bump, edit `CHANGELOG.md` or the version in it first.
3. Wait for the workflow. It tags `vX.Y.Z`, builds the archives, publishes the GitHub release, and opens a pull request on [`reidg44/homebrew-tap`](https://github.com/reidg44/homebrew-tap) with the new formula.
4. Approve and merge the tap pull request.
5. On each Mac, run `brew update && brew upgrade aretheydown`.

release-plz picks the version from the commit messages. Before 1.0, a breaking change bumps the minor version and everything else bumps the patch version.

## What a release holds

One archive per target, named `aretheydown-vX.Y.Z-<target>.tar.gz`, plus `SHA256SUMS`:

| Computer                | Target                       |
| ----------------------- | ---------------------------- |
| Mac with Apple silicon  | `aarch64-apple-darwin`       |
| Mac with Intel          | `x86_64-apple-darwin`        |
| Linux, ARM64            | `aarch64-unknown-linux-musl` |
| Linux, x86-64           | `x86_64-unknown-linux-musl`  |

The Mac binaries use only libraries that come with macOS. The Linux binaries are static, so they run on any distribution. They need its root certificates (the `ca-certificates` package, which only minimal containers lack).

Each archive has a build provenance attestation. To check one, run `gh attestation verify <archive> -R reidg44/aretheydown`.

## Change the formula

The formula is generated, so edits made in the tap are overwritten by the next release. Change `packaging/homebrew/render-formula.sh` instead.

To test it, put the four archives of version `X.Y.Z` in one folder and set `DOWNLOAD_BASE` to that folder:

```bash
DOWNLOAD_BASE="file:///path/to/dist" packaging/homebrew/render-formula.sh X.Y.Z /path/to/dist
```

Put the output in a local tap (`brew tap-new --no-git you/local`), then run `brew install` and `brew test` on it.

## Security

- No user gets a release until the formula pull request is approved. The tap's ruleset requires that approval.
- The formula pins the SHA-256 of each archive.
- There is no long-lived token. A GitHub App makes a token for each job that lasts at most an hour and reaches one repo.
- The app's key is a secret of the `release` environment, which only `main` can use. Pull requests can't read it.

## One-time setup

Do these on GitHub as `reidg44`. This repo shares the GitHub App "disk-cleanup release" with [`reidg44/disk-cleanup`](https://github.com/reidg44/disk-cleanup).

1. Add `aretheydown` to the repositories the app is installed on. It needs read and write access to Contents and Pull requests.
2. In this repo, create an environment named `release` and limit its deployment branches to `main`.
3. In that environment, add the secret `RELEASE_APP_PRIVATE_KEY` (the app's private key).
4. Add the repository variable `RELEASE_APP_CLIENT_ID` (the app's client ID).

Recommended: turn on immutable releases, so a published release's tag and files can't change.
