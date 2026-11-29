"""Exercise the release lifecycle against a fake gh CLI; never modify GitHub."""

import copy
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/publish-vm-release.sh"
SHA = "a" * 40
TAG = "vm-123-1"


class PublishVmReleaseTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.calls_path = self.root / "calls.jsonl"
        self.release_path = self.root / "release.json"
        self.output_path = self.root / "output"
        gh = self.root / "gh"
        gh.write_text(
            """#!/usr/bin/env python3
import json
import os
from pathlib import Path
import sys

args = sys.argv[1:]
with open(os.environ["MOCK_LOG"], "a", encoding="utf-8") as calls:
    calls.write(json.dumps(args) + "\\n")
if len(args) > 1 and args[1] == os.environ.get("MOCK_FAIL_COMMAND"):
    sys.exit(1)
repo = os.environ["GH_REPO"]
if args[:2] == ["release", "view"]:
    if len(args) != 7 or args[3:] != ["--repo", repo, "--json", "isDraft,targetCommitish,assets"]:
        sys.exit("Malformed release view")
    print(Path(os.environ["MOCK_RELEASE"]).read_text(encoding="utf-8"))
elif args[:2] == ["release", "create"]:
    required = ["--repo", repo, "--target", os.environ["GITHUB_SHA"], "--draft"]
    if len(args) < 3 or any(value not in args for value in required):
        sys.exit("Malformed release create")
elif args[:2] == ["release", "upload"]:
    if len(args) != 7 or args[4:] != ["--repo", repo, "--clobber"]:
        sys.exit("Malformed release upload")
elif args[:2] == ["release", "edit"]:
    if len(args) != 7 or args[3:] != ["--repo", repo, "--draft=false", "--latest"]:
        sys.exit("Malformed release edit")
else:
    sys.exit("Unexpected gh command")
""",
            encoding="utf-8",
        )
        gh.chmod(0o755)
        self.env = os.environ | {
            "PATH": str(self.root) + os.pathsep + os.environ["PATH"],
            "GH_REPO": "PerplexSystems/nix-training",
            "GH_TOKEN": "test-token",
            "GITHUB_SHA": SHA,
            "GITHUB_RUN_ID": "123",
            "GITHUB_RUN_ATTEMPT": "1",
            "GITHUB_OUTPUT": str(self.output_path),
            "MOCK_LOG": str(self.calls_path),
            "MOCK_RELEASE": str(self.release_path),
            "MOCK_FAIL_COMMAND": "",
        }
        self.release = {
            "isDraft": True,
            "targetCommitish": SHA,
            "assets": [
                {"name": f"nix-training-{arch}.qcow2", "size": 10, "state": "uploaded"}
                for arch in ["x86_64", "aarch64"]
            ],
        }
        self.image = self.root / "nix-training-x86_64.qcow2"
        self.image.write_bytes(b"checked image")

    def run_script(
        self,
        *args: object,
        success: bool = True,
        release: dict[str, object] | None = None,
        **env: str,
    ) -> list[list[str]]:
        self.release_path.write_text(
            json.dumps(self.release if release is None else release), encoding="utf-8"
        )
        self.calls_path.write_text("", encoding="utf-8")
        self.output_path.write_text("", encoding="utf-8")
        result = subprocess.run(
            ["bash", str(SCRIPT), *map(str, args)],
            env=self.env | env,
            capture_output=True,
            text=True,
            timeout=20,
        )
        if success:
            self.assertEqual(result.returncode, 0, result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0, result.stderr)
        return [
            json.loads(line)
            for line in self.calls_path.read_text(encoding="utf-8").splitlines()
        ]

    def test_prepare_creates_draft_and_exports_attempt_specific_tag(self):
        calls = self.run_script("prepare")
        self.assertEqual(len(calls), 1)
        self.assertEqual(calls[0][:3], ["release", "create", TAG])
        self.assertIn("--draft", calls[0])
        self.assertNotIn("--latest", calls[0])
        self.assertIn(SHA, calls[0])
        self.assertEqual(self.output_path.read_text(encoding="utf-8"), f"tag={TAG}\n")

    def test_full_rerun_uses_a_new_draft(self):
        calls = self.run_script("prepare", GITHUB_RUN_ATTEMPT="2")
        self.assertEqual(calls[0][2], "vm-123-2")

    def test_failed_job_rerun_uploads_to_original_draft(self):
        calls = self.run_script("upload", TAG, "x86_64", self.image, GITHUB_RUN_ATTEMPT="2")
        self.assertEqual(calls[-1][:4], ["release", "upload", TAG, str(self.image)])
        self.assertIn("--clobber", calls[-1])
        self.assertFalse(any(call[1] == "edit" for call in calls))

    def test_upload_refuses_published_release_or_wrong_commit(self):
        for field, value in [("isDraft", False), ("targetCommitish", "b" * 40)]:
            with self.subTest(field=field):
                release = self.release | {field: value}
                calls = self.run_script("upload", TAG, "x86_64", self.image, success=False, release=release)
                self.assertFalse(any(call[1] == "upload" for call in calls))

    def test_upload_requires_matching_nonempty_image(self):
        empty = self.root / "empty/nix-training-x86_64.qcow2"
        empty.parent.mkdir()
        empty.touch()
        for arch, image in [("unknown", self.image), ("aarch64", self.image), ("x86_64", empty)]:
            with self.subTest(arch=arch, image=image):
                self.assertEqual(self.run_script("upload", TAG, arch, image, success=False), [])

    def test_publish_promotes_complete_pair(self):
        calls = self.run_script("publish", TAG)
        self.assertEqual(calls[-1][:3], ["release", "edit", TAG])
        self.assertIn("--draft=false", calls[-1])
        self.assertIn("--latest", calls[-1])

    def test_publish_rejects_missing_empty_pending_or_duplicate_assets(self):
        variants = []
        for field, value in [("size", 0), ("state", "new"), ("name", "nix-training-x86_64.qcow2")]:
            release = copy.deepcopy(self.release)
            release["assets"][1][field] = value
            variants.append(release)
        variants.append(self.release | {"assets": self.release["assets"][:1]})
        for release in variants:
            with self.subTest(assets=release["assets"]):
                calls = self.run_script("publish", TAG, success=False, release=release)
                self.assertFalse(any(call[1] == "edit" for call in calls))

    def test_publish_rejects_wrong_commit(self):
        calls = self.run_script("publish", TAG, success=False, release=self.release | {"targetCommitish": "b" * 40})
        self.assertFalse(any(call[1] == "edit" for call in calls))

    def test_published_pair_is_an_idempotent_success(self):
        calls = self.run_script("publish", TAG, release=self.release | {"isDraft": False})
        self.assertFalse(any(call[1] == "edit" for call in calls))

    def test_github_failures_stop_publishing(self):
        for command in ["view", "edit"]:
            with self.subTest(command=command):
                calls = self.run_script("publish", TAG, success=False, MOCK_FAIL_COMMAND=command)
                if command == "view":
                    self.assertFalse(any(call[1] == "edit" for call in calls))


if __name__ == "__main__":
    unittest.main()
