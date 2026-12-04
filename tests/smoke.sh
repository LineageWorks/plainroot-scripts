#!/usr/bin/env bash
set -Eeuo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$root/lib/meson.sh"
scratch="$(mktemp -d)"
trap 'rm -rf -- "$scratch"' EXIT
project="$scratch/fixture source"
build_root="$scratch/builds"
build_dir="$build_root/fixture target"
mkdir -p "$project" "$build_root"
cat > "$project/meson.build" <<'MESON'
project('plainroot-shared-scripts-smoke')
test('case with spaces', find_program('true'))
test('exit status', find_program('false'))
MESON

if incomplete="$(plainroot_meson_first_unconfigured_project "$build_root" "fixture target")"; then
  printf 'error: a missing build tree was accepted\n' >&2
  exit 1
fi
[[ "$incomplete" == "fixture target" ]]
plainroot_meson_configure "$project" "$build_dir"
plainroot_meson_ninja_tree_ready "$build_dir"
[[ -z "$(plainroot_meson_first_unconfigured_project "$build_root" "fixture target")" ]]
meson compile -C "$build_dir"
plainroot_meson_configure "$project" "$build_dir"

runner="$root/bin/meson-tests"
[[ "$("$runner" --list "$build_dir")" == $'case with spaces\nexit status' ]]
"$runner" --list "$build_dir" --json | python3 -c '
import json, sys
tests = json.load(sys.stdin)
assert [case["name"] for case in tests] == ["case with spaces", "exit status"]
assert all(case["suite"] == ["plainroot-shared-scripts-smoke"] for case in tests)
'
"$runner" "$build_dir" 'case with spaces'
if "$runner" "$build_dir" 'exit status' >"$scratch/failed-test.log" 2>&1; then
  printf 'error: a failing Meson test returned success\n' >&2
  exit 1
fi

rm -- "$build_dir/build.ninja"
if "$runner" "$build_dir" 'case with spaces' >"$scratch/missing-build.log" 2>&1; then
  printf 'error: tests ran with an incomplete build tree\n' >&2
  exit 1
fi
[[ ! -e "$build_dir/build.ninja" ]]
plainroot_meson_configure "$project" "$build_dir"
plainroot_meson_ninja_tree_ready "$build_dir"

# Stage twice from outside the artwork source, as Desktop does on refresh.
art_source="$scratch/art source"
art_build="$build_root/art target"
mkdir -p "$art_source"
cat > "$art_source/meson.build" <<'MESON'
project('art-fixture')
install_data('index.theme', install_dir: get_option('datadir') / 'icons' / 'Fixture')
MESON
for option in icon_themes wallpapers branding games development_assets source_artwork plugins streaming; do
  printf "option('%s', type: 'boolean')\n" "$option"
done > "$art_source/meson_options.txt"
touch "$art_source/index.theme"
for prefix in /usr /opt/plainroot; do
  "$root/bin/stage-plainroot-art-icons" "$art_source" "$art_build" "$scratch/stage" "$prefix"
  [[ -f "$scratch/stage$prefix/share/icons/Fixture/index.theme" ]]
done

launcher="$root/bin/run-localized"
export LC_ALL=C LANGUAGE=C PLAINROOT_I18N_LOCALE_DIR="inherited catalogs"
system="$("$launcher" system '' env)"
grep -Fxq 'LC_ALL=C' <<< "$system"
grep -Fxq 'PLAINROOT_I18N_LOCALE_DIR=inherited catalogs' <<< "$system"
selected="$("$launcher" ar "$scratch/local catalogs" env)"
grep -Fxq 'LC_MESSAGES=ar_EG.utf8' <<< "$selected"
grep -Fxq "PLAINROOT_I18N_LOCALE_DIR=$scratch/local catalogs" <<< "$selected"
if grep -Eq '^(LC_ALL|LANGUAGE)=' <<< "$selected"; then
  printf 'error: inherited language override survived explicit locale selection\n' >&2
  exit 1
fi
[[ "$("$launcher" system '' printf '%s' 'argument with spaces')" == 'argument with spaces' ]]
if "$launcher" system '' sh -c 'exit 17'; then
  printf 'error: the child exit status was lost\n' >&2
  exit 1
else
  [[ $? == 17 ]]
fi
