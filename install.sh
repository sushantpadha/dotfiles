#!/usr/bin/env bash
# install.sh — symlink dotfiles into place, or revert them
# Usage: ./install.sh [--revert] [--dry-run]

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
REVERT=false

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --revert)  REVERT=true ;;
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

for rel in "${!LINKS[@]}"; do
    link_file "$rel" "${LINKS[$rel]}"
done

if $REVERT; then
    log "revert complete"
else
    log "install complete"
fi
