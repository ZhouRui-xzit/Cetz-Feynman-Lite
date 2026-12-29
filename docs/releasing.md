# Local release preparation

The minimum Typst version is 0.15.0. The latest local validation used Typst
0.15.1, CeTZ 0.5.3 and tidy 0.4.3.

1. Run `python3 scripts/check.py` or `./scripts/check.ps1` from the repository root.
2. Run `python scripts/release.py` with Python 3.11 or newer.
3. Read `output/latest-release.txt` for the fresh submission directory.
4. Review the generated `docs/manual.pdf` and `manifest.json` next to the build.

The builder uses an allowlist. It never copies output, phi4-demo, tikz-feynman,
Git metadata, development tests or scripts. Local historical files are retained.
It compiles the manual, rewrites its example imports to the versioned package,
then verifies README and tutorial examples against an isolated runtime-only copy.
Each build has a unique directory and SHA-256 inventory.

Before a public submission, check the package name and version against
`typst/packages`, verify third-party attribution, commit the reviewed release
and create a version tag.
Copy only the generated package directory into
`typst/packages/packages/preview/cetz-feynman-lite/<version>` in your fork, then open a PR.
Do not copy the local build's runtime or consumer directories.

The builder does not fork repositories, commit, push or open a PR.
Published versions should be treated as immutable; use a new version for updates.

Official guidance: [submission](https://github.com/typst/packages/blob/main/docs/README.md),
[manifest](https://github.com/typst/packages/blob/main/docs/manifest.md).
