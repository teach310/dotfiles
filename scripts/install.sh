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
  shift 2
  if [ -x "$HOME/.local/bin/$name" ]; then
    echo "$name はすでに入っている"
    return
  fi

  case "$url" in
    http://*|https://*)
      # POSIX sh には pipefail が無いため、一時ファイルに落として curl の失敗を検知する
      (
        tmp_script=$(mktemp)
        trap 'rm -f "$tmp_script"' EXIT
        if ! curl -fsSL "$url" -o "$tmp_script"; then
          echo "$name のインストーラ取得に失敗した: $url" >&2
          exit 1
        fi
        bash "$tmp_script" "$@"
      )
      ;;
    *)
      # リポジトリ内のインストーラ（scripts/vendor/ など）
      bash "$url" "$@"
      ;;
  esac

  if [ ! -x "$HOME/.local/bin/$name" ]; then
    echo "$name のインストール後に $HOME/.local/bin/$name が見つからない" >&2
    exit 1
  fi
}

install_tool claude https://claude.ai/install.sh
# agy は公式インストーラがシェルプロファイルを編集してしまうため、
# --skip-path を足した取り込み版を使う（scripts/vendor/agy-install.sh 参照）
install_tool agy scripts/vendor/agy-install.sh
