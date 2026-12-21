# Can one shebang select Bash on Linux and Zsh on macOS?

**Yes, on the tested runners.** Ubuntu and macOS both parsed the original
quoted command when it was passed directly to their own `/usr/bin/env` with `-S`.
When the exact same command was used as a shebang, Ubuntu ran it and macOS
failed with a shell quoting error. The macOS kernel splits the shebang at
whitespace before `env` can interpret the quotes. [Original CI run](https://github.com/kjanat/universal-shebang-test/actions/runs/50888833580)

## Results

| Test | Ubuntu 26.04, GNU env | macOS 26, system env |
| --- | --- | --- |
| Pass the original quoted command directly to `env -S` | Bash | Zsh |
| Execute a script with the original shebang | Bash | Quoting error |
| Execute a script with the encoded shebang | Bash | Zsh |

The last row passed with a script path containing spaces, arguments containing
whitespace and quotes, and an empty argument. Both systems preserved the
script's exit status. [Passing CI run](https://github.com/kjanat/universal-shebang-test/actions/runs/50889602180)

## Working single-line shebang

~~~sh
#!/usr/bin/env -Ssh\_-c\_"s=bash;case\_\$(uname)\_in\_Darwin)s=/bin/zsh;;esac;exec\_\"\$s\"\_\"\$@\""\_sh
~~~

The payload attaches to `-S` as one argument without literal spaces. Both
versions of `env` decode the escaped spaces before running the launcher. The
launcher selects `/bin/zsh` on Darwin and looks up Bash on `PATH` elsewhere.
The script body needs to work in both shells.

## Reproduce

Run each script directly on Ubuntu or macOS, as CI does.

~~~sh
./probe.sh 'two words' ''
./probe-encoded.sh 'two words' ''
~~~

The original shebang is expected to fail on macOS. CI shows its error and
continues to the encoded script.
