"""Checks .github/workflows/publish.yml (pub.dev automated publishing). Standard library only.

Run:  python scripts/test_publish_workflow.py      (python3 on Linux/macOS)
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PUBLISH = (ROOT / ".github/workflows/publish.yml").read_text(encoding="utf-8")
CI = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf-8")


def code(text):
    """The workflow without comments."""
    return "\n".join(line.split(" #")[0].rstrip() for line in text.splitlines() if not line.lstrip().startswith("#"))


def flutter_version(text):
    return re.findall(r"flutter-version:\s*([\d.]+)", text)


class PublishWorkflowTest(unittest.TestCase):
    def test_runs_only_on_v_tags(self):
        on = code(PUBLISH).split("\non:", 1)[1].split("\npermissions:", 1)[0]
        self.assertEqual(re.sub(r"\s+", " ", on).strip(), 'push: tags: ["v*"]')

    def test_oidc_only_no_secrets(self):
        body = code(PUBLISH)
        self.assertIn("id-token: write", body)
        self.assertNotIn("secrets.", body)
        self.assertNotIn("PUB_TOKEN", body)
        self.assertNotIn("contents: write", body)
        self.assertIn("environment: pub.dev", body)
        self.assertIn("uses: dart-lang/setup-dart@v1", body)

    def test_flutter_pinned_to_the_ci_version(self):
        self.assertEqual(len(flutter_version(PUBLISH)), 1)
        self.assertEqual(flutter_version(PUBLISH), flutter_version(CI)[:1])
        self.assertEqual(set(flutter_version(CI)), set(flutter_version(PUBLISH)))

    def test_tag_check_and_tests_run_before_publishing(self):
        body = code(PUBLISH)
        order = [body.index(s) for s in ('"v$version"', "flutter pub get --enforce-lockfile", "flutter test",
                                         "flutter pub publish --force")]
        self.assertEqual(order, sorted(order))
        self.assertEqual(body.count("flutter pub publish"), 1)


if __name__ == "__main__":
    unittest.main()
