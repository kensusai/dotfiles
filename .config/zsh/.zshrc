# Drop duplicate entries (keeps PATH clean in nested shells)
typeset -U path PATH fpath FPATH

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Keep `brew bundle dump` to Homebrew packages only:
# VS Code extensions are left to Settings Sync, npm globals are installed by install.sh
export HOMEBREW_BUNDLE_DUMP_NO_VSCODE=1
export HOMEBREW_BUNDLE_DUMP_NO_NPM=1

# mise (ランタイム管理: node, python, java など。バージョンは ~/.config/mise/config.toml)
eval "$(mise activate zsh)"

# alias
alias ls='eza --classify=auto'
alias ll='eza -la --classify=auto --git'
alias lt='eza --tree --level=2'
alias cat='bat --paging=never'

alias vi="nvim"
alias vim="nvim"
alias view="nvim -R"

alias claude-yoro="claude --dangerously-skip-permissions"

# setopt
setopt nonomatch

setopt no_beep  # 音を鳴らさない

setopt auto_pushd  # ディレクトリの移動にpushd
setopt pushd_ignore_dups  # 上記で、重複は削除
setopt auto_cd  # 一致するディレクトリに cdなしで移動できる

setopt hist_ignore_dups  # 直前と同じコマンドは履歴に追加しない
setopt share_history  # 他のzshで履歴を共有する (即時保存も含む)

# history
export HISTFILE=~/.zsh_history  # 履歴をメモリだけでなく、ファイルにも保存する
export HISTSIZE=10000  # メモリに保存する履歴サイズ
export SAVEHIST=10000  # ファイルに保存する履歴サイズ


# completion (zsh-completions adds extra definitions; installed via Homebrew)
fpath=("$HOMEBREW_PREFIX/share/zsh-completions" $fpath)
autoload -Uz compinit && compinit

# zoxide (訪問履歴からのディレクトリジャンプ: z <キーワード>)
eval "$(zoxide init zsh)"

# fzf (Ctrl-T: ファイル検索, Alt-C: ディレクトリ移動)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
for _fzf in /opt/homebrew/opt/fzf /usr/local/opt/fzf; do
    if [[ -d $_fzf/shell ]]; then
        source "$_fzf/shell/key-bindings.zsh"
        source "$_fzf/shell/completion.zsh"
        break
    fi
done
unset _fzf

# atuin (Ctrl-R: 履歴検索。fzfより後にロードしてCtrl-Rを上書きする)
eval "$(atuin init zsh --disable-up-arrow)"

# prompt
eval "$(starship init zsh)"

# Machine-local settings and secrets (not tracked in the dotfiles repository)
if [[ -r "$ZDOTDIR/local.zsh" ]]; then
    source "$ZDOTDIR/local.zsh"
fi

# plugins (installed via Homebrew; they wrap ZLE widgets, so load them after everything above)
# zsh-autosuggestions: suggests from history in gray (accept with right arrow)
# zsh-syntax-highlighting: colors the command line (must be loaded last)
for _plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [[ -r "$HOMEBREW_PREFIX/share/$_plugin/$_plugin.zsh" ]]; then
        source "$HOMEBREW_PREFIX/share/$_plugin/$_plugin.zsh"
    fi
done
unset _plugin

# Claude Code: trigger auto-compaction earlier (only lowering works; default ~80%)
export CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=75
