#!/usr/bin/env bash
# install.sh — symlink dotfiles into place, or revert them
# Usage: ./install.sh [--revert] [--dry-run] [--t3-tray]

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
REVERT=false
TRAY_ONLY=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --revert)  REVERT=true ;;
        --t3-tray) TRAY_ONLY=true ;;
        *) echo "Unknown arg: $arg"; exit 1 ;;
    esac
done

# Map: source (relative to DOTFILES_DIR) -> target
declare -A LINKS=(
    [".bashrc"]="$HOME/.bashrc"
    ["git/gitconfig"]="$HOME/.gitconfig"
    ["git/gitconfig.local"]="$HOME/.gitconfig.local"
    ["ssh/config"]="$HOME/.ssh/config"
    ["ssh/config.local"]="$HOME/.ssh/config.local"
    ["tmux/tmux.conf"]="$HOME/.tmux.conf"
    ["config/btop"]="$HOME/.config/btop"
    ["config/cava"]="$HOME/.config/cava"
    ["config/fastfetch"]="$HOME/.config/fastfetch"
    ["config/htop"]="$HOME/.config/htop"
    ["config/i3"]="$HOME/.config/i3"
    ["config/kitty"]="$HOME/.config/kitty"
    ["config/nvim"]="$HOME/.config/nvim"
    ["config/omp-themes"]="$HOME/.config/omp-themes"
    ["config/picom"]="$HOME/.config/picom"
    ["config/yazi"]="$HOME/.config/yazi"
)

log() { echo "[install] $*"; }
dry() { $DRY_RUN && echo "[dry-run] $*" || true; }

link_file() {
    local src="$DOTFILES_DIR/$1"
    local tgt="$2"

    if ! $REVERT; then
        if [[ ! -e "$src" ]]; then
            log "skip (missing source): $src"
            return
        fi

        # Backup existing non-symlink. Never clobber a prior backup: if
        # $tgt.bak is already taken, fall back to a timestamped name.
        if [[ -e "$tgt" && ! -L "$tgt" ]]; then
            local bak="$tgt.bak"
            if [[ -e "$bak" ]]; then
                bak="$tgt.bak.$(date +%Y%m%d%H%M%S)"
            fi
            if $DRY_RUN; then
                dry "backup $tgt -> $bak"
            else
                log "backup $tgt -> $bak"
                mv "$tgt" "$bak"
            fi
        fi

        # Skip if already correct symlink
        if [[ -L "$tgt" && "$(readlink "$tgt")" == "$src" ]]; then
            log "skip (already linked): $tgt"
            return
        fi

        # Remove stale symlink
        if [[ -L "$tgt" ]]; then
            if $DRY_RUN; then dry "remove stale symlink $tgt"
            else rm "$tgt"; fi
        fi

        if $DRY_RUN; then
            dry "ln -s $src -> $tgt"
        else
            mkdir -p "$(dirname "$tgt")"
            ln -s "$src" "$tgt"
            log "linked: $tgt -> $src"
        fi
    else
        # REVERT: remove symlink, restore backup
        if [[ -L "$tgt" && "$(readlink "$tgt")" == "$src" ]]; then
            if $DRY_RUN; then
                dry "remove symlink $tgt"
            else
                rm "$tgt"
                log "removed symlink: $tgt"
            fi
        else
            log "skip (not our symlink): $tgt"
        fi

        if [[ -e "$tgt.bak" ]]; then
            if $DRY_RUN; then
                dry "restore $tgt.bak -> $tgt"
            else
                mv "$tgt.bak" "$tgt"
                log "restored: $tgt"
            fi
        fi
    fi
}

revert_t3_tray() {
    local unit="$1" launcher="$2" autostart="$3" legacy_exec="$4"
    local unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
    local unit_source="$DOTFILES_DIR/tools/t3code-tray/$unit"
    local tray_source="$DOTFILES_DIR/tools/t3code-tray/tray.py"
    local link
    local managed_launcher=false user_manager=false
    local -a unit_links=()
    local -a trash_command=(gio trash)

    if command -v trash-put >/dev/null; then
        trash_command=(trash-put --)
    fi

    for link in "$unit_dir/$unit" "$unit_dir/graphical-session.target.wants/$unit"; do
        if [[ -L "$link" && "$(readlink "$link")" == "$unit_source" ]]; then
            unit_links+=("$link")
        fi
    done
    if [[ -L "$launcher" && "$(readlink "$launcher")" == "$tray_source" ]]; then
        managed_launcher=true
    fi

    if ((${#unit_links[@]})) && systemctl --user show-environment &>/dev/null; then
        user_manager=true
        if $DRY_RUN; then
            dry "systemctl --user stop $unit"
        else
            systemctl --user stop "$unit"
        fi
    fi

    if $managed_launcher; then
        unit_links+=("$launcher")
    fi
    for link in "${unit_links[@]}"; do
        if $DRY_RUN; then
            dry "trash symlink $link"
        else
            "${trash_command[@]}" "$link"
        fi
    done
    if ((${#unit_links[@]})) && [[ -e "$launcher.bak" ]] &&
        { $managed_launcher || [[ ! -e "$launcher" && ! -L "$launcher" ]]; }; then
        if $DRY_RUN; then
            dry "restore $launcher.bak -> $launcher"
        else
            mv -- "$launcher.bak" "$launcher"
        fi
    fi
    if $user_manager; then
        if $DRY_RUN; then
            dry "systemctl --user daemon-reload"
        else
            systemctl --user daemon-reload
        fi
    fi

    if [[ ! -e "$autostart" && ! -L "$autostart" && -f "$autostart.bak" ]] &&
        grep -Fxq "$legacy_exec" "$autostart.bak"; then
        if $DRY_RUN; then
            dry "restore $autostart.bak -> $autostart"
        else
            mv -- "$autostart.bak" "$autostart"
        fi
    fi
}

install_t3_tray() {
    local src="tools/t3code-tray"
    local unit=t3code-tray.service
    local launcher="$HOME/.local/bin/t3code-tray"
    local runtime="${XDG_DATA_HOME:-$HOME/.local/share}/t3code-tray"
    local autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/t3code-tray.desktop"
    local legacy_exec="Exec=$HOME/.local/share/t3code-tray/tray.py"

    if $REVERT; then
        revert_t3_tray "$unit" "$launcher" "$autostart" "$legacy_exec"
        return
    fi

    if [[ ! -f "$DOTFILES_DIR/$src/$unit" ]]; then
        log "T3 tray files are missing. Use a full checkout."
        return 1
    fi
    if ! command -v t3code >/dev/null || ! command -v npm >/dev/null || ! command -v node >/dev/null ||
        ! command -v t3 >/dev/null ||
        ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)' ||
        ! /usr/bin/python3 -c 'import gi; from websockets.legacy.client import connect; gi.require_version("Gtk", "3.0"); gi.require_version("AyatanaAppIndicator3", "0.1")' 2>/dev/null; then
        log "T3 tray dependencies are missing. See $src/README.md."
        return 1
    fi

    if $DRY_RUN; then
        link_file "$src/tray.py" "$launcher"
        dry "install ccusage in $runtime and enable $unit for graphical login"
        return
    fi

    mkdir -p "$runtime"
    if [[ ! -x "$runtime/node_modules/.bin/ccusage" ]] ||
        ! cmp -s "$DOTFILES_DIR/$src/package.json" "$runtime/package.json" ||
        ! cmp -s "$DOTFILES_DIR/$src/package-lock.json" "$runtime/package-lock.json"; then
        install -m 644 "$DOTFILES_DIR/$src/"{package.json,package-lock.json} "$runtime/"
        npm ci --prefix "$runtime" --no-audit --no-fund
    fi
    ln -sfn "$(type -P node)" "$runtime/node"
    link_file "$src/tray.py" "$launcher"
    systemctl --user enable "$DOTFILES_DIR/$src/$unit"
    if systemctl --user is-active --quiet graphical-session.target; then
        systemctl --user restart "$unit"
    fi

    if [[ -f "$autostart" ]] && grep -Fxq "$legacy_exec" "$autostart"; then
        mv --backup=numbered -- "$autostart" "$autostart.bak"
    fi
}

if $TRAY_ONLY; then
    install_t3_tray
else
    for rel in "${!LINKS[@]}"; do
        link_file "$rel" "${LINKS[$rel]}"
    done
fi

if $REVERT; then
    log "revert complete"
else
    log "install complete"
fi
