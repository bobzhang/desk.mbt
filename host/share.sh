#!/bin/sh
# Shares this Mac from the app that host/bundle.sh packs, and shows what it says.
# Type `yes 1`, `no 1` or `quit` here. It ends by itself after half an hour, or
# after as many minutes as SHARE_MINUTES says. Options go to the program.
set -eu
app="$(cd "$(dirname "$0")" && pwd)/dist/Desk Host.app"
[ -d "$app" ] || { echo "Run host/bundle.sh first."; exit 1; }
# Only this user may read it: it holds the password and takes the commands.
folder=$(mktemp -d)
chmod 700 "$folder"
mkfifo "$folder/in"
: > "$folder/out"
# Open for both, so that neither side waits for the other.
exec 3<> "$folder/in"
tail -f "$folder/out" &
tail=$!
open -n -W --stdin "$folder/in" --stdout "$folder/out" --stderr "$folder/out" "$app" --args "$@" &
opened=$!
stop() {
  trap - EXIT INT TERM
  echo quit >&3 || true
  # It tells the viewers first.
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    kill -0 "$opened" 2>/dev/null || break
    sleep 0.3
  done
  kill "$tail" "$typing" "$clock" 2>/dev/null || true
  rm -rf "$folder"
  echo "Sharing has ended."
}
typing= clock=
trap stop EXIT
trap 'exit 1' INT TERM
(sleep $((${SHARE_MINUTES:-30} * 60)); echo quit > "$folder/in") &
clock=$!
# A background job would get no input from the terminal otherwise.
cat <&0 >&3 &
typing=$!
wait "$opened" || true
