# Universal shebang test

`probe.sh` uses `env -S` to invoke a POSIX shell that selects system Zsh on
macOS and Bash from PATH on Linux. GitHub Actions tests the exact split string
with the runner's `/usr/bin/env` and also executes the script directly.

Run `python3 test_shebang.py` to check the selected shell, script path, argument
quoting and exit status on either platform.

## Results

| Test | GNU env on Ubuntu | System env on macOS |
| --- | --- | --- |
| Original string passed directly to env -S | Pass | Pass |
| Original shebang executed as a script | Pass | Fails with a shell quoting error |
| Encoded shebang executed as a script | Pass | Pass |

macOS splits the shebang at whitespace before env receives it. The encoded
version in [probe-encoded.sh](probe-encoded.sh) attaches a single whitespace-free
argument to -S. Both env implementations decode the escaped spaces, and the
launcher then selects the requested shell.

The encoded launcher starts with Bash as its default, switches to system Zsh
when uname reports Darwin, and uses one exec to forward the script and its
arguments. The shebang is 105 bytes without the newline.
