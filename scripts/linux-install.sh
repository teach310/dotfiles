#!/bin/sh
# Linux（Xubuntu）で使うツールを入れて、ログインシェルを zsh にする。Mac の Brewfile にあたる
# 入っているものは apt が飛ばすので、何度実行してもよい
set -eu

# 入れるもの（Ubuntu 26.04 の apt で入る）
packages="
zsh
git
gh
curl
ghostty
starship
fzf
zoxide
direnv
zsh-autosuggestions
zsh-syntax-highlighting
jq
tree
code
"

if [ "$(uname -s)" != Linux ]; then
  echo "Linux 用のスクリプト: Mac では brew bundle を使う" >&2
  exit 1
fi

# VS Code は Ubuntu の apt に無いので、Microsoft の apt リポジトリを足す
# （snap 版は日本語入力がうまく動かないことがあるので使わない）
if [ ! -f /etc/apt/sources.list.d/vscode.sources ]; then
  # 鍵を取るのに curl を使うので、入っていなければ先に入れる
  command -v curl > /dev/null || sudo apt install -y curl
  curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --dearmor | sudo tee /usr/share/keyrings/microsoft.gpg > /dev/null
  printf '%s\n' \
    'Types: deb' \
    'URIs: https://packages.microsoft.com/repos/code' \
    'Suites: stable' \
    'Components: main' \
    'Architectures: amd64' \
    'Signed-By: /usr/share/keyrings/microsoft.gpg' \
    | sudo tee /etc/apt/sources.list.d/vscode.sources > /dev/null
fi

sudo apt update
# 一覧を 1 つずつの引数にするため、クォートしない
# shellcheck disable=SC2086
sudo apt install -y $packages

zsh_path=$(command -v zsh)
if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" = "$zsh_path" ]; then
  echo "ログインシェルはすでに zsh"
else
  sudo chsh -s "$zsh_path" "$(id -un)"
  echo "ログインシェルを zsh にした（ログインし直すと効く）"
fi
