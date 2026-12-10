#!/bin/sh
# home/ と locations.tsv に書いたファイルを、ホームディレクトリへシンボリックリンクする
# Mac と Linux で最初から入っている sh だけで動くようにする
set -eu

dry_run=false
case "${1-}" in
  --dry-run) dry_run=true ;;
  '') ;;
  *) echo "usage: $0 [--dry-run]" >&2; exit 1 ;;
esac

# どこから実行してもリポジトリルート基準で動くようにする
cd "$(dirname "$0")/.."
repo=$(pwd -P)

case "$(uname -s)" in
  Darwin) os=macos ;;
  Linux) os=linux ;;
  *) echo "未対応のOS: $(uname -s)" >&2; exit 1 ;;
esac

link() {
  src=$1
  dest=$2
  # 壊れたリンクも -e では偽になるので -L で先に判定する
  if [ -L "$dest" ]; then
    current=$(readlink "$dest")
    if [ "$current" = "$src" ]; then
      echo "Using $dest"
    else
      echo "Skip $dest (別の場所へのリンク: $current)"
    fi
    return
  fi
  if [ -e "$dest" ]; then
    echo "Skip $dest (ファイルが既に存在するためリンクしていない)"
    return
  fi
  if $dry_run; then
    echo "(dry-run) link from: $src to: $dest"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if ln -s "$src" "$dest"; then
    echo "Link $dest"
  else
    echo "Link Failed $dest"
  fi
}

# 末尾が .macos / .linux のファイルは、そのOSのときだけ末尾を外した名前でリンクする
# 例: home/.zprofile.macos -> ~/.zprofile (Macのときだけ)
dest_name() {
  case "$1" in
    *.macos | *.linux)
      [ "${1##*.}" = "$os" ] || return 1
      echo "${1%.*}"
      ;;
    *) echo "$1" ;;
  esac
}

# home以下の場合にはそのままhome以下に移動
find home -type f | LC_ALL=C sort | while IFS= read -r path; do
  name=$(dest_name "${path#home/}") || continue
  link "$repo/$path" "$HOME/$name"
done

# locationsに記載されている場合にはhome以下の指定したパスに移動
# 3列目にOS(macos/linux)があれば、そのOSのときだけ使う。空なら全OS共通
tab=$(printf '\t')
while IFS="$tab" read -r src_dir dest_dir only_os || [ -n "$src_dir" ]; do
  [ -z "$src_dir" ] && continue
  [ -n "$only_os" ] && [ "$only_os" != "$os" ] && continue
  find "$src_dir" -type f | LC_ALL=C sort | while IFS= read -r path; do
    name=$(dest_name "${path#"$src_dir"}") || continue
    link "$repo/$path" "$HOME/$dest_dir$name"
  done
done < locations.tsv

# git の名前とメール。マシンによって変えたいことがあるので、まだ入っていないときだけ入れる
set_git() {
  if git config --global "$1" > /dev/null; then
    echo "Using git $1"
  elif $dry_run; then
    echo "(dry-run) git config --global $1 $2"
  else
    git config --global "$1" "$2" && echo "Set git $1"
  fi
}
set_git user.name teach310
set_git user.email 16421323+teach310@users.noreply.github.com

# git が GitHub に https でつなぐとき、gh のログインを使う（何度実行しても同じ結果になる）
if ! command -v gh > /dev/null; then
  echo "Skip gh auth setup-git (gh が入っていない)"
elif ! gh auth status > /dev/null 2>&1; then
  echo "Skip gh auth setup-git (gh にログインしていない: gh auth login のあとで make install し直す)"
elif $dry_run; then
  echo "(dry-run) gh auth setup-git"
else
  gh auth setup-git && echo "Set gh auth setup-git"
fi

# cdrコマンドの履歴保存先
$dry_run || mkdir -p "$HOME/.cache/shell"
echo 'complete!'
