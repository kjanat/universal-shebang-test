#!/bin/sh
if [ -z "${SHEBANG_REEXEC-}" ]; then
  case $(uname -s) in
    Darwin) shell=/bin/zsh ;;
    *)      shell=bash ;;
  esac
  exec env SHEBANG_REEXEC=1 "$shell" "$0" "$@"
fi
unset SHEBANG_REEXEC

if [ -n "${ZSH_VERSION-}" ]; then
  emulate ksh
fi

if [ -n "${ZSH_VERSION:-}" ]; then
    printf 'zsh\n'
elif [ -n "${BASH_VERSION:-}" ]; then
    printf 'bash\n'
else
    printf 'unexpected shell\n' >&2
    exit 1
fi

printf 'arg: <%s>\n' "$@"
