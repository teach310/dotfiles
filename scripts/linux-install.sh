#!/bin/sh
# Linux（Xubuntu）で使うツールを入れて、ログインシェルを zsh にする。Mac の Brewfile にあたる
# 入っているものは apt が飛ばすので、何度実行してもよい
set -eu

# 入れるもの（Ubuntu 26.04 の apt で入る）
packages="
zsh
git
ghostty
starship
fzf
zoxide
direnv
zsh-autosuggestions
zsh-syntax-highlighting
jq
tree
"

if [ "$(uname -s)" != Linux ]; then
  echo "Linux 用のスクリプト: Mac では brew bundle を使う" >&2
  exit 1
fi

sudo apt update
# 一覧を 1 つずつの引数にするため、クォートしない
sudo apt install -y $packages

zsh_path=$(command -v zsh)
if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" = "$zsh_path" ]; then
  echo "ログインシェルはすでに zsh"
else
  sudo chsh -s "$zsh_path" "$(id -un)"
  echo "ログインシェルを zsh にした（ログインし直すと効く）"
fi
