import os
from pathlib import Path
import plistlib
import subprocess
import tempfile
import unittest
from zipfile import ZipFile


SCRIPT = Path(__file__).resolve().parents[2] / "scripts/release/inspect-bundle.sh"


class ReleaseBundleTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        subprocess.run(["git", "init", "-q", self.root], check=True)
        subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.org",
                        "commit", "-qm", "release", "--allow-empty"], cwd=self.root, check=True)
        subprocess.run(["git", "tag", "2.8.0"], cwd=self.root, check=True)
        tool = self.root / "tuist"
        tool.write_text('#!/bin/sh\nprintf "%s\\n" "$@" > called\n')
        tool.chmod(0o755)
        self.ipa = self.root / "App Store.ipa"
        self.env = dict(os.environ, CI_TAG="2.8.0", PATH=f"{self.root}:{os.environ['PATH']}")

    def invoke(self, version="2.8.0", platform="iphoneos"):
        info = dict(CFBundleIdentifier="gaeng2y.DrinkWater", CFBundleVersion="24",
                    CFBundleShortVersionString=version, DTPlatformName=platform)
        with ZipFile(self.ipa, "w") as archive:
            archive.writestr("Payload/Mulimi.app/Info.plist", plistlib.dumps(info, fmt=plistlib.FMT_BINARY))
        return subprocess.run([SCRIPT, self.ipa], cwd=self.root, env=self.env, text=True, capture_output=True)

    def test_submits_the_exact_ipa_without_json(self):
        result = self.invoke()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((self.root / "called").read_text().splitlines(), ["inspect", "bundle", str(self.ipa)])
        self.assertIn("2.8.0 (24)", result.stdout)

    def test_wrong_version_or_simulator_is_not_submitted(self):
        for version, sdk in [("2.7.0", "iphoneos"), ("2.8.0", "iphonesimulator")]:
            with self.subTest(version=version, sdk=sdk):
                self.assertNotEqual(self.invoke(version, sdk).returncode, 0)
                self.assertFalse((self.root / "called").exists())


if __name__ == "__main__":
    unittest.main()
