import os
from pathlib import Path
import shutil
import subprocess
import tempfile


shell = {"Darwin": b"zsh", "Linux": b"bash"}[os.uname().sysname]
failed = []

for filename in ("probe.sh", "probe-encoded.sh"):
    probe = Path(__file__).with_name(filename)
    interpreter, env_options = probe.read_bytes().splitlines()[0].split(b" ", 1)
    assert interpreter == b"#!/usr/bin/env" and env_options.startswith(b"-S")
    env_args = [b"-S", env_options[3:]] if env_options.startswith(b"-S ") else [env_options]

    with tempfile.TemporaryDirectory() as directory:
        path = shutil.copy2(probe, Path(directory) / "probe with spaces.sh")
        arguments = ["plain", "", "two words", "a'b\"c", "$HOME", "*.sh", "line\nbreak", "-n"]
        expected = shell + b"\n" + b"\0".join(os.fsencode(arg) for arg in [path, *arguments]) + b"\0"
        invocations = [
            ("env -S with the exact split string", [b"/usr/bin/env", *env_args, path, *arguments]),
            ("direct execution through the kernel", [path, *arguments]),
        ]
        for label, command in invocations:
            result = subprocess.run(command, capture_output=True, timeout=10)
            description = f"{filename}, {label}, {os.uname().sysname}"
            if filename == "probe.sh" and command[0] == path and shell == b"zsh":
                if result.returncode == 2 and not result.stdout and b"unexpected EOF" in result.stderr:
                    print(f"{description}: reproduced the shebang quoting failure")
                    continue
            elif (result.returncode, result.stdout, result.stderr) == (37, expected, b""):
                print(f"{description}: selected {shell.decode()}, "
                      "preserved the script path and arguments, and returned 37")
                continue
            failed.append(description)
            print(f"{description}: unexpected result")
            print(f"exit={result.returncode}, stdout={result.stdout!r}, stderr={result.stderr!r}")

if failed:
    raise SystemExit(1)
