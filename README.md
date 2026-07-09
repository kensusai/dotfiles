# dotfiles

[![CI](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/kensusai/dotfiles/actions/workflows/ci.yml)

macOS の開発環境設定一式。シンボリックリンク方式で管理しています。
(マシンが1台のうちはこの方式で十分という判断です。2台目が増えたら [chezmoi](https://www.chezmoi.io) への移行を検討します)

## セットアップ(新しいマシン)

```sh
# 1. Homebrew をインストール
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. リポジトリを取得してリンクを張る
git clone https://github.com/kensusai/dotfiles.git ~/github/dotfiles
cd ~/github/dotfiles && ./install.sh

# 3. パッケージを一括インストール (~/.Brewfile が使われる)
brew bundle --global

# 4. ランタイムをインストール (.config/mise/config.toml のバージョンが入る)
mise install

# 5. 新しいターミナルを開く (初回は zinit が zsh プラグインを自動インストール)

# 6. (任意) 既存の zsh 履歴を atuin に取り込む
atuin import zsh
```

## install.sh の動作

- リポジトリ直下のドットファイル(`.zshrc` など)を `~/` にシンボリックリンクする
- `.config/` 以下は **ファイル単位** でリンクする(`~/.config` は他ツールと共有のため、ディレクトリごと置き換えない)
- `claude/` 以下は `~/.claude/` にファイル単位でリンクする
- リンク先に実ディレクトリがある場合はスキップする(誤って中にリンクを作らないため)

何度実行しても安全です(冪等)。

## 管理しているファイル

| ファイル | 内容 |
|---|---|
| `.zshrc` | zsh 設定。プラグイン管理は [zinit](https://github.com/zdharma-continuum/zinit)、プロンプトは [starship](https://starship.rs) |
| `.zprofile` | ログインシェルの PATH 設定 |
| `.gitconfig` | git のエイリアスとモダンなデフォルト設定 |
| `.tmux.conf` | tmux のキーバインド |
| `.config/nvim/init.lua` | Neovim 設定。プラグイン管理は [lazy.nvim](https://github.com/folke/lazy.nvim)(初回起動時に自動インストール) |
| `.config/ghostty/config` | [Ghostty](https://ghostty.org) ターミナルの設定 |
| `.config/mise/config.toml` | [mise](https://mise.jdx.dev) で管理するランタイムのバージョン定義 |
| `.Brewfile` | Homebrew パッケージ一覧(`brew bundle` 用) |
| `claude/` | [Claude Code](https://claude.com/claude-code) のグローバル設定(公開できるものだけ) |
| `.gitignore_global` | 全リポジトリ共通の gitignore |

## 使っているツール

| ツール | 置き換え対象 | メモ |
|---|---|---|
| [mise](https://mise.jdx.dev) | nvm / pyenv / jenv | node・python・java のバージョン管理。プロジェクトの `.tool-versions` や `.nvmrc` も自動で読む |
| [starship](https://starship.rs) | プロンプト | |
| [eza](https://github.com/eza-community/eza) | `ls` | `ll` で Git 状態列付き、`lt` でツリー表示 |
| [bat](https://github.com/sharkdp/bat) | `cat` | シンタックスハイライト付き |
| [fd](https://github.com/sharkdp/fd) | `find` | gitignore を自動で尊重 |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `grep -r` | `rg <pattern>` |
| [fzf](https://github.com/junegunn/fzf) | — | ファジー検索。下記キーバインド参照 |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `cd` | 訪問履歴から `z <キーワード>` でジャンプ |
| [atuin](https://atuin.sh) | Ctrl-R 履歴検索 | 履歴を SQLite に保存。↑キーの挙動は変えていない |
| [delta](https://github.com/dandavison/delta) | git の diff 表示 | `git diff` / `git log -p` が見やすくなる |
| [lazygit](https://github.com/jesseduffield/lazygit) | — | git 操作の TUI |

## キーバインド(シェル)

| キー | 動作 |
|---|---|
| `Ctrl-R` | atuin で履歴検索 |
| `Ctrl-T` | fzf でカレント以下のファイルを検索してパス挿入 |
| `Esc-C` (`Alt-C`) | fzf でディレクトリを選んで移動 |
| `→` | zsh-autosuggestions の候補(グレー表示)を確定 |

## git エイリアス(主なもの)

| エイリアス | 実体 | メモ |
|---|---|---|
| `git s` / `git b` | `status` / `branch` | ブランチは更新日時順に並ぶ |
| `git sw` / `git swc` | `switch` / `switch -c` | |
| `git ci` / `git cia` / `git cian` | `commit` / `--amend` / `--amend --no-edit` | |
| `git p` | `push` | `push.autoSetupRemote` で初回 push も `-u` 不要 |
| `git pf` | `push --force-with-lease --force-if-includes` | 未取り込みのリモートコミットがあると拒否される安全な force push |
| `git rho` | `reset --hard @{upstream}` | カレントブランチをリモートの状態に合わせる |
| `git vacuum` | — | リモートで削除済み(squash merge 含む)のローカルブランチを一括削除 |
| `git logg` / `git logall` | グラフ表示の log | `logall` は全ブランチ |

## 日常の運用

- **設定を変えたいとき**: ホーム直下はシンボリックリンクなので、このリポジトリのファイルを直接編集して commit する
- **brew で何か入れたとき**: `brew bundle dump --global --force` で `.Brewfile` に反映して commit する
- **ランタイムのバージョンを変えたいとき**: `mise use -g node@24` のように実行すると `.config/mise/config.toml` が書き換わるので commit する
- **CI**: push すると GitHub Actions で shellcheck と、macOS ランナー上での `install.sh` 実行テスト(リンク検証・冪等性)が走る
