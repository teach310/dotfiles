#!/bin/sh
# OS ごとのパッケージと、公式インストーラで入れるツールを導入する
# 入っているものは飛ばすので、何度実行してもよい
set -eu

# どこから実行してもリポジトリルート基準で動くようにする
cd "$(dirname "$0")/.."

case "$(uname -s)" in
  Darwin)
    # 入っているものは brew が飛ばすので冪等
    brew bundle --file=home/Brewfile.macos
    ;;
  Linux)
    # 入っているものは apt が飛ばすので冪等
    sh scripts/linux-install.sh
    ;;
  *)
    echo "未対応のOS: $(uname -s)" >&2
    exit 1
    ;;
esac

# Mac / Linux 共通で、公式インストーラで入れるもの
# 自動更新させたいものは brew / apt ではなくここに入れる
# 入っているものは飛ばすので、何度実行してもよい
install_tool() {
  name=$1
  url=$2
  if [ -x "$HOME/.local/bin/$name" ]; then
    echo "$name はすでに入っている"
  else
    curl -fsSL "$url" | bash
  fi
}

install_tool claude https://claude.ai/install.sh
install_tool agy https://antigravity.google/cli/install.sh
