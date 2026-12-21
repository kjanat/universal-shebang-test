#!/usr/bin/env -Ssh\_-c\_"case\_\"\$(uname\_-s)\"\_in\_Darwin)\_exec\_/bin/zsh\_\"\$@\";;*)\_exec\_bash\_\"\$@\";;esac"\_sh

if [ -n "${ZSH_VERSION:-}" ]; then
    printf 'zsh\n'
elif [ -n "${BASH_VERSION:-}" ]; then
    printf 'bash\n'
else
    printf 'unexpected shell\n' >&2
    exit 1
fi

printf '%s\0' "$0" "$@"
exit 37
