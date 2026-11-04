export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME="${ZSH_THEME:-robbyrussell}"
plugins+=(git zsh-autosuggestions zsh-syntax-highlighting)
typeset -U plugins
[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"
if command -v eza >/dev/null; then
    alias ls='eza' ll='eza -l' la='eza -a' lla='eza -la' tree='eza --tree'
elif command -v lsd >/dev/null; then
    alias ls='lsd' ll='lsd -l' la='lsd -a' lla='lsd -la' tree='lsd --tree'
fi
command -v fdfind >/dev/null && alias fd='fdfind'
export PATH="$HOME/.local/share/fnm:$PATH"
command -v fnm >/dev/null && eval "$(fnm env --use-on-cd --shell zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
if command -v fzf >/dev/null; then
    if fzf --zsh >/dev/null 2>&1; then
        source <(fzf --zsh)
    else
        for bindings in /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/fzf/key-bindings.zsh /usr/share/fzf/shell/key-bindings.zsh; do
            if [[ -r "$bindings" ]]; then source "$bindings"; break; fi
        done
    fi
fi
command -v fastfetch >/dev/null && fastfetch
true
