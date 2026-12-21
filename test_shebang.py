import os
from pathlib import Path
import shutil
import subprocess
import tempfile


shell = {"Darwin": b"zsh", "Linux": b"bash"}[os.uname().sysname]
probe = Path(__file__).with_name("probe.sh")
interpreter, separator, split_args = probe.read_bytes().splitlines()[0].partition(b" -S ")
assert separator and interpreter == b"#!/usr/bin/env"

with tempfile.TemporaryDirectory() as directory:
    path = shutil.copy2(probe, Path(directory) / "probe with spaces.sh")
    arguments = ["plain", "", "two words", "a'b\"c", "$HOME", "*.sh", "line\nbreak", "-n"]
    expected = shell + b"\n" + b"\0".join(os.fsencode(arg) for arg in [path, *arguments]) + b"\0"
    invocations = [
        ("env -S with the exact split string", [b"/usr/bin/env", b"-S", split_args, path, *arguments]),
        ("direct execution through the kernel", [path, *arguments]),
    ]
    failed = []
    for label, command in invocations:
        result = subprocess.run(command, capture_output=True, timeout=10)
        if (result.returncode, result.stdout, result.stderr) != (37, expected, b""):
            failed.append(label)
            print(f"{label} failed on {os.uname().sysname}")
            print(f"exit={result.returncode}, stdout={result.stdout!r}, stderr={result.stderr!r}")
            print(f"expected exit=37, stdout={expected!r}, empty stderr")
        else:
            print(f"{label} on {os.uname().sysname}: selected {shell.decode()}, "
                  "preserved the script path and arguments, and returned 37")
    if failed:
        raise SystemExit(1)
