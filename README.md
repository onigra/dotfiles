## 新規PCでのセットアップ

### Phase 1 — clone 前（GitHub に SSH で繋ぐ）

#### Homebrew

1. Xcode command line tool をインストール

```sh
xcode-select --install
```

2. Homebrew のインストール
  - https://brew.sh/ja/

3. dotfiles を `git clone` するのに最低限必要なもの

```sh
brew install git
brew install --cask bitwarden
```

#### Bitwarden SSH エージェント

1. Bitwarden Desktop を起動
2. 設定で SSH エージェントを有効化
  - https://bitwarden.com/ja-jp/help/ssh-agent/
3. ソケット確認:

```sh
test -S "$HOME/.bitwarden-ssh-agent.sock" && echo OK
```

4. **clone 前のターミナル**で一時的にエージェントを使う:

```sh
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

- clone 後に `setup-configs.sh` で `.zshrc` を symlink すると、新しい zsh ではソケットがあるとき自動で `SSH_AUTH_SOCK` が設定される
- 以下の `ssh -T` は **export した同じシェル**で実行する

#### 基礎知識

- GitHub の鍵は Bitwarden 管理
- 公開鍵パス: `$HOME/.ssh/github.com/bitwarden-github-ssh-key.pub`

#### SSH セットアップ

```sh
mkdir -p ~/.ssh/github.com
chmod 700 ~/.ssh

cat <<'EOF' > ~/.ssh/config
Host *
  ControlMaster auto
  ControlPath ~/.ssh/mux-%r@%h:%p
  ControlPersist 10m
  GSSAPIAuthentication no
  StrictHostKeyChecking accept-new
  ServerAliveInterval 15
  ServerAliveCountMax 3

Host github.com
  HostName github.com
  User git
  IdentitiesOnly yes
  IdentityFile ~/.ssh/github.com/bitwarden-github-ssh-key.pub
EOF

chmod 600 ~/.ssh/config

touch ~/.ssh/github.com/bitwarden-github-ssh-key.pub
chmod 644 ~/.ssh/github.com/bitwarden-github-ssh-key.pub
```

- エディタで Bitwarden の公開鍵1行を貼り付ける。`create-allowed_signers.sh` は Phase 2 まで実行しない。
- config の内容はリポジトリの `sshconfigbase` と同一。

#### Phase 1 チェックポイント

```sh
test -f ~/.ssh/config
test -s ~/.ssh/github.com/bitwarden-github-ssh-key.pub
test -S "$HOME/.bitwarden-ssh-agent.sock"
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
ssh -T git@github.com
```

期待: GitHub からの応答（`Hi <username>! You've successfully authenticated...` など）。`Permission denied` のときは公開鍵の登録・Bitwarden エージェント・`SSH_AUTH_SOCK` の export を見直す。

#### clone

```sh
git clone git@github.com:onigra/dotfiles.git ~/dotfiles
```

### Phase 2 — clone 後

- brew bundle

```sh
brew bundle --file ~/dotfiles/homebrew/Brewfile
```

- 各種 config

```sh
cd ~/dotfiles
./script/setup-configs.sh
```

- Karabiner-Elements
  - アプリを起動し、システム設定で `入力監視` と `アクセシビリティ` の権限を許可する

- mise install

```sh
mise trust ~/.config/mise/config.toml
mise install -y
```

- デフォルトシェルを homebrew でインストールした zsh にする

```sh
chsh -s $(brew --prefix zsh)/bin/zsh
```

- gh login

```sh
gh auth login
```

- neovim

```sh
./script/setup-nvim.sh
./script/install-solargraph.sh
```

- git の署名鍵の設定

```sh
./script/create-allowed_signers.sh
```

  - **注記:** Phase 1 で公開鍵を貼り済みであること。`setup-configs` 後（git config symlink 後）に実行する。

- diff-highlight の設定

```sh
ln -sf "$(brew --prefix git)/share/git-core/contrib/diff-highlight/diff-highlight" "$(brew --prefix)/bin/diff-highlight"
```

- tmux（TPM とプラグイン）

```sh
./script/setup-tmux.sh
```

- プラグインを追加・更新するときは tmux 内で `prefix + I`（install） / `prefix + U`（update）

- iTerm2

```sh
./script/setup-iterm2.sh
```

- Hack Nerd Font は Phase 2 の `brew bundle`（`homebrew/Brewfile` の `cask "font-hack-nerd-font"`）で入る
- iTerm2 を一度終了してから起動し直すと反映される
- GUI で同じことをする場合は `Settings → General → Preferences` の「Load preferences from a custom folder」で `~/dotfiles/iterm2` を指定する
- 設定を編集したあと dotfiles に保存したいときは、 `Settings → General → Settings` の「Save changes」を  `Automatically` にする
  - 初回のみ Mac で要設定

#### 確認（doctor）

```sh
cd ~/dotfiles
./script/doctor.sh
```

- Bitwarden 起動済み、`SSH_AUTH_SOCK` が効いているシェルで実行（新しい zsh または Phase 1 と同様の export）。
- Phase 1 のチェックポイントで `ssh -T` を飛ばしていた場合、ここで初めて `ssh -T` が走る。

## Cursorのsetup


```sh
./script/setup-cursor.sh
```
