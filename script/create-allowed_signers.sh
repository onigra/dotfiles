#!/bin/sh

printf '%s namespaces="git" %s\n' \
  "$(git config user.email)" \
  "$(cut -d' ' -f1-2 < ~/.ssh/github.com/bitwarden-github-ssh-key.pub)" \
  >> ~/.ssh/github.com/allowed_signers
