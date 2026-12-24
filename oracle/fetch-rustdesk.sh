#!/bin/sh
# Fetches the RustDesk version that the oracle and proto/generate.sh are built from
# into .repos/rustdesk. Does nothing to a clone that is already there.
set -eu
commit=bce0943f6163462ab63eb81922062de2e8664e11
cd "$(dirname "$0")/.."
if [ -e .repos/rustdesk ]; then
  echo ".repos/rustdesk is at $(git -C .repos/rustdesk rev-parse HEAD), expected $commit"
  exit 0
fi
git init -q .repos/rustdesk
cd .repos/rustdesk
git remote add origin https://github.com/rustdesk/rustdesk
git fetch -q --depth 1 origin "$commit"
git checkout -q FETCH_HEAD
git submodule update -q --init --depth 1 libs/hbb_common
