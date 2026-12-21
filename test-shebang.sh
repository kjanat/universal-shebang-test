#!/bin/sh
set -eu

cd "$(dirname "$0")"
case "$(uname -s)" in
    Darwin) expected_shell=zsh ;;
    Linux) expected_shell=bash ;;
    *) echo 'This experiment covers macOS and Linux.' >&2; exit 1 ;;
esac

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

check() {
    label=$1
    expected_status=$2
    shift 2
    status=0
    "$@" >"$scratch/stdout" 2>"$scratch/stderr" || status=$?
    if [ "$status" -ne "$expected_status" ]; then
        printf '%s: expected exit %s, got %s\n' "$label" "$expected_status" "$status" >&2
        cat "$scratch/stderr" >&2
        exit 1
    fi
    if [ "$expected_status" -eq 2 ]; then
        test ! -s "$scratch/stdout"
        grep -F 'unexpected EOF' "$scratch/stderr"
    else
        test ! -s "$scratch/stderr"
        cmp "$scratch/expected" "$scratch/stdout"
    fi
    printf '%s: passed\n' "$label"
}

probe="$scratch/probe with spaces.sh"
set -- plain '' 'two words' "a'b\"c" '$HOME' '*.sh' 'line
break' -n
{
    printf '%s\n' "$expected_shell"
    printf '%s\0' "$probe" "$@"
} >"$scratch/expected"

cp -p probe.sh "$probe"
IFS= read -r shebang <"$probe"
check 'Original command passed to env -S' 37 \
    /usr/bin/env -S "${shebang#\#!/usr/bin/env -S }" "$probe" "$@"
case "$expected_shell" in
    zsh) check 'Original macOS shebang reproduces the quoting failure' 2 "$probe" "$@" ;;
    bash) check 'Original Ubuntu shebang executes directly' 37 "$probe" "$@" ;;
esac

cp -p probe-encoded.sh "$probe"
IFS= read -r shebang <"$probe"
check 'Encoded command passed to env -S' 37 \
    /usr/bin/env "${shebang#\#!/usr/bin/env }" "$probe" "$@"
check 'Encoded shebang executes directly' 37 "$probe" "$@"
