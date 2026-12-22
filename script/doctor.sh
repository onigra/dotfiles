#!/bin/sh

for tool in ruby node pnpm nvim rg fd fzf bat jq gh; do
  mise which "$tool"
done

gh auth status

ssh -T git@github.com
