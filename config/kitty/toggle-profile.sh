#!/usr/bin/env sh
# Toggle kitty between the default theme and the colorful, transparent profile.
# Bound to ctrl+shift+y in kitty.conf. It runs in an overlay window so that
# `kitty @` reaches kitty through the tty. The state file records which profile
# is on, tagged with the kitty process id so a restart starts from the default.
set -eu

dir=$(cd "$(dirname "$0")" && pwd)
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/kitty"
state="$state_dir/profile"
mkdir -p "$state_dir"

current=default
if [ -f "$state" ] && [ "$(cut -d' ' -f1 "$state")" = "${KITTY_PID:-}" ]; then
    current=$(cut -d' ' -f2 "$state")
fi

if [ "$current" = colorful ]; then
    kitty @ set-colors --all --configured "$dir/current-theme.conf"
    kitty @ set-background-opacity --all 1.0
    next=default
else
    kitty @ set-colors --all --configured "$dir/profiles/colorful.conf"
    kitty @ set-background-opacity --all 0.25
    next=colorful
fi

echo "${KITTY_PID:-} $next" > "$state"
