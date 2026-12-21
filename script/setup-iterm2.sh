#!/bin/sh
# iTerm2 を dotfiles/iterm2 の plist から読み込む（George Nachman 公式の PrefsCustomFolder 方式）

set -e

dotfiles="${DOTFILES_DIR:-$HOME/dotfiles}"
iterm_dir="$dotfiles/iterm2"
plist="$iterm_dir/com.googlecode.iterm2.plist"
domain=com.googlecode.iterm2

if [ ! -f "$plist" ]; then
  printf 'error: missing %s\n' "$plist" >&2
  exit 1
fi

# ~ は defaults に渡すと展開されないことがあるので絶対パスにする
iterm_dir="$(cd "$iterm_dir" && pwd)"

if ! command -v defaults >/dev/null 2>&1; then
  printf 'error: defaults not found\n' >&2
  exit 1
fi

if [ -d /opt/homebrew/Caskroom/font-hack-nerd-font ] \
  || [ -d /usr/local/Caskroom/font-hack-nerd-font ] \
  || ls "$HOME/Library/Fonts"/HackNerdFont*.ttf >/dev/null 2>&1; then
  :
else
  printf 'warn: Hack Nerd Font が見つかりません。Brewfile の font-hack-nerd-font を入れてください\n' >&2
fi

current_folder="$(defaults read "$domain" PrefsCustomFolder 2>/dev/null || true)"
current_load="$(defaults read "$domain" LoadPrefsFromCustomFolder 2>/dev/null || true)"

if [ "$current_folder" = "$iterm_dir" ] && [ "$current_load" = "1" ]; then
  printf 'iTerm2 は既に %s から設定を読み込むようになっています\n' "$iterm_dir"
else
  defaults write "$domain" PrefsCustomFolder -string "$iterm_dir"
  defaults write "$domain" LoadPrefsFromCustomFolder -bool true
  printf 'iTerm2 の設定フォルダを %s に設定しました\n' "$iterm_dir"
fi

if pgrep -xq iTerm2 || pgrep -xq iTerm; then
  printf 'note: 反映には iTerm2 の再起動が必要です（いま起動中です）\n' >&2
else
  printf 'note: 次に iTerm2 を起動すると dotfiles の設定が読み込まれます\n'
fi

printf 'note: 設定変更をリポジトリに残す場合は iTerm2 → Settings → General → Settings で「Save changes」を Automatically にしてください\n'