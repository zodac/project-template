# project-template

@../ai-sandbox/rules/CLAUDE.md

A fresh project in the [github.com/zodac](https://github.com/zodac) organisation, created from `zodac/project-template`. Nothing is decided
yet: there is no code, language or build. Once there is, replace this paragraph and *Starting out* with what the project is and how to
build, test and lint it.

## Starting out

- Ask what the project is for, and which language and tools it needs, before adding any code.
- Read `ai-sandbox/.claude/CLAUDE.md` as an example of a complete project file, and `ai-sandbox/README.md` for the sandbox's settings. Take
  their style, not their content: they describe ai-sandbox itself.
- Follow what the organisation's other projects already do, rather than inventing a new convention. Only this project is mounted in the
  sandbox, but they are public, so read them on GitHub (or clone one into the temporary directory). Pick the closest:

| Project | Look here for |
| ------- | ------------- |
| [LANCensus](https://github.com/zodac/LANCensus) | Go, SolidJS, PostgreSQL, a Docker image, a lint and test gate, releases |
| [diurnal](https://github.com/zodac/diurnal) | Java, Maven, a web frontend, a Docker image, releases |
| [tracker-profiles](https://github.com/zodac/tracker-profiles) | Java, Maven, Selenium, a Docker image |
| [DiceFive](https://github.com/zodac/DiceFive), [LudoPlus](https://github.com/zodac/LudoPlus) | Android, Kotlin, Gradle |
| [parent-pom](https://github.com/zodac/parent-pom) | The parent of the Maven projects |

- Add the project's toolchains to `ai-sandbox-configuration/Dockerfile`, starting from `ai-sandbox/examples/` (`java-maven` or
  `android-gradle`) if one fits, and its ports and caches to `ai-sandbox-configuration/sandbox.conf`.

## Always

- `ai-sandbox/` and `code-quality-config/` are submodules pinned to a release tag: never edit them here.
- Use the rules in `code-quality-config/` for a new linter, instead of adding a configuration to this project.
- Run `.github/scripts/lint_and_tests.sh` before handing work back. It is the gate that every project shares: it finds out by itself what the
  project has (Go, Java, JavaScript, Python, Dockerfiles, and so on), so a new language needs no new script. `--list` shows its steps.
- What the shared gate doesn't do, such as the project's own tests, goes in `code-quality-config-overrides/`, never in the scripts of
  `.github/scripts/`. `code-quality-config/scripts/README.md` explains how.
- Pin every version (Docker images, packages, GitHub Actions).
- Commit messages are `[Category] message`, on `main`.
- `.github/workflows/monthly_version_update.yml` moves every pinned version once a month (`.github/scripts/update_dependency_versions.sh`,
  shared as well), and pushes the result if the gate passes. Check that it finds each new kind of version that the project pins.
