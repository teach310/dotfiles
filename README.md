# teach's dotfiles
Mac と Linux（Xubuntu）の設定ファイル、ツール群  
リポジトリ名はdotfilesだがdotfileじゃないものも入る。

## Reqiremnt

### Linux (Xubuntu)

Mac では brew で入れているものを apt で入れ、ログインシェルを zsh にする（Ubuntu 26.04 で確認）。入れるものの一覧は `scripts/linux-install.sh` の中に書く。

```
make linux-install
```

## Install

```
sh scripts/install.sh
```

You can confirm what files will link by

```
sh scripts/install.sh --dry-run
```

## Contents

- zsh
- vscode
 - settings
 - extensions (home/Brewfile.macos で管理)

## Directory
- home -> $HOME（全OS共通）
- other -> locations.tsv（3列目に macos / linux を書くと、そのOSのときだけリンクする。空なら全OS共通）

### OS ごとのファイル

- ファイルまるごと片方の OS 用なら、ファイル名の末尾に `.macos` か `.linux` を付ける。そのOSのときだけ、末尾を外した名前でリンクする（例: `home/.zprofile.macos` -> `~/.zprofile`）。locations.tsv のディレクトリの中のファイルも同じ
- 大部分が共通で違いが数行なら、ファイルは 1 つにしてファイルの中で `$OSTYPE` で分ける
.zshrc の中の OS ごとの違いは `$OSTYPE` で分けている。

## Unlink

manual.

```
# confirm link
$ ls -l ~/.zshrc

# unlink
$ unlink ~/.zshrc
```

## 育て方
https://qiita.com/reireias/items/b33b5c824a56dc89e1f7
