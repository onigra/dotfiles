#!/bin/sh

ensure_symlink() {
  src=$1
  dest=$2

  if [ -L "$dest" ]; then
    if [ "$(readlink "$dest")" = "$src" ]; then
      return 0
    fi
    rm "$dest"
  elif [ -e "$dest" ]; then
    printf 'skip: %s exists and is not a symlink\n' "$dest" >&2
    return 1
  fi
  ln -s "$src" "$dest"
}

dotfiles="${DOTFILES:-$HOME/dotfiles}"
cursor_user_dir="$HOME/Library/Application Support/Cursor/User"

mkdir -p "$cursor_user_dir"
ensure_symlink "$dotfiles/cursor/settings.json" "$cursor_user_dir/settings.json"


cat $dotfiles/cursor/extensions.txt | xargs -L 1 /Applications/Grok\ Build.app/Contents/Resources/app/bin/cursor --install-extension
