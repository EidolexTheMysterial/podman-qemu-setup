#!/usr/bin/env python3
"""Start the interactive container with speech credentials supplied at runtime."""

import argparse
import os
import sys

from host_speech_bridge import DEFAULT_PORT, DEFAULT_TOKEN_FILE, load_token


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--token-file", default=DEFAULT_TOKEN_FILE)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--image", default="toms-zshrc")
    parser.add_argument("--name", default="toms-zshrc")
    args = parser.parse_args(argv)
    if not 1 <= args.port <= 65535:
        parser.error("Port must be between 1 and 65535")
    try:
        token = load_token(args.token_file)
    except (OSError, ValueError, UnicodeError):
        print(
            "Cannot load private speech token; run make speech-init first.",
            file=sys.stderr,
        )
        return 1
    env = os.environ.copy()
    env["HOST_SPEECH_TOKEN"] = token
    env["HOST_SPEECH_URL"] = f"http://host.containers.internal:{args.port}/say"
    env["HOST_SPEECH_ENABLED"] = "1"
    command = [
        "podman", "run", "--name", args.name, "--replace", "--user", "tom",
        "--interactive", "--tty",
        "--env", "HOST_SPEECH_TOKEN", "--env", "HOST_SPEECH_URL",
        "--env", "HOST_SPEECH_ENABLED",
        args.image, "/bin/zsh",
    ]
    try:
        os.execvpe(command[0], command, env)
    except OSError:
        print("Could not start podman; check PATH and the VM state.", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
