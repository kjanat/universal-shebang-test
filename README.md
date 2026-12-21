# A single shebang for Bash and Zsh

Use one `env -S` shebang to select Zsh on macOS and Bash elsewhere.

This shebang works on Linux, macOS, and Windows with Git Bash. [CI run](https://github.com/kjanat/universal-shebang-test/actions/runs/50893045558)

~~~sh
#!/usr/bin/env -Ssh\_-c\_"s=bash;case\_\$(uname)\_in\_Darwin)s=/bin/zsh;;esac;exec\_\"\$s\"\_\"\$@\""\_sh
~~~

The command is attached to `-S` as one argument so macOS can pass it intact.
`env` turns each `\_` into a space, then `sh` selects the interpreter
and forwards the script path and arguments.

Try it by running the script directly.

~~~sh
./env-s-escaped-spaces.sh 'two words' ''
~~~

## Alternatives

### Use POSIX sh

If the script needs only POSIX shell features, use `#!/bin/sh` and write the
body in POSIX shell. This is a good default for install scripts that run on
machines you don't control.

### Require Bash

For a Bash-specific tool, use `#!/usr/bin/env bash` and check the version your
script needs. On macOS, put a newer Bash, such as Homebrew's Bash, ahead of the
system Bash on `PATH`.

~~~bash
#!/usr/bin/env bash
if (( BASH_VERSINFO[0] < 4 )); then
  printf '%s\n' 'This script requires Bash 4 or newer.' >&2
  exit 1
fi
~~~

### Select Bash or Zsh inside the script

If the script must use Zsh on macOS and Bash elsewhere, keep the short
`#!/bin/sh` shebang and put the interpreter selection at the top of the file.
The launcher also runs when invoked as `sh script`. It uses ordinary shell
quoting and works without `env -S`, which some environments, including
BusyBox 1.36, lack. Bash still has to be installed on the non-macOS path.

~~~sh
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

# Script body goes here.
~~~

The environment variable stops the second invocation from re-executing the
file. Zsh's `emulate ksh` gives you zero-based arrays and word splitting
closer to Bash, but the body still has to work in both shells. Bash-specific
features such as `mapfile`, `${x,,}`, and `BASH_SOURCE` require Bash.

Try it with `./sh-reexec.sh 'two words' ''`. CI runs both scripts directly
on Linux, macOS, and Windows with Git Bash. [Workflow runs](https://github.com/kjanat/universal-shebang-test/actions/workflows/shebang.yml)
