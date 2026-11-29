"""Check bounded HTTP polling and failure diagnostics without booting a VM."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
HTTP_HELPER = ROOT / "scripts/lib/wait-for-http.sh"
WEB_CHECK = ROOT / "scripts/check-web-lab.sh"
HEADING = "<h1>Version two</h1>"


class WebReadinessTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.responses = self.root / "responses.json"
        self.calls = self.root / "curl-calls.jsonl"
        self.write_command(
            "curl",
            """#!/usr/bin/env python3
import json
import os
from pathlib import Path
import sys

calls = Path(os.environ["MOCK_CURL_CALLS"])
attempt = len(calls.read_text(encoding="utf-8").splitlines()) if calls.exists() else 0
with calls.open("a", encoding="utf-8") as log:
    log.write(json.dumps(sys.argv[1:]) + "\\n")
responses = json.loads(Path(os.environ["MOCK_RESPONSES"]).read_text(encoding="utf-8"))
if not responses:
    sys.exit("MOCK_RESPONSES must not be empty")
response = responses[min(attempt, len(responses) - 1)]
print(response.get("body", ""))
print(response.get("error", ""), file=sys.stderr)
sys.exit(response.get("status", 0))
""",
        )
        # Transient cases can retry immediately; timeout cases use one probe.
        self.write_command("sleep", "#!/usr/bin/env bash\nexit 0\n")
        self.env = os.environ | {
            "PATH": str(self.bin) + os.pathsep + os.environ["PATH"],
            "MOCK_RESPONSES": str(self.responses),
            "MOCK_CURL_CALLS": str(self.calls),
        }

    def write_command(self, name: str, text: str) -> None:
        command = self.bin / name
        command.write_text(text, encoding="utf-8")
        command.chmod(0o755)

    def probe(
        self, responses: list[dict[str, object]], timeout: str = "5"
    ) -> tuple[subprocess.CompletedProcess[str], list[list[str]]]:
        self.responses.write_text(json.dumps(responses), encoding="utf-8")
        self.calls.write_text("", encoding="utf-8")
        result = subprocess.run(
            [
                "bash", "-Eeuo", "pipefail", "-c",
                'source "$1"; wait_for_http http://localhost/ "$2" "$3"',
                "_", str(HTTP_HELPER), HEADING, timeout,
            ],
            env=self.env,
            capture_output=True,
            text=True,
            timeout=10,
        )
        calls = [
            json.loads(line)
            for line in self.calls.read_text(encoding="utf-8").splitlines()
        ]
        return result, calls

    def assert_curl_call(self, call: list[str], *, max_time: str) -> None:
        self.assertEqual(
            call,
            [
                "--fail",
                "--silent",
                "--show-error",
                "--noproxy",
                "*",
                "--connect-timeout",
                "5",
                "--max-time",
                max_time,
                "http://localhost/",
            ],
        )

    def test_immediate_ready_page(self):
        result, calls = self.probe([{"body": HEADING}], timeout="0")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 1)
        self.assertIn(HEADING, result.stdout)
        self.assert_curl_call(calls[0], max_time="1")

    def test_connection_refused_then_stale_content_then_ready(self):
        result, calls = self.probe([
            {"status": 7, "error": "Connection refused"},
            {"body": "<h1>Hello, Gambiconf!</h1>"},
            {"body": HEADING},
        ])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 3)
        self.assertIn(HEADING, result.stdout)

    def test_empty_response_is_not_ready(self):
        result, calls = self.probe([{"body": ""}, {"body": HEADING}])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 2)

    def test_permanent_connection_failure_reports_last_error(self):
        result, calls = self.probe([{"status": 7, "error": "Connection refused"}], timeout="0")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(len(calls), 1)
        self.assertIn("Last curl exit status: 7", result.stderr)
        self.assertIn("Connection refused", result.stderr)

    def test_wrong_content_fails_even_with_successful_http_status(self):
        result, calls = self.probe([{"body": "Wrong generation"}], timeout="0")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(len(calls), 1)
        self.assertIn(HEADING, result.stderr)
        self.assertIn("Wrong generation", result.stderr)
        self.assertIn("Last curl exit status: 0", result.stderr)

    def test_invalid_deadline_fails_before_request(self):
        result, calls = self.probe([{"body": HEADING}], timeout="invalid")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(calls, [])
        self.assertIn("Invalid HTTP readiness timeout", result.stderr)

    def test_does_not_start_a_probe_after_deadline(self):
        self.write_command("sleep", "#!/usr/bin/env python3\nimport time\ntime.sleep(1.1)\n")
        result, calls = self.probe([{"body": "Stale page"}, {"body": HEADING}], timeout="1")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(len(calls), 1)

    def test_diagnostics_preserve_rebuild_failure_and_fixture(self):
        self.write_command("id", "#!/usr/bin/env bash\necho 0\n")
        self.write_command("uname", '#!/usr/bin/env bash\ncase "$1" in -n) echo nix-training;; -m) echo aarch64;; esac\n')
        self.write_command("nixos-rebuild", "#!/usr/bin/env bash\nexit 23\n")
        self.write_command("readlink", "#!/usr/bin/env bash\necho /nix/store/example-system\n")
        self.write_command("systemctl", "#!/usr/bin/env bash\necho MOCK_NGINX_STATUS\nexit 3\n")
        self.write_command("journalctl", "#!/usr/bin/env bash\necho MOCK_NGINX_JOURNAL\nexit 1\n")
        fixture = self.root / "07-nixos/web-server/site.json"
        fixture.parent.mkdir(parents=True)
        fixture.write_text('{"title": "Original fixture"}\n', encoding="utf-8")
        result = subprocess.run(
            ["bash", str(WEB_CHECK), str(self.root)],
            env=self.env,
            capture_output=True,
            text=True,
            timeout=10,
        )
        self.assertEqual(result.returncode, 23, result.stderr)
        self.assertIn("switching to version one", result.stderr)
        self.assertIn("MOCK_NGINX_STATUS", result.stderr)
        self.assertIn("MOCK_NGINX_JOURNAL", result.stderr)
        self.assertEqual(
            fixture.read_text(encoding="utf-8"), '{"title": "Original fixture"}\n'
        )


if __name__ == "__main__":
    unittest.main()
