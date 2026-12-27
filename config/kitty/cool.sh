#!/usr/bin/env sh
# Open the `cool` window: a separate kitty window over the desktop, with the
# colorful palette at 0.25 opacity and the layout from sessions/cool.session.
#
# Edit the layout and programs in sessions/cool.session.
# Edit colors in profiles/colorful.conf (read here, passed as -o overrides).
# Run with `cool` (alias in bash/aliases.sh).
set -eu

dir=$(cd "$(dirname "$0")" && pwd)

set --
while read -r key value; do
    case "$key" in
        ''|\#*) continue ;;
    esac
    set -- "$@" -o "$key=$value"
done < "$dir/profiles/colorful.conf"

exec kitty --class cool --title cool \
    --session "$dir/sessions/cool.session" \
    -o background_opacity=0.25 \
    -o inactive_text_alpha=0.5 \
    -o font_size=13 \
    "$@"
