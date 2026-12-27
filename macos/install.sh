#!/bin/bash
set -eu
cd "$(dirname "$0")"
./build.sh
app="$HOME/Applications/TailRemote.app"
mkdir -p "$HOME/Applications"
if [[ -e "$app" ]] && [[ "$(defaults read "$app/Contents/Info" CFBundleIdentifier)" != com.reddawn.tailremote ]]; then
    echo "Another app occupies $app." >&2
    exit 1
fi
rsync -a --delete .build/TailRemote.app/ "$app/"
codesign --verify --deep --strict "$app"

cli_target="$app/Contents/MacOS/TailRemote"
# Homebrew's bin directory: /usr/local on Intel, /opt/homebrew on Apple Silicon.
if [[ "$(uname -m)" == "x86_64" ]]; then
    cli_dir=/usr/local/bin
else
    cli_dir=/opt/homebrew/bin
fi
if [[ -d "$cli_dir" && -w "$cli_dir" ]]; then
    ln -sf "$cli_target" "$cli_dir/tailremote"
    printf 'Installed %s (CLI: %s/tailremote)\n' "$app" "$cli_dir"
else
    mkdir -p "$HOME/.local/bin"
    ln -sf "$cli_target" "$HOME/.local/bin/tailremote"
    printf 'Installed %s (CLI: %s/.local/bin/tailremote)\n' "$app" "$HOME"
fi
