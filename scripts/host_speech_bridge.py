#!/usr/bin/env python3
"""Opt-in, loopback-only macOS speech bridge. No third-party dependencies."""

import argparse
import hmac
import json
import os
from pathlib import Path
import re
import secrets
import socket
import stat
import subprocess
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


DEFAULT_PORT = 8765
DEFAULT_TOKEN_FILE = Path.home() / ".local/state/podman-host-speech/token"
MAX_BODY_BYTES = 8192
MAX_TEXT_CHARS = 500
READ_TIMEOUT = 5
PLAYBACK_TIMEOUT = 30
TOKEN_PATTERN = re.compile(r"[A-Za-z0-9_-]{43,128}")


def init_token(path):
    """Create a private credential once; never overwrite or print its value."""
    path = Path(path)
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    parent = path.parent.stat()
    if parent.st_uid != os.getuid() or stat.S_IMODE(parent.st_mode) & 0o077:
        raise ValueError("Token directory must be owned by you with mode 700")
    flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW
    fd = os.open(path, flags, 0o600)
    with os.fdopen(fd, "w", encoding="ascii") as token_file:
        token_file.write(secrets.token_urlsafe(32) + "\n")


def load_token(path):
    """Reject symlinks, nonregular files, foreign ownership, and loose modes."""
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    with os.fdopen(fd, "r", encoding="ascii") as token_file:
        info = os.fstat(token_file.fileno())
        if (
            not stat.S_ISREG(info.st_mode)
            or info.st_uid != os.getuid()
            or stat.S_IMODE(info.st_mode) & 0o077
        ):
            raise ValueError("Token must be a private regular file owned by you")
        token = token_file.read(130).strip()
    if not TOKEN_PATTERN.fullmatch(token):
        raise ValueError("Invalid token file; initialize a fresh token")
    return token


def play_text(text):
    # Input goes to stdin, so even text beginning with '-' is not an option.
    subprocess.run(
        ["/usr/bin/say"],
        input=text,
        text=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        timeout=PLAYBACK_TIMEOUT,
        check=True,
    )


def valid_text(text):
    return (
        isinstance(text, str)
        and 0 < len(text) <= MAX_TEXT_CHARS
        and bool(text.strip())
        and not any(ord(char) < 32 and char not in "\n\r\t" for char in text)
        and not any(0xD800 <= ord(char) <= 0xDFFF for char in text)
    )


class SpeechServer(ThreadingHTTPServer):
    daemon_threads = True
    block_on_close = False
    request_queue_size = 4

    def __init__(self, address, token, speaker=play_text):
        if address[0] != "127.0.0.1":
            raise ValueError("The bridge may bind only to 127.0.0.1")
        if not TOKEN_PATTERN.fullmatch(token):
            raise ValueError("Invalid authentication token")
        self.token = token
        self.speaker = speaker
        self.playback_lock = threading.Lock()
        self.slots = threading.BoundedSemaphore(4)
        super().__init__(address, SpeechHandler)

    def process_request(self, request, client_address):
        if not self.slots.acquire(blocking=False):
            # Do not block accepting new connections on an overloaded peer.
            self.shutdown_request(request)
            return
        try:
            super().process_request(request, client_address)
        except Exception:
            self.slots.release()
            raise

    def process_request_thread(self, request, client_address):
        try:
            super().process_request_thread(request, client_address)
        finally:
            self.slots.release()

    def handle_error(self, request, client_address):
        # Do not log request text, headers, tokens, or exception payloads.
        pass


class SpeechHandler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.0"

    def setup(self):
        self.request.settimeout(READ_TIMEOUT)
        super().setup()

    def log_message(self, *args):
        pass

    def respond(self, status, message):
        body = json.dumps({"message": message}).encode("utf-8")
        self.close_connection = True
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Connection", "close")
        self.end_headers()
        self.wfile.write(body)

    def send_error(self, code, message=None, explain=None):
        self.respond(code, "Request rejected")

    def do_POST(self):
        if self.path != "/say":
            self.respond(404, "Not found")
            return
        auth = self.headers.get_all("Authorization", [])
        expected = ("Bearer " + self.server.token).encode("utf-8")
        if len(auth) != 1 or not hmac.compare_digest(auth[0].encode("utf-8"), expected):
            self.respond(401, "Authentication required")
            return
        # Reject browser origins even if a caller also supplies a token.
        if "Origin" in self.headers:
            self.respond(403, "Browser requests are not supported")
            return
        if "Transfer-Encoding" in self.headers:
            self.respond(400, "Transfer encoding is not supported")
            return
        lengths = self.headers.get_all("Content-Length", [])
        if len(lengths) != 1 or not re.fullmatch(r"[0-9]+", lengths[0]):
            self.respond(411, "A single content length is required")
            return
        if len(lengths[0]) > 8 or not 0 < int(lengths[0]) <= MAX_BODY_BYTES:
            self.respond(413, "Request is too large")
            return
        if (
            len(self.headers.get_all("Content-Type", [])) != 1
            or self.headers.get_content_type() != "application/json"
        ):
            self.respond(415, "JSON is required")
            return
        length = int(lengths[0])
        try:
            raw = self.rfile.read(length)
            if len(raw) != length:
                raise ValueError("Incomplete body")
            data = json.loads(raw.decode("utf-8"))
        except (ValueError, UnicodeError, socket.timeout):
            self.respond(400, "Invalid JSON request")
            return
        if (
            not isinstance(data, dict)
            or set(data) != {"text"}
            or not valid_text(data["text"])
        ):
            self.respond(400, "Provide only nonempty text of at most 500 characters")
            return
        if not self.server.playback_lock.acquire(blocking=False):
            self.respond(429, "Speech is busy; retry after playback completes")
            return
        try:
            self.server.speaker(data["text"])
        except subprocess.TimeoutExpired:
            self.respond(504, "Speech playback timed out")
        except (OSError, subprocess.CalledProcessError):
            self.respond(502, "Speech playback failed")
        else:
            self.respond(200, "Speech completed")
        finally:
            self.server.playback_lock.release()


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--token-file", type=Path, default=DEFAULT_TOKEN_FILE)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument(
        "--init-token", action="store_true", help="Create a private token and exit"
    )
    args = parser.parse_args(argv)
    if not 1 <= args.port <= 65535:
        parser.error("Port must be between 1 and 65535")
    try:
        if args.init_token:
            init_token(args.token_file)
            print("Private speech token initialized (value not displayed).")
            return 0
        token = load_token(args.token_file)
        if sys.platform != "darwin" or not Path("/usr/bin/say").is_file():
            raise ValueError("The host bridge requires macOS /usr/bin/say")
        with SpeechServer(("127.0.0.1", args.port), token) as server:
            print(f"Speech bridge listening on 127.0.0.1:{args.port}; Ctrl-C to stop.", flush=True)
            try:
                server.serve_forever()
            except KeyboardInterrupt:
                pass
    except (OSError, ValueError, UnicodeError):
        print(
            "Bridge setup failed. Check the port and private token file; "
            "use --init-token once before starting.",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
