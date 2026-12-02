# ~/.bashrc - WOLFR OS defaults
# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# History
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=2000
HISTFILESIZE=5000
shopt -s checkwinsize

# Color prompt with WOLFR accent
if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
    if [ "$(id -u)" -eq 0 ]; then
        PS1='\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]# '
    else
        PS1='\[\e[1;36m\]wolf\[\e[0m\]@\[\e[1;34m\]\h\[\e[0m\]:\[\e[1;32m\]\w\[\e[0m\]\$ '
    fi
else
    PS1='\u@\h:\w\$ '
fi

# Aliases
alias ls='ls --color=auto'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias ip='ip --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

# Load distro aliases if present
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# Fastfetch on first interactive terminal of the session (opt-in via env)
if [ -z "$WOLFR_FETCH_SHOWN" ] && command -v fastfetch >/dev/null 2>&1; then
    export WOLFR_FETCH_SHOWN=1
    fastfetch --config /usr/share/wolfr/fastfetch.jsonc 2>/dev/null || true
fi
