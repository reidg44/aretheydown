# Development

[Back to the README](../README.md)

## Set up a new machine

1. Install Rust (1.88 or newer) and `just`:

   ```bash
   brew install rust just
   ```

2. Install prek and turn on the git hooks. prek downloads betterleaks itself.

   ```bash
   brew install prek
   prek install -f
   ```

3. Optional: copy `.env.example` to `.env` and fill in the values. The public status pages need no credentials.

## Commands

| Command        | What it does |
| -------------- | ------------ |
| `just build`   | Debug build |
| `just release` | Optimized release build |
| `just run`     | Run the app. Options pass through, such as `just run --once --json`. |
| `just test`    | Run all tests |
| `just lint`    | `cargo fmt --check` and clippy, with warnings as errors |
| `just fmt`     | Format the code |
| `just check`   | Lint and test. Run it before you commit. |

CI (`.github/workflows/ci.yml`) runs on every pull request and every push to `main`. It runs `just check`, a Rust 1.88 build, and the prek hooks.

## Release a new version

Merge the open `chore: release vX.Y.Z` pull request, then approve and merge the formula pull request it opens on [`reidg44/homebrew-tap`](https://github.com/reidg44/homebrew-tap). Don't bump `version` by hand. See [Releasing](releasing.md).
