# Plainroot Scripts

Reusable development scripts for Plainroot projects. The commands take
explicit paths. Just recipes in each project own build order, dependency
resolution, and runtime setup.

| Entry point | Behavior |
| --- | --- |
| `bin/meson-tests --list BUILD_DIR [--json]` | Reads test names and suites from an existing Meson Ninja build. Requires Python 3. |
| `bin/meson-tests BUILD_DIR [TEST ...]` | Runs selected tests or the entire project suite with Meson's `--no-rebuild`. Writes Meson logs under the build tree and returns Meson's exit status. |
| `bin/run-localized LOCALE LOCALE_DIR PROGRAM [ARG ...]` | Runs a command using `system`, `en`, `de`, `ru`, `ar`, `he`, or `it`. Use an empty catalog directory to inherit the environment. |
| `bin/workspace-repos WORKSPACE_ROOT {status\|push}` | Shows repository state or preflights and pushes first-party submodules before the workspace branch. Pass submodule paths after `push` to exclude separately published pins. |
| `bin/update-repos-if-requested WORKSPACE_ROOT` | Updates submodules only when `PLAINROOT_UPDATE_REPOS=1`. |
| `bin/stage-plainroot-art-icons SOURCE_DIR BUILD_DIR DESTDIR PREFIX [BUILD_TYPE]` | Installs only the Plainroot icon themes and their attribution metadata into a staging prefix. |
| `lib/meson.sh` | Provides Ninja build-tree checks and Meson setup or reconfiguration to Bash callers. |

The locale launcher applies catalog and message-locale settings to the child
process. Install the selected system locale before testing translations.

## Use from a Plainroot checkout

Desktop pins this repository at `plainroot-desktop/plainroot-scripts/`. Games
uses a sibling checkout by default. Both accept `PLAINROOT_SCRIPTS_ROOT` when
the shared checkout is elsewhere. Use the
project's existing Just commands to preserve its workspace runtime environment.

```sh
cd plainroot-desktop
just test-list plainroot-core --json
just test-project plainroot-core "C logging API"
just --set locale de run-about
```

For an independent Meson project whose runtime dependencies are already set up,
pass its configured Ninja build directory directly.

```sh
../plainroot-scripts/bin/meson-tests --list ./build --json
../plainroot-scripts/bin/meson-tests ./build 'test name with spaces'
```

## Integrate the Bash helpers

Source `lib/meson.sh` from Bash. The library leaves caller options and variables
unchanged when sourced.

- `plainroot_meson_ninja_tree_ready BUILD_DIR` checks for Meson core data and
  the generated Ninja file.
- `plainroot_meson_first_unconfigured_project BUILD_ROOT PROJECT ...` prints
  the first incomplete project and returns 1, or returns 0 with no output.
- `plainroot_meson_configure SOURCE_DIR BUILD_DIR [MESON_OPTION ...]` configures
  a fresh tree, recreates a missing Ninja file, or refreshes Meson's dependency
  cache in a complete tree. The caller invokes compilation separately.

Run `just test` here to verify the shared contracts against a disposable Ninja
project and child-process environment fixtures.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
