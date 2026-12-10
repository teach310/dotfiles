# 履歴
HISTFILE=~/.zsh_history
HISTSIZE=10000            # 覚えておく件数
SAVEHIST=10000            # ファイルに残す件数
setopt share_history      # 開いているターミナル同士で履歴を共有する
setopt hist_ignore_dups   # 直前と同じコマンドは記録しない
setopt hist_reduce_blanks # 余分な空白を詰めて記録する
