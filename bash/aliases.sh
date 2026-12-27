# ===================================================================
# ALIASES
# ===================================================================
#alias mogo='claude'

if command -v eza &>/dev/null; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --octal-permissions --group-directories-first --git'
else
    alias ls='ls --color=auto'
    alias ll='ls -alF'
fi
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias la='ls -A'
alias l='ls -CF'
alias gs='git status'
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

if ! type -P fd >/dev/null && type -P fdfind >/dev/null; then
    alias fd='fdfind'
fi
alias pbcopy='xclip -selection clipboard'
if ! type -P bat >/dev/null && type -P batcat >/dev/null; then
    alias bat='batcat'
fi

if command -v mdcat &>/dev/null; then
    alias mdless='mdcat --paginate'
fi

alias src='source ~/.bashrc'
alias edrc='nvim ~/.bashrc && source ~/.bashrc'

# print folder sizes
watcher() {
    local dir="${1:-.}"
    du -h --max-depth=1 "$dir" 2>/dev/null | sort -hr
}

# peek into all subfiles of a sysfs object without repeatedly cat'ing
syspeek() {
    local root="${1:?usage: syspeek PATH}"

    find "$root" -mindepth 1 | while read -r p; do
        local rel="${p#$root/}"

        [[ -d "$p" ]] && {
            printf "\n📁 %s/\n" "$rel"
            continue
        }

        [[ ! -f "$p" ]] && continue

        case "$(basename "$p")" in
            config|resource*|rom)
                printf "📄 %s: <binary/omitted>\n" "$rel"
                continue
                ;;
        esac

        printf "📄 %s: " "$rel"

        local first
        first="$(head -n1 "$p" 2>/dev/null | tr '\0' ' ')"

        [[ -z "$first" ]] && {
            echo "<empty>"
            continue
        }

        if sed -n '2q' "$p" | grep -q . 2>/dev/null; then
            printf "%s ...\n" "$first"
        else
            printf "%s\n" "$first"
        fi
    done
}

if command -v trash-put &>/dev/null; then
    alias rm='trash-put'
fi

alias mv='mv -i'

brc="$HOME/.bashrc"

explorer() {
    # If no argument is given, default to current directory (.)
    local target="${1:-.}"
    xdg-open "$target" > /dev/null 2>&1 & disown
}

mann() {
    if command -v batcat &>/dev/null; then
        command man "$@" | batcat -l man --style=header
    else
        command man "$@"
    fi
}

# Open the cool desktop window (config/kitty/cool.sh)
alias cool="$HOME/dotfiles/config/kitty/cool.sh"
