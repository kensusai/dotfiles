# グローバル設定

## 言語

- 応答は日本語で。コード内のコメント・コミットメッセージは英語で。

## 環境

- macOS / zsh / Neovim / tmux
- ランタイムは mise で管理 (node, python, java)。グローバル npm パッケージも mise の node に入れる (`install.sh` の `NPM_GLOBALS`)。brew の `node@22` 等を直接参照しない
- パッケージは Homebrew で管理 (`~/.Brewfile`)。新しいCLIツールを入れたら `brew bundle dump --global --force --no-vscode --no-npm` で反映する
- モダンCLI常備: eza, bat, fd, ripgrep, fzf, zoxide, delta, lazygit, atuin

## 方針

- dotfiles は ~/github/dotfiles で管理。設定変更はリポジトリ側のファイルを編集する (ホーム直下はシンボリックリンク)
- 公開リポジトリに個人名・秘密情報を含めない
