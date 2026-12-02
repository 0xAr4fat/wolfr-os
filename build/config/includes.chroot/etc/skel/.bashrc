# ~/.bashrc - WOLF 1.0.1 defaults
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

# Monochrome WOLF prompt: white path, silver host
if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
    if [ "$(id -u)" -eq 0 ]; then
        PS1='\[\e[1;37m\]\u\[\e[0;37m\]@\h\[\e[0m\]:\[\e[0;37m\]\w\[\e[0m\]# '
    else
        PS1='\[\e[1;37m\]wolf\[\e[0;37m\]@\h\[\e[0m\]:\[\e[0;37m\]\w\[\e[0m\]\$ '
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

# WOLF system banner on the first interactive terminal of the session
if [ -z "$WOLF_FETCH_SHOWN" ] && [ -t 1 ] && command -v fastfetch >/dev/null 2>&1; then
    export WOLF_FETCH_SHOWN=1
    fastfetch --config /usr/share/wolf/fastfetch.jsonc 2>/dev/null || true
fi