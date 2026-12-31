# ===================================================================
# APPLICATION INITIALIZATIONS
# ===================================================================
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    source /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    source /etc/bash_completion
  fi
fi

# Yazi shell wrapper for CWD synchronization
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		cd -- "$cwd"
	fi
	command rm -f -- "$tmp"
}

command -v fastfetch &>/dev/null && fastfetch -c "$HOME/.config/fastfetch/config.jsonc"

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

command -v zoxide &>/dev/null && eval "$(zoxide init bash)"

# ===================================================================
# PROMPT
# ===================================================================
if command -v oh-my-posh &>/dev/null; then
    export MY_POSH_THEME=my-theme
    eval "$(oh-my-posh init bash --config "$HOME/.config/omp-themes/$MY_POSH_THEME.omp.json")"
fi

if ! command -v nvm &>/dev/null; then
    export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
    if [ -s "$NVM_DIR/nvm.sh" ]; then
        case ":$PATH:" in
            *":$HOME/dotfiles/bash/nvm-bin:"*) ;;
            *) export PATH="$HOME/dotfiles/bash/nvm-bin:$PATH" ;;
        esac

        _load_nvm() {
            unset -f _load_nvm nvm node npm npx corepack
            if declare -F _load_nvm_completion >/dev/null; then
                unset -f _load_nvm_completion
                complete -r nvm
            fi
            source "$HOME/dotfiles/bash/nvm-shim"
            _nvm_enable "$HOME/dotfiles/bash/nvm-bin"
            unset -f _nvm_enable
            if [ -s "$NVM_DIR/bash_completion" ]; then
                \. "$NVM_DIR/bash_completion"
            fi
        }

        nvm() { _load_nvm; nvm "$@"; }
        node() { _load_nvm; node "$@"; }
        npm() { _load_nvm; npm "$@"; }
        npx() { _load_nvm; npx "$@"; }
        corepack() { _load_nvm; corepack "$@"; }

        if [ -s "$NVM_DIR/bash_completion" ]; then
            _load_nvm_completion() {
                _load_nvm
                if declare -F __nvm >/dev/null; then
                    __nvm "$@"
                fi
            }
            complete -o default -F _load_nvm_completion nvm
        fi
    fi
fi
