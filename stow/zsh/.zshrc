# Extra completions (e.g. deno) installed per machine
[ -d ~/.zsh/completions ] && fpath=(~/.zsh/completions $fpath)

# Initialize zinit
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Add plugins
zinit ice depth=1
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-autosuggestions

# Add OMZ plugins
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::kubectx
zinit snippet OMZP::command-not-found
zinit snippet OMZL::git.zsh

# Use OMZ theme
setopt promptsubst
zinit snippet OMZT::gallois

# Machine identity
case "$(hostname)" in
  archlinux)
    export MACHINE_LABEL="personal"
    export MACHINE_COLOR="%F{green}"
    ;;
  thinkpad-06)
    export MACHINE_LABEL="work"
    export MACHINE_COLOR="%F{red}"
    ;;
  *)
    export MACHINE_LABEL="$(hostname)"
    export MACHINE_COLOR="%F{yellow}"
    ;;
esac

PROMPT="${MACHINE_COLOR}[${MACHINE_LABEL}]%f${PROMPT}"

# Show kubectx: "⎈ context " (blue; bold red for prod-like names), hidden when unset.
# Refreshed before every prompt, but kubectl only runs when a kubeconfig file changes.
zmodload -F zsh/stat b:zstat
autoload -Uz add-zsh-hook
_kubectx_seg=""
_kubectx_key=""
_kubectx_precmd() {
  local -a files=( ${(s.:.)KUBECONFIG:-$HOME/.kube/config} )
  local -a mt
  local f key="$KUBECONFIG"
  for f in $files; do
    zstat -A mt +mtime -- $f 2>/dev/null && key+=":$mt"
  done
  [[ "$key" == "$_kubectx_key" ]] && return
  _kubectx_key=$key
  local ctx=$(kubectx_prompt_info)
  if [[ -z "$ctx" ]]; then
    _kubectx_seg=""
  elif [[ "$ctx" == (#i)*(prod|prd)* ]]; then
    _kubectx_seg="%B%F{red}⎈ ${ctx}%f%b "
  else
    _kubectx_seg="%F{blue}⎈ %F{cyan}${ctx}%f "
  fi
}
add-zsh-hook precmd _kubectx_precmd
PROMPT='${_kubectx_seg}'"${PROMPT}"

# Load completions
autoload -Uz compinit
for dump in ~/.zcompdump(N.mh+24); do
  compinit
done
compinit -C
zinit cdreplay -q
compdef _task go-task task
autoload -U history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end

# Key bindings
bindkey -e
bindkey '^p' history-beginning-search-backward-end
bindkey '^n' history-beginning-search-forward-end
bindkey '^[[A' history-beginning-search-backward-end
bindkey '^[[B' history-beginning-search-forward-end
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word

# History
HISTSIZE=100000
SAVEHIST=$HISTSIZE
HISTFILE=~/.zsh_history
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_reduce_blanks

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
eval "$(dircolors)"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select

# fzf < 0.48 (e.g. Ubuntu's) has no --zsh; it then prints nothing here
source <(fzf --zsh 2>/dev/null)
eval "$(zoxide init --cmd cd zsh)"

source ~/.commonrc.sh

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/opt/google-cloud-sdk/path.zsh.inc' ]; then . '/opt/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/opt/google-cloud-sdk/completion.zsh.inc' ]; then . '/opt/google-cloud-sdk/completion.zsh.inc'; fi

# sesh config
function smux() {
  {
    exec </dev/tty
    exec <&1
    local session

    session=$(
      sesh list --icons | fzf --reverse \
        --ansi --border --border-label ' sesh ' --prompt '⚡  ' \
        --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
        --bind 'tab:down,btab:up' \
        --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
        --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
        --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
        --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
        --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
        --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)'
    )
    zle reset-prompt > /dev/null 2>&1 || true
    [[ -z "$session" ]] && return
    sesh connect $session
  }
}

zle     -N             smux
bindkey -M emacs '\es' smux
bindkey -M vicmd '\es' smux
bindkey -M viins '\es' smux

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /usr/bin/terraform terraform

# >>> railway initialize >>>
[ -f "$HOME/.railway/env" ] && source "$HOME/.railway/env"
# <<< railway initialize <<<

# kubectl completion is autoloaded from ~/.cache/zinit/completions/_kubectl (regenerate with: kubectl completion zsh > ~/.cache/zinit/completions/_kubectl)
# railway completion is autoloaded from ~/.cache/zinit/completions/_railway (regenerate with: railway completion zsh > ~/.cache/zinit/completions/_railway)
# go-task completion is autoloaded from ~/.cache/zinit/completions/_task (regenerate with: go-task --completion zsh > ~/.cache/zinit/completions/_task)

# Machine-specific settings (not in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
