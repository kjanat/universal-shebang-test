# Universal shebang test

`probe.sh` uses `env -S` to invoke a POSIX shell that selects system Zsh on
macOS and Bash from PATH on Linux. GitHub Actions tests the exact split string
with the runner's `/usr/bin/env` and also executes the script directly.

Run `python3 test_shebang.py` to check the selected shell, script path, argument
quoting and exit status on either platform.
