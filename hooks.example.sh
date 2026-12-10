#!/usr/bin/env bash
# Example E_HOOK script — place at ~/.config/e-ultra/hooks.sh
# Export E_HOOK=$HOME/.config/e-ultra/hooks.sh in your shell profile.
# Must echo a command string and exit 0 on match; exit 1 to pass through.

INPUT_LOWER="${1,,}"

[[ "$INPUT_LOWER" =~ (my project|build project) ]] && { echo "make -C ~/project all"; exit 0; }
[[ "$INPUT_LOWER" =~ (deploy|push to prod) ]]       && { echo "echo 'deploy script here'"; exit 0; }

exit 1
