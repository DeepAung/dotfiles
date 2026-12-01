#!/bin/bash
cd "$(dirname "$0")"

pacman -Qqen > corepkglist.txt
# exclude packages built from local pkgbuilds/ (installed by install.sh, not AUR)
pacman -Qqem | grep -vxF -f <(ls pkgbuilds) > aurpkglist.txt
