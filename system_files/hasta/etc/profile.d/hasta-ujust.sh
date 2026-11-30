# hasta ujust alias — maps `ujust` to just with the system recipe file.
# Stock `just` loads justfiles from CWD only; recipes live in
# /usr/share/hasta/just/ and this alias bridges them.
# Bash/zsh compatible; fish users define the alias interactively or via
# `alias ujust 'just --justfile /usr/share/hasta/just/hasta.justfile'`.
alias ujust='just --justfile /usr/share/hasta/just/hasta.justfile'
