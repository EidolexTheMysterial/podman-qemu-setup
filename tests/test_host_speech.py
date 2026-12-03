import contextlib
import http.client
import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import threading
import unittest
from unittest import mock
import urllib.error


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import host_speech_bridge as bridge
import run_speech_container as runner

loader = importlib.machinery.SourceFileLoader("host_say", str(ROOT / "toms-zshrc/host-say"))
spec = importlib.util.spec_from_loader(loader.name, loader)
client = importlib.util.module_from_spec(spec)
loader.exec_module(client)

# Deliberately fake credential used only by disposable test servers.
TOKEN = "test_" + "x" * 43


class TokenTests(unittest.TestCase):
    def test_private_generation_and_no_overwrite(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "private/token"
            bridge.init_token(path)
            self.assertEqual(stat.S_IMODE(path.stat().st_mode), 0o600)
            self.assertEqual(stat.S_IMODE(path.parent.stat().st_mode), 0o700)
            before = bridge.load_token(path)
            self.assertTrue(bridge.TOKEN_PATTERN.fullmatch(before))
            with self.assertRaises(FileExistsError):
                bridge.init_token(path)
            self.assertEqual(bridge.load_token(path), before)

    def test_rejects_loose_file_symlink_and_invalid_token(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "token"
            bridge.init_token(path)
            path.chmod(0o644)
            with self.assertRaises(ValueError):
                bridge.load_token(path)
            path.chmod(0o600)
            link = Path(directory) / "link"
            link.symlink_to(path)
            with self.assertRaises(OSError):
                bridge.load_token(link)
            path.write_text("short")
            with self.assertRaises(ValueError):
                bridge.load_token(path)

    def test_rejects_shared_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            parent = Path(directory) / "public"
            parent.mkdir(mode=0o755)
            with self.assertRaises(ValueError):
                bridge.init_token(parent / "token")

    def test_playback_uses_stdin_not_shell_or_text_arguments(self):
        text = "-v Samantha; $(touch /tmp/not-executed)"
        with mock.patch.object(bridge.subprocess, "run") as run:
            bridge.play_text(text)
        self.assertEqual(run.call_args.args, (["/usr/bin/say"],))
        self.assertEqual(run.call_args.kwargs["input"], text)
        self.assertNotIn("shell", run.call_args.kwargs)
        self.assertEqual(run.call_args.kwargs["timeout"], bridge.PLAYBACK_TIMEOUT)

    def test_runtime_wrapper_keeps_token_out_of_command_arguments(self):
        with mock.patch.object(runner, "load_token", return_value=TOKEN):
            with mock.patch.object(runner.os, "execvpe") as execute:
                runner.main(["--port", "9876"])
        command, env = execute.call_args.args[1:]
        self.assertNotIn(TOKEN, " ".join(command))
        self.assertEqual(env["HOST_SPEECH_TOKEN"], TOKEN)
        self.assertEqual(env["HOST_SPEECH_URL"], "http://host.containers.internal:9876/say")
        self.assertEqual(env["HOST_SPEECH_ENABLED"], "1")


class BridgeTests(unittest.TestCase):
    def setUp(self):
        self.spoken = []
        self.server = bridge.SpeechServer(("127.0.0.1", 0), TOKEN, self.spoken.append)
        self.thread = threading.Thread(
            target=lambda: self.server.serve_forever(poll_interval=0.01),
            daemon=True,
        )
        self.thread.start()
        self.url = f"http://127.0.0.1:{self.server.server_port}/say"

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=2)

    def request(self, body=None, headers=None, path="/say", method="POST", auth=True):
        if body is None:
            body = b'{"text":"hello"}'
        if headers is None:
            headers = [
                ("Content-Type", "application/json"),
                ("Content-Length", str(len(body))),
            ]
        if auth:
            headers = [("Authorization", "Bearer " + TOKEN)] + headers
        connection = http.client.HTTPConnection("127.0.0.1", self.server.server_port, timeout=2)
        try:
            connection.putrequest(method, path)
            for key, value in headers:
                connection.putheader(key, value)
            connection.endheaders(body)
            response = connection.getresponse()
            return response.status, response.read()
        finally:
            connection.close()

    def test_success_and_no_speech_on_failed_auth(self):
        self.assertEqual(self.request(auth=False)[0], 401)
        self.assertEqual(self.request(headers=[("Authorization", "Bearer wrong")], auth=False)[0], 401)
        self.assertEqual(self.spoken, [])
        self.assertEqual(self.request()[0], 200)
        self.assertEqual(self.spoken, ["hello"])

    def test_rejects_duplicate_auth_and_lengths(self):
        self.assertEqual(self.request(headers=[("Authorization", "Bearer " + TOKEN)])[0], 401)
        headers = [("Content-Length", "1"), ("Content-Length", "1")]
        self.assertEqual(self.request(headers=headers)[0], 411)
        self.assertEqual(self.spoken, [])

    def test_rejects_methods_paths_and_browser_origins(self):
        self.assertEqual(self.request(method="GET")[0], 501)
        self.assertEqual(self.request(path="/say?command=ls")[0], 404)
        self.assertEqual(self.request(headers=[("Origin", "http://example.com")])[0], 403)
        self.assertEqual(self.spoken, [])

    def test_rejects_bad_framing_types_and_oversize(self):
        cases = [
            ([], 411),
            ([("Content-Length", "-1")], 411),
            ([("Content-Length", "99999999")], 413),
            ([("Content-Length", "2"), ("Content-Type", "text/plain")], 415),
            ([("Transfer-Encoding", "chunked")], 400),
        ]
        for headers, expected in cases:
            with self.subTest(headers=headers):
                self.assertEqual(self.request(headers=headers)[0], expected)
        self.assertEqual(self.spoken, [])

    def test_rejects_invalid_json_and_text(self):
        bad_bodies = [
            b"{", b"\xff", b"[]", b"null", b'{"text":null}',
            b'{"text":""}', b'{"text":"  "}', b'{"text":42}',
            b'{"text":"hello","command":"whoami"}',
            b'{"text":"\\u0000"}', b'{"text":"\\ud800"}',
            json.dumps({"text": "x" * 501}).encode(),
        ]
        for body in bad_bodies:
            with self.subTest(body=body):
                self.assertEqual(self.request(body=body)[0], 400)
        self.assertEqual(self.spoken, [])

    def test_accepts_bounded_unicode_and_literal_shell_syntax(self):
        for text in ["hello\nworld", "🦊" * 500, "-v Alex; $(whoami)"]:
            self.assertEqual(self.request(body=json.dumps({"text": text}).encode())[0], 200)
            self.assertEqual(self.spoken[-1], text)

    def test_incomplete_body_times_out(self):
        with mock.patch.object(bridge, "READ_TIMEOUT", 0.05):
            self.assertEqual(
                self.request(body=b"{", headers=[("Content-Length", "20"), ("Content-Type", "application/json")])[0],
                400,
            )

    def test_speech_failure_timeout_and_lock_release(self):
        for error, expected in [
            (OSError("private detail"), 502),
            (subprocess.CalledProcessError(1, "say"), 502),
            (subprocess.TimeoutExpired("say", 30), 504),
        ]:
            self.server.speaker = mock.Mock(side_effect=error)
            code, body = self.request()
            self.assertEqual(code, expected)
            self.assertNotIn(b"private detail", body)
        self.server.speaker = self.spoken.append
        self.assertEqual(self.request()[0], 200)

    def test_playback_is_synchronous_and_overlaps_are_rejected(self):
        entered = threading.Event()
        release = threading.Event()
        done = threading.Event()
        results = []

        def speaker(text):
            entered.set()
            release.wait(timeout=3)

        def first_request():
            results.append(self.request()[0])
            done.set()

        self.server.speaker = speaker
        first = threading.Thread(target=first_request)
        first.start()
        try:
            self.assertTrue(entered.wait(timeout=1))
            self.assertFalse(done.is_set())
            self.assertEqual(self.request()[0], 429)
        finally:
            release.set()
            first.join(timeout=3)
        self.assertEqual(results, [200])

    def test_cannot_bind_lan_address(self):
        with self.assertRaises(ValueError):
            bridge.SpeechServer(("0.0.0.0", 0), TOKEN)

    def test_client_round_trip_ignores_proxy_settings(self):
        with mock.patch.dict(os.environ, {"http_proxy": "http://127.0.0.1:1", "no_proxy": ""}):
            client.speak("round trip", TOKEN, self.url)
        self.assertEqual(self.spoken, ["round trip"])

    def test_client_rejects_invalid_urls_tokens_and_text(self):
        for url in [
            "https://example.com/say", "http://example.com/say",
            "http://127.0.0.1:1/say?x=1", "http://user@localhost/say",
            "http://localhost:99999/say", "http://localhost/other",
        ]:
            with self.subTest(url=url), self.assertRaises(ValueError):
                client.speak("test", TOKEN, url)
        for text in ["", " " * 10, "x" * 501, "\0", "\ud800"]:
            with self.assertRaises(ValueError):
                client.speak(text, TOKEN, self.url)
        with self.assertRaises(ValueError):
            client.speak("test", "wrong", self.url)
        self.assertEqual(self.spoken, [])

    def test_client_does_not_follow_redirects(self):
        calls = []

        def redirect(handler):
            calls.append(True)
            handler.send_response(302)
            handler.send_header("Location", self.url)
            handler.send_header("Content-Length", "0")
            handler.end_headers()

        with mock.patch.object(bridge.SpeechHandler, "do_POST", redirect):
            with self.assertRaises(urllib.error.HTTPError) as error:
                client.speak("test", TOKEN, self.url)
            error.exception.close()
        self.assertEqual(len(calls), 1)

    def test_client_main_reports_auth_error_without_token(self):
        with mock.patch.dict(os.environ, {"HOST_SPEECH_TOKEN": "z" * 43, "HOST_SPEECH_URL": self.url}):
            with contextlib.redirect_stderr(io.StringIO()) as output:
                result = client.main(["hello"])
        self.assertEqual(result, 1)
        self.assertIn("Authentication failed", output.getvalue())
        self.assertNotIn("z" * 43, output.getvalue())


if __name__ == "__main__":
    unittest.main()
