# teach's dotfiles
Mac と Linux（Xubuntu）の設定ファイル、ツール群  
リポジトリ名はdotfilesだがdotfileじゃないものも入る。

## Reqiremnt

- peco

### Linux (Xubuntu)

zsh と、Mac では brew で入れているものを apt で入れる。

```
sudo apt install zsh git peco jq zsh-autosuggestions zsh-syntax-highlighting
chsh -s $(which zsh)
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
 - extensions (home/Brewfile で管理)

## Directory
- home -> $HOME（全OS共通）
- other -> locations.tsv（3列目に mac / linux を書くと、そのOSのときだけリンクする。空なら全OS共通）

home/Brewfile は Mac 専用だが、Linux でもリンクはされる（使わないだけで害はない）。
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
