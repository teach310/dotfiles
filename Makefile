.PHONY: help
#: ヘルプコマンド
help:
	@grep -A1 -E "^#:" Makefile \
	| grep -v -- -- \
	| sed 'N;s/\n/###/' \
	| sed -n 's/^#: \(.*\)###\(.*\):.*/\2###\1/p' \
	| column -t  -s '###'

.PHONY: setup
#: ツール導入とシンボリックリンク作成をまとめて行う
setup: install link

.PHONY: install
#: ツールを導入する
install:
	sh scripts/install.sh

.PHONY: link
#: シンボリックリンクを作る
link:
	sh scripts/link.sh

.PHONY: dry-link
#: シンボリックリンクを作る(dry-run)
dry-link:
	sh scripts/link.sh --dry-run
