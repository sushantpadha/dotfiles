# ===================================================================
# HISTORY SETTINGS
# ===================================================================
export HISTFILE=~/.bash_history
export HISTSIZE=50000
export HISTFILESIZE=50000
HISTCONTROL=erasedups
shopt -s histappend
if [[ "; $(printf '%s; ' "${PROMPT_COMMAND[@]}")" != *"; history -a; history -n;"* ]]; then
    if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == 'declare -a'* ]]; then
        PROMPT_COMMAND=('history -a; history -n' "${PROMPT_COMMAND[@]}")
    else
        PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
    fi
fi
