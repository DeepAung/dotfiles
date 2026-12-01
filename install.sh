#!/bin/bash
set -e

read -p "suggested to set ParallelDownloads in /etc/pacman.conf before. continue? [y/n] " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
	echo "[No]"
	exit 1
fi
echo "[Yes]"

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Install yay
echo "installing yay"
sudo pacman -S --needed git base-devel
if ! command -v yay >/dev/null; then
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si)
  rm -rf "$tmp"
fi

echo "installing packages in pacman"
sudo pacman -S --needed - < "$DOTFILES/corepkglist.txt"

echo "installing packages in yay"
yay -S --needed - < "$DOTFILES/aurpkglist.txt"

echo "installing local pkgbuilds"
for d in ~/.dotfiles/pkgbuilds/*/; do
  (cd "$d" && makepkg -si --needed --noconfirm)
done

echo "installing tmux tpm"
[ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

echo "linking dotfiles"
cd ~/.dotfiles/stow && stow -t ~ */

echo "generating cached shell completions"
mkdir -p ~/.cache/zinit/completions ~/.local/share/bash-completion/completions
if command -v kubectl >/dev/null; then
  kubectl completion zsh > ~/.cache/zinit/completions/_kubectl
  kubectl completion bash > ~/.local/share/bash-completion/completions/kubectl
fi
if command -v railway >/dev/null; then
  railway completion zsh > ~/.cache/zinit/completions/_railway
  railway completion bash > ~/.local/share/bash-completion/completions/railway
fi
if command -v go-task >/dev/null; then
  go-task --completion zsh > ~/.cache/zinit/completions/_task
  go-task --completion bash > ~/.local/share/bash-completion/completions/gotask
fi

echo "enable and start services (NetworkManager, bluetooth, ssdm, docker, kiri)"
sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now ssdm.service
sudo systemctl enable --now docker.service
sudo systemctl enable --now containerd.service
sudo systemctl disable --now postgresql.service

# kiri (pkgbuilds/kiri-lite-local): enables kiri.service and adds $USER to the kiri group.
# Reaches Kiri via: docker context create kiri --docker host=unix:///run/kiri/docker.sock
sudo kiri host-access $USER

echo "create docker group and add it to current user (log out and in to apply)"
getent group docker >/dev/null || sudo groupadd docker
sudo usermod -aG docker $USER

echo "install go packages"
go install github.com/air-verse/air@latest # air
go install github.com/go-jet/jet/v2/cmd/jet@latest # jet
go install github.com/a-h/templ/cmd/templ@latest # templ
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest # grpc
go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
go install github.com/pressly/goose/v3/cmd/goose@latest # goose

echo "install cursor cli"
command -v cursor-agent >/dev/null || curl https://cursor.com/install -fsS | bash

echo "install mermaid cli"
command -v mmdc >/dev/null || sudo npm install -g @mermaid-js/mermaid-cli

echo "install tilt"
command -v tilt >/dev/null || curl -fsSL https://raw.githubusercontent.com/tilt-dev/tilt/master/scripts/install.sh | bash
