#!/bin/sh
# vim-plug を入れて Neovim プラグインを同期（初回のみ時間がかかる）

set -e

data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
plug_vim="$data_home/nvim/site/autoload/plug.vim"

if [ ! -f "$plug_vim" ]; then
  mkdir -p "$(dirname "$plug_vim")"
  curl -fsSL \
    -o "$plug_vim" \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  printf 'installed vim-plug to %s\n' "$plug_vim"
fi

nvim '+PlugInstall --sync' +qa
printf 'Neovim plugins installed\n'