# project-template

<!-- BEGIN TEMPLATE: removed from a new repository by its setup -->
The starting point for a new [zodac](https://github.com/zodac) repository.

## Creating a repository

1. Open <https://github.com/new>, choose `zodac/project-template` as the template, and SHA-256 as the hash algorithm (it can't be
   changed later).
2. Wait for the **Set up new repository** workflow. It moves the submodules to their newest releases, runs a fresh
   `ai-sandbox/sandbox.sh init`, puts the new name in `README.md` and `.claude/CLAUDE.md`, commits that, and removes itself.
   If it did not start by itself, run it from the **Actions** tab.
3. Clone it, with its submodules:

   ```bash
   git clone --recurse-submodules git@github.com:zodac/<name>.git
   ```

The workflow needs the organisation's `GH_INTEGRATION_APP_CLIENT_ID` variable and `APP_PRIVATE_KEY` secret. In a repository that
cannot read them, clone it, run `.github/scripts/setup_new_repository.sh`, then review, commit and push the result.
<!-- END TEMPLATE -->

TODO: what this project is, and who it is for.

## Development

Clone with `--recurse-submodules`, or run `git submodule update --init` in an existing clone.

| Path | Contents |
| ---- | -------- |
| `ai-sandbox/` | The Docker sandbox that Claude Code runs in (submodule) |
| `ai-sandbox-configuration/` | This project's sandbox settings and toolchains |
| `code-quality-config/` | The shared gate, version updater and lint rules (submodule) |
| `code-quality-config-overrides/` | What this project adds to them |
| `.github/scripts/lint_and_tests.sh` | The gate: every lint and test that applies, in Docker |
| `.github/scripts/update_dependency_versions.sh` | Moves every pinned version. Runs monthly |

Start the sandbox with the `Claude Sandbox` run configuration in IntelliJ, or with `ai-sandbox/sandbox.sh`.
