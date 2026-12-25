#!/bin/sh
# Builds the app and starts it, or with `--test` drives its real window against
# the Rust test machine and leaves pictures in app/_build/window-test. With
# `--test share` it only tries sharing this Mac.
set -eu
cd "$(dirname "$0")/.."

runtime=$(ls -d "$HOME"/.proton/store/*/cef-*/runtime 2>/dev/null | tail -1)
helper=$(ls "$HOME"/.proton/subprocesses/*/0.12.0/cef_process 2>/dev/null | tail -1)
if [ -z "$runtime" ] || [ -z "$helper" ]; then
  echo "Proton 0.12.0's runtime is not installed; see app/README.md" >&2
  exit 1
fi
export PROTON_RUNTIME_ROOT="$runtime" PROTON_SUBPROCESS_PATH="$helper"

built=app/_build/native/debug/build/desk_app
app/build.sh
moon -C app build main --target native
if [ "${1-}" = --test ]; then
  if [ ! -x oracle/target/debug/oracle ]; then
    echo "Build the test machine first; see oracle/README.md" >&2
    exit 1
  fi
  moon -C app build drive --target native
  mkdir -p app/_build/window-test
  exec "$built/drive/drive.exe" "$built/main/main.exe" app/dist app/_build/window-test \
    ${2+"$2"}
fi
exec "$built/main/main.exe" --dist app/dist "$@"
