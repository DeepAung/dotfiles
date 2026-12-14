export EDITOR=nvim
export VISUAL=nvim
export BROWSER=zen-browser
export TMUXIFIER_LAYOUT_PATH="$HOME/.dotfiles/stow/tmuxifier/layouts/"
export ANDROID_HOME=$HOME/Android/Sdk

export PATH="$HOME/.tmux/plugins/tmuxifier/bin:$PATH"
export PATH="$PATH:${$(go env GOBIN):-$(go env GOPATH)/bin}"
export PATH="$PATH:$HOME/.duckdb/cli/latest"
export PATH="$PATH:$HOME/.cargo/bin"
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"
eval "$(tmuxifier init -)"

# lazy-load nvm: put default version's bin on PATH instantly, load full nvm on first `nvm` call
NVM_DIR="$HOME/.nvm"
[ -d "${XDG_CONFIG_HOME:-$HOME/.config}/nvm" ] && NVM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvm"
export NVM_DIR
_nvm_alias=$(cat "$NVM_DIR/alias/default" 2>/dev/null)
case "$_nvm_alias" in
  ""|lts/*) _nvm_bin= ;;
  node|stable) _nvm_bin=$(printf '%s\n' "$NVM_DIR"/versions/node/v*/bin | sort -V | tail -n1) ;;
  *) _nvm_bin=$(printf '%s\n' "$NVM_DIR"/versions/node/v${_nvm_alias#v}*/bin | sort -V | tail -n1) ;;
esac
[ -d "$_nvm_bin" ] && PATH="$_nvm_bin:$PATH"
unset _nvm_alias _nvm_bin
nvm() {
  unset -f nvm
  if [ -s /usr/share/nvm/init-nvm.sh ]; then
    source /usr/share/nvm/init-nvm.sh
  else
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
  fi
  nvm "$@"
}

# enable conda
[ -f /opt/miniconda3/etc/profile.d/conda.sh ] && source /opt/miniconda3/etc/profile.d/conda.sh

alias ls='ls --color=auto'
alias l='ls -lah'
alias tmux='tmux -u'
alias v='nvim'
alias lg='lazygit'
alias k='kubectl'
command -v zeditor >/dev/null && alias zed='zeditor'
alias hypr-change-wallpaper='hyprctl hyprpaper reload ,$(find ~/.dotfiles/wallpapers -type f | fzf)'
alias fs='sudo du -h --max-depth=1 | sort -hr'
alias fsh='fs | head -n 10'
[[ $TERM == xterm-rex ]] && alias lazygit='TERM=xterm-256color lazygit'
alias task='go-task'
export TASK_EXE=go-task

# setup cisco anyconnect
alias vpn='/opt/cisco/anyconnect/bin/vpn'
alias vpnui='/opt/cisco/anyconnect/bin/vpnui'

function kde-change-wallpaper() {
  selected_wallpaper=$(find ~/.dotfiles/wallpapers -type f | fzf)
  if [[ -z "$selected_wallpaper" ]]; then
    echo "No wallpaper selected. Aborting."
    return 1
  fi

  dbus-send --session --dest=org.kde.plasmashell \
    --type=method_call /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    "string:
  var Desktops = desktops();
  for (i = 0; i < Desktops.length; i++) {
      d = Desktops[i];
      d.wallpaperPlugin = \"org.kde.image\";
      d.currentConfigGroup = Array(\"Wallpaper\", \"org.kde.image\", \"General\");
      d.writeConfig(\"Image\", \"${selected_wallpaper}\");
  }"
}

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

function cowsay_random_thing() {
  cowsay_array=($(find /usr/share/cowsay/cows -type f))
  selected_cowsay=${cowsay_array[ $RANDOM % ${#cowsay_array[@]} ]}
  fortune | cowsay -f $selected_cowsay | lolcat
}

function packettracer() {
  local TMPDIR=$(mktemp -d)

  cat > "$TMPDIR/xdg-open" <<'EOF'
#!/bin/bash
unset LD_LIBRARY_PATH
exec /usr/bin/xdg-open "$@"
EOF

  chmod +x "$TMPDIR/xdg-open"

  export XDG_CURRENT_DESKTOP=GNOME
  export XDG_SESSION_DESKTOP=gnome
  export QT_QPA_PLATFORM=xcb
  export QT_QUICK_CONTROLS_STYLE=Basic
  unset KDE_SESSION_VERSION

  PATH="$TMPDIR:$PATH" exec /usr/lib/packettracer/packettracer.AppImage --no-sandbox "$@"
}

# Machine-specific settings (not in git); may set DOTFILES_GREETING
[ -f ~/.commonrc.local.sh ] && . ~/.commonrc.local.sh

eval "${DOTFILES_GREETING:-fastfetch --config arch}"
