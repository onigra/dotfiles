#!/bin/sh
# TPM を入れて tmux プラグインを同期（初回のみ時間がかかる）

set -e

plugin_root="${TMUX_PLUGIN_MANAGER_PATH:-$HOME/.tmux/plugins}"
tpm_dir="$plugin_root/tpm"

mkdir -p "$plugin_root"

if [ ! -d "$tpm_dir/.git" ]; then
  git clone https://github.com/tmux-plugins/tpm.git "$tpm_dir"
  printf 'installed TPM to %s\n' "$tpm_dir"
fi

"$tpm_dir/bin/install_plugins"
printf 'tmux plugins installed\n'