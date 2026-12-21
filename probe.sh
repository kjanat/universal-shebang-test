#!/usr/bin/env -S sh -c 'case "$(uname -s)" in Darwin) exec /bin/zsh "$@";; *) exec bash "$@";; esac' sh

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
