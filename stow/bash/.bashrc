# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# Machine-specific settings (not in git). Read first, also by non-interactive shells.
[ -f ~/.bashrc.local ] && . ~/.bashrc.local

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# fzf < 0.48 (e.g. Ubuntu's) has no --bash; it then prints nothing here
eval "$(fzf --bash 2>/dev/null)"
eval "$(zoxide init --cmd cd bash)"
# kubectl completion is loaded by bash-completion from ~/.local/share/bash-completion/completions/kubectl (regenerate with: kubectl completion bash > ~/.local/share/bash-completion/completions/kubectl)

source ~/.commonrc.sh

complete -C /usr/bin/terraform terraform
