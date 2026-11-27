#!/usr/bin/env bash

# Source this library from Bash. Functions take explicit paths and leave
# dependency selection, project ordering, and compilation to their callers.

plainroot_meson_ninja_tree_ready() {
  [[ -f "$1/meson-private/coredata.dat" && -f "$1/build.ninja" ]]
}

# Print the first incomplete project and return 1. A complete tree prints nothing.
plainroot_meson_first_unconfigured_project() {
  local build_root=$1 project
  shift
  for project in "$@"; do
    if ! plainroot_meson_ninja_tree_ready "$build_root/$project"; then
      printf '%s\n' "$project"
      return 1
    fi
  done
  return 0
}

plainroot_meson_configure() {
  local source_dir=$1 build_dir=$2
  shift 2
  if plainroot_meson_ninja_tree_ready "$build_dir"; then
    meson configure "$build_dir" --clearcache "$@"
  elif [[ -f "$build_dir/meson-private/coredata.dat" ]]; then
    # Coredata can survive the deletion of Ninja's generated files.
    meson setup --reconfigure "$build_dir" "$source_dir" "$@"
  else
    meson setup "$build_dir" "$source_dir" "$@"
  fi
}
