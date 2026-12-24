#!/bin/sh
# Builds the app's page into app/dist/, from where the native side serves it.
set -eu
cd "$(dirname "$0")"
moon build --release --target js page
mkdir -p dist
cp page/static/index.html page/static/page.css dist/
cp _build/js/release/build/desk_app/page/page.js dist/page.js
