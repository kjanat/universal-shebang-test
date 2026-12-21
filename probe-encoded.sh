#!/usr/bin/env -Ssh\_-c\_"s=bash;case\_\$(uname)\_in\_Darwin)s=/bin/zsh;;esac;exec\_\"\$s\"\_\"\$@\""\_sh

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
