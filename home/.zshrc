# 履歴
HISTFILE=~/.zsh_history
HISTSIZE=10000            # 覚えておく件数
SAVEHIST=10000            # ファイルに残す件数
setopt share_history      # 開いているターミナル同士で履歴を共有する
setopt hist_ignore_dups   # 直前と同じコマンドは記録しない
setopt hist_reduce_blanks # 余分な空白を詰めて記録する

# .envrc があるフォルダに入ったら、その環境変数を読み込む
command -v direnv > /dev/null && eval "$(direnv hook zsh)"

# .ruby-version などを見て、言語のバージョンを切り替える
command -v mise > /dev/null && eval "$(mise activate zsh)"

# プロンプト
command -v starship > /dev/null && eval "$(starship init zsh)"

# 何も打たずに Enter したときは、次のプロンプトを ❯ だけにする
starship_prompt=$PROMPT
empty_enter() {
  if [[ -z $BUFFER ]]; then
    PROMPT='%F{green}❯%f '
  else
    PROMPT=$starship_prompt
  fi
  zle accept-line
}
zle -N empty_enter
bindkey '^M' empty_enter

# 一覧から絞り込んで選ぶ（ctrl+R で履歴、ctrl+T でファイル）
command -v fzf > /dev/null && source <(fzf --zsh)

# 行ったフォルダを覚えておき、ctrl+U でよく行く順の一覧から選んで移動する
if command -v zoxide > /dev/null; then
  eval "$(zoxide init zsh)"
  zoxide_cd() {
    local dir
    dir=$(zoxide query --interactive) || { zle reset-prompt; return }
    BUFFER="cd ${(q)dir}"
    zle empty_enter # 普通の Enter と同じく、次のプロンプトを starship に戻して実行する
  }
  zle -N zoxide_cd
  bindkey '^u' zoxide_cd
fi

# 入力中に、履歴から続きを薄く出す（→ キーで確定）
# Mac は brew、Linux は apt で入れたものを読む
for f in $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
         /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [ -f "$f" ] && source "$f" && break
done
# Enter キーは上の empty_enter に置き換えているので、
# 押したときに薄い候補を消すよう教えておく（そうしないと実行した行に候補が残る）
ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(empty_enter)

# 入力中のコマンドに色を付ける
# ほかの設定より後に読む必要があるので、.zshrc の最後に置く
for f in $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
         /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [ -f "$f" ] && source "$f" && break
done
