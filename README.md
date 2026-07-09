# dotfiles

[![CI](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml)

macOS 開発環境の設定一式。

## Setup

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
git clone https://github.com/kensusai/dotfiles.git ~/github/dotfiles
cd ~/github/dotfiles && ./install.sh   # シンボリックリンクを張る (冪等)
brew bundle --global                   # パッケージ一括インストール
mise install                           # ランタイム (node / python / java)
```

## 構成

| パス | 内容 |
|---|---|
| `.zshrc` / `.zprofile` | zsh — zinit / starship / mise / fzf / zoxide / atuin |
| `.gitconfig` | git エイリアスとデフォルト設定 (delta / rerere / zdiff3 など) |
| `.config/nvim/` | Neovim — init.lua + lazy.nvim |
| `.config/ghostty/` | Ghostty ターミナル |
| `.config/mise/` | ランタイムのバージョン定義 |
| `.tmux.conf` | tmux |
| `.Brewfile` | Homebrew パッケージ一覧 |
| `claude/` | Claude Code のグローバル設定 |
| `.github/workflows/` | CI — shellcheck と macOS 上での install.sh 検証 |

詳しい説明・チートシートは [docs/NOTES.md](docs/NOTES.md) にあります。
