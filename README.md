## 新規PCでのセットアップ

### Homebrewのインストール

1. Xcode command line toolをインストール

```sh
xcode-select --install
```

2. Homebrewのインストール
  - https://brew.sh/ja/

3. dotfilesを `git clone` するのに最低限必要なもの

```sh
brew install git bitwarden
```

- Bitwarden Desktopをインストールしたらssh agentを有効化しておく
  - https://bitwarden.com/help/ssh-agent/

### sshの設定

#### 基礎知識

- githubにssh&signingするkeypairはbitwardenで管理している
- 公開鍵は `$HOME/.ssh/github.com/bitwarden-github-ssh-key.pub` に置いて、bitwardenからコピペする

#### sshconfigの作成

```sh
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
mkdir -p ~/.ssh/github.com
```

### リポジトリのclone

```sh
git clone git@github.com:onigra/dotfiles.git ~/dotfiles
```

### セットアップスクリプトの実行

- brew bundle

```sh
brew bundle --file ~/dotfiles/homebrew/Brewfile
```

-  各種config

```sh
./script/setup-configs.sh
```

- Karabiner-Elements
  - アプリを起動し、システム設定で `入力監視` と `アクセシビリティ` の権限を許可する

- mise install

```sh
mise trust ~/.config/mise/config.toml
mise install -y
```

- デフォルトシェルをhomebrewでインストールしたzshにする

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

- gitの署名鍵の設定

```sh
./script/create-allowed_signers.sh
```

- diff-highlightの設定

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

- iTerm2 を一度終了してから起動し直すと反映される
- GUI で同じことをする場合は `Settings → General → Preferences` の「Load preferences from a custom folder」で `~/dotfiles/iterm2` を指定する
- 設定を編集したあと dotfiles に保存したいときは、 `Settings → General → Settings` の「Save changes」を  `Automatically` にする
  - 初回のみ Mac で要設定

### 確認用スクリプト

```sh
./script/doctor.sh
```

## Cursorのsetup


```sh
./script/setup-cursor.sh
```
