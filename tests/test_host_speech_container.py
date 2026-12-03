"""Opt-in integration test using the built image and mocked (silent) playback."""

import os
from pathlib import Path
import secrets
import subprocess
import sys
import threading
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from host_speech_bridge import SpeechServer


@unittest.skipUnless(
    os.environ.get("RUN_PODMAN_SPEECH_TESTS") == "1",
    "Enable explicitly after rebuilding the image and starting Podman",
)
class ContainerSpeechTests(unittest.TestCase):
    def test_installed_client_reaches_loopback_host_and_checks_auth(self):
        token = secrets.token_urlsafe(32)
        spoken = []
        server = SpeechServer(("127.0.0.1", 0), token, spoken.append)
        thread = threading.Thread(
            target=lambda: server.serve_forever(poll_interval=0.01),
            daemon=True,
        )
        thread.start()
        env = os.environ.copy()
        env["HOST_SPEECH_TOKEN"] = token
        env["HOST_SPEECH_ENABLED"] = "1"
        env["HOST_SPEECH_URL"] = (
            f"http://host.containers.internal:{server.server_port}/say"
        )
        base = [
            "podman", "run", "--rm", "--interactive", "--user", "tom",
            "--env", "HOST_SPEECH_TOKEN", "--env", "HOST_SPEECH_URL",
            "--env", "HOST_SPEECH_ENABLED",
            "localhost/toms-zshrc:latest", "host-say",
        ]
        try:
            result = subprocess.run(
                base + ["--stdin"],
                input="Container-to-Mac speech bridge test.",
                env=env, capture_output=True, text=True, timeout=50,
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(spoken, ["Container-to-Mac speech bridge test."])
            timer = subprocess.run(
                base[:-1] + ["/bin/zsh", "-ic", "figtimer -d 0 -n -s"],
                input="", env=env, capture_output=True, text=True, timeout=50,
            )
            self.assertEqual(timer.returncode, 0, timer.stderr)
            self.assertEqual(spoken[1:], ["0", "count down complete"])
            env["HOST_SPEECH_TOKEN"] = secrets.token_urlsafe(32)
            denied = subprocess.run(
                base + ["Unauthorized request"],
                env=env, capture_output=True, text=True, timeout=50,
            )
            self.assertNotEqual(denied.returncode, 0)
            self.assertIn("Authentication failed", denied.stderr)
            self.assertEqual(len(spoken), 3)
        finally:
            server.shutdown()
            server.server_close()
            thread.join(timeout=2)


if __name__ == "__main__":
    unittest.main()
