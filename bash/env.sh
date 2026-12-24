# ===================================================================
# EXPORTS
# ===================================================================

# Standard local bin
[[ ":$PATH:" == *":$HOME/.local/bin:"* ]] || export PATH="$PATH:$HOME/.local/bin"

# Cargo
[[ ":$PATH:" == *":$HOME/.cargo/bin:"* ]] || export PATH="$HOME/.cargo/bin:$PATH"

# Go
if [[ -d /usr/local/go/bin && ":$PATH:" != *:/usr/local/go/bin:* ]]; then
    export PATH="$PATH:/usr/local/go/bin"
fi

if command -v batcat &>/dev/null && command -v col &>/dev/null; then
    export MANROFFOPT="-P-c"
    export MANPAGER="sh -c 'col -bx | batcat --language=man --style=header --paging=always'"
fi

# GHCup
[ -f "$HOME/.ghcup/env" ] && source "$HOME/.ghcup/env"

# https://github.com/sushantpadha/shcripts
export SHCRIPTS_DIR="${SHCRIPTS_DIR:-$HOME/shcripts}"

