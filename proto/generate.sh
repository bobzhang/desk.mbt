#!/bin/sh
# Regenerates message.mbt and rendezvous.mbt from RustDesk's .proto files.
# Needs protoc and the RustDesk clone in .repos/rustdesk.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
libs=$root/.repos/rustdesk/libs
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
(cd vendor/protoc-gen-mbt && moon build --release --target native cli)
protoc --plugin=protoc-gen-mbt="$(find vendor/protoc-gen-mbt/_build/native/release -name protoc-gen-mbt.exe)" \
  -I "$libs/base/protos" -I "$libs/hbb_common/protos" \
  --mbt_out="$out" --mbt_opt=project_name=gen,json=false,async=false \
  message.proto rendezvous.proto
find "$out" -name moon.pkg -exec cat {} +
cp "$(find "$out" -name message.mbt)" "$(find "$out" -name rendezvous.mbt)" proto/
cp vendor/protoc-gen-mbt/lib/*.mbt vendor/protoc-gen-mbt/lib/moon.pkg protobuf/
moon fmt proto
