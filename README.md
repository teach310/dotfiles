# teach's dotfiles
Mac と Linux（Xubuntu）の設定ファイル、ツール群  
リポジトリ名はdotfilesだがdotfileじゃないものも入る。

## Reqiremnt

### Linux (Xubuntu)

Mac では brew で入れているものを apt で入れ、ログインシェルを zsh にする（Ubuntu 26.04 で確認）。入れるものの一覧は `scripts/linux-install.sh` の中に書く。`make setup`（またはツール導入のみの `make install`）から自動で呼ばれる。

## Install

ツール導入とシンボリックリンク作成をまとめて行う（何度実行しても同じ結果になるため、繰り返し実行してよい）。

```
make setup
```

ツール導入だけ行う場合は `make install`、シンボリックリンク作成だけ行う場合は `make link` を使う。

You can confirm what files will link by

```
make dry-link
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
