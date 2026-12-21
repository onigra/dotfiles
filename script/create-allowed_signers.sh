#!/bin/sh

printf '%s namespaces="git" %s\n' \
  "$(git config user.email)" \
  "$(cut -d' ' -f1-2 < ~/.ssh/signingkey/bitwarden-github-ssh-key.pub)" \
  >> ~/.ssh/signingkey/allowed_signers
