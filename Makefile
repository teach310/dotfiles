.PHONY: help
#: ヘルプコマンド
help:
	@grep -A1 -E "^#:" Makefile \
	| grep -v -- -- \
	| sed 'N;s/\n/###/' \
	| sed -n 's/^#: \(.*\)###\(.*\):.*/\2###\1/p' \
	| column -t  -s '###'

.PHONY: install
#: シンボリックリンク作る
install:
	sh scripts/install.sh

.PHONY: dry-install
#: シンボリックリンク作る(dry-run)
dry-install:
	sh scripts/install.sh --dry-run

.PHONY: linux-install
#: Linux のツールを入れて、ログインシェルを zsh にする
linux-install:
	sh scripts/linux-install.sh

.PHONY: install-oneshot
#: ghのaliasをインストール
install-oneshot:
	gh alias set prc "pr create -w"
