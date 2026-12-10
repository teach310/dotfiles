# Homebrew (Apple Silicon: /opt/homebrew, Intel: /usr/local)
if ! type brew > /dev/null 2>&1; then
  for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$brew_bin" ] && eval "$($brew_bin shellenv)" && break
  done
  unset brew_bin
fi
# brew --prefixは遅いので一度だけ呼ぶ
type brew > /dev/null 2>&1 && BREW_PREFIX=$(brew --prefix)

# show git branch
# gitに同梱されているgit-prompt.shを使う(Mac: brewのgit, Linux: aptのgit)
if [ -n "$BREW_PREFIX" ] && [ -f "$BREW_PREFIX/etc/bash_completion.d/git-prompt.sh" ]; then
  source "$BREW_PREFIX/etc/bash_completion.d/git-prompt.sh"
elif [ -f /usr/lib/git-core/git-sh-prompt ]; then
  source /usr/lib/git-core/git-sh-prompt
else
  # 見つからない場合もプロンプトがエラーにならないようにする
  function __git_ps1() { }
fi

# PROMPTの中の変数を展開するためのオプション
setopt PROMPT_SUBST

# -----------------------------
# Prompt
# -----------------------------
# %c    カレントディレクトリ(相対パス)
# %F{色指定}変えたい部分%f
PROMPT='%F{yellow}%c%f%F{green}$(__git_ps1 "(%s)")%f$ '

# Path
export PATH=~/google-cloud-sdk/bin:$PATH
type rbenv > /dev/null 2>&1 && eval "$(rbenv init -)"

# alias
alias ctree='tree -I "\.DS_Store|\.git|node_modules"'
# Linuxにはtacがあり、tail -rは使えない
[[ "$OSTYPE" == darwin* ]] && alias tac='tail -r'
alias distinct='awk '\''!a[$0]++'\'
# ESP-IDF を有効にする。python3 の版が上がっても、インストール時の Python 環境を使わせる
alias get_idf='export IDF_PYTHON_ENV_PATH=$HOME/.espressif/python_env/idf6.0_py3.12_env; . $HOME/esp/esp-idf/export.sh'
# シェル起動を遅くしないよう、最初に idf.py を打ったときに get_idf する
function idf.py() {
  unfunction idf.py
  get_idf > /dev/null || return
  idf.py "$@"
}

# cdr, add-zsh-hook を有効にする
autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
add-zsh-hook chpwd chpwd_recent_dirs

# cdr の設定
zstyle ':completion:*' recent-dirs-insert both
zstyle ':chpwd:*' recent-dirs-max 500
zstyle ':chpwd:*' recent-dirs-default true
zstyle ':chpwd:*' recent-dirs-file "$HOME/.cache/shell/chpwd-recent-dirs"
zstyle ':chpwd:*' recent-dirs-pushd true

# peco
# search a destination from cdr list
function peco-get-destination-from-cdr() {
  cdr -l | \
  sed -e 's/^[[:digit:]]*[[:blank:]]*//' | \
  peco --query "$LBUFFER"
}


### 過去に移動したことのあるディレクトリを選択。ctrl-uにバインド
function peco-cdr() {
  local destination="$(peco-get-destination-from-cdr)"
  if [ -n "$destination" ]; then
    BUFFER="cd $destination"
    zle accept-line
  else
    zle reset-prompt
  fi
}
zle -N peco-cdr
bindkey '^u' peco-cdr

function peco-select-history() {
    BUFFER=`history -n 1 | tac | distinct | peco`
    CURSOR=${#BUFFER}
    zle reset-prompt
}

zle -N peco-select-history
bindkey '^r' peco-select-history

#pecoでkill
function peco-pkill() {
  for pid in `ps aux | peco | awk '{ print $2 }'`
  do
    kill $pid
    echo "Killed ${pid}"
  done
}
alias pk="peco-pkill"

# m で make helpを選択実行
function makefile-select-and-run() {
  [ ! -e Makefile ] && echo "NotFound Makefile" && return
  KEY=$(make help | peco | awk '{print $1}')
  [ -n "$KEY" ] && make $KEY
}
alias m=makefile-select-and-run

if type gh > /dev/null 2>&1; then
  function gh-pr-list-peco() {
    PR_URL=$(gh pr list --json number,title,url | jq -r '.[] | [.number, .title, .url] | @tsv' | peco | awk -F'\t' '{print $3}')
    if [ -n "$PR_URL" ]; then
      [[ "$OSTYPE" == darwin* ]] && open "$PR_URL" || xdg-open "$PR_URL"
    fi
  }
  alias prlw=gh-pr-list-peco
fi

# zsh-completions
[ -n "$BREW_PREFIX" ] && FPATH=$BREW_PREFIX/share/zsh-completions:$FPATH
autoload -Uz compinit
compinit

# zsh-autosuggestions (Mac: brew, Linux: apt)
for f in $BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [ -f "$f" ] && source "$f" && break
done

# 補完候補一覧をカラー表示 '=対象=色' 35はPink
zstyle ':completion:*'  list-colors '=*=35'
# 選択中の候補に背景色付け
zstyle ':completion:*:default' menu select=2

# direnv用の設定
export EDITOR=code
type direnv > /dev/null 2>&1 && eval "$(direnv hook zsh)"

# zsh-syntax-highlighting
# 他のウィジェット定義より後に読み込む必要があるため最後に置く
for f in $BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [ -f "$f" ] && source "$f" && break
done
unset f
