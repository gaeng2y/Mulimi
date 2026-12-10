"""Exercise the Xcode Cloud tag gate with disposable local Git repositories."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

HOOK = Path(__file__).resolve().parents[2] / "ci_scripts/ci_post_xcodebuild.sh"


class ReleaseHookTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        remote = root / "remote"
        subprocess.run(["git", "init", "-q", "-b", "main", remote], check=True)
        git = ["git", "-C", str(remote), "-c", "user.email=test@example.org", "-c", "user.name=Test"]
        subprocess.run([*git, "commit", "-qm", "release", "--allow-empty"], check=True)
        subprocess.run([*git, "tag", "-a", "2.8.0", "-m", "release"], check=True)
        self.repo = root / "checkout"
        subprocess.run(["git", "clone", "-q", "--depth=1", remote.as_uri(), self.repo], check=True)
        self.hook = self.repo / "ci_scripts/ci_post_xcodebuild.sh"
        self.hook.parent.mkdir()
        shutil.copy2(HOOK, self.hook)
        tasks = self.repo / "scripts/release"
        tasks.mkdir(parents=True)
        for name in ["share-preview", "inspect-bundle"]:
            task = tasks / (name + ".sh")
            task.write_text('#!/bin/sh\necho "${0##*/} $1" >> called\n')
            task.chmod(0o755)
        stub = root / "mise"
        stub.write_text('#!/bin/sh\nshift 2\nexec "$@"\n')
        stub.chmod(0o755)
        self.export = root / "signed apps"
        self.export.mkdir()
        self.ipa = self.export / "Mulimi.ipa"
        self.ipa.touch()
        self.env = dict(PATH=str(root) + ":" + os.environ["PATH"], HOME=str(root),
                        CI_WORKFLOW="Release Distribution", CI_XCODEBUILD_ACTION="archive",
                        CI_XCODEBUILD_EXIT_CODE="0", CI_TAG="2.8.0", CI_GIT_REF="refs/tags/2.8.0",
                        CI_COMMIT=subprocess.check_output([*git, "rev-parse", "HEAD"], text=True).strip(),
                        CI_AD_HOC_SIGNED_APP_PATH=str(self.export), CI_APP_STORE_SIGNED_APP_PATH=str(self.ipa),
                        TUIST_TOKEN="fixture")
        self.git = git

    def invoke(self, **env):
        return subprocess.run([self.hook], cwd=self.repo, env={**self.env, **env},
                              capture_output=True, text=True, check=True)

    def test_tag_archive_accepts_directory_and_file(self):
        self.invoke()
        self.assertEqual((self.repo / "called").read_text().splitlines(), [
            f"share-preview.sh {self.ipa}",
            f"inspect-bundle.sh {self.ipa}",
        ])

    def test_other_runs_cannot_publish(self):
        for env in (dict(CI_TAG=""), dict(CI_GIT_REF="refs/heads/main"), dict(CI_XCODEBUILD_ACTION="test"),
                    dict(CI_XCODEBUILD_EXIT_CODE="65"), dict(CI_COMMIT="wrong"), dict(CI_WORKFLOW="PR")):
            with self.subTest(env=env):
                self.invoke(**env)
                self.assertFalse((self.repo / "called").exists())

    def test_feature_only_tag_is_skipped(self):
        subprocess.run([*self.git, "switch", "-qc", "feature"], check=True)
        subprocess.run([*self.git, "commit", "-qm", "feature", "--allow-empty"], check=True)
        subprocess.run([*self.git, "tag", "2.9.0"], check=True)
        subprocess.run(["git", "fetch", "-q", "origin", "refs/tags/2.9.0"], cwd=self.repo, check=True)
        subprocess.run(["git", "checkout", "-q", "FETCH_HEAD"], cwd=self.repo, check=True)
        sha = subprocess.check_output([*self.git, "rev-parse", "HEAD"], text=True).strip()
        self.invoke(CI_TAG="2.9.0", CI_GIT_REF="refs/tags/2.9.0", CI_COMMIT=sha)
        self.assertFalse((self.repo / "called").exists())

    def test_missing_export_or_failed_publisher_does_not_block_other_report(self):
        (self.export / "other.ipa").touch()
        result = self.invoke()
        self.assertIn("expected one exported IPA", result.stderr)
        self.assertEqual((self.repo / "called").read_text().splitlines(),
                         [f"inspect-bundle.sh {self.ipa}"])
        (self.repo / "scripts/release/share-preview.sh").write_text("#!/bin/sh\nexit 1\n")
        result = self.invoke(CI_AD_HOC_SIGNED_APP_PATH=str(self.ipa))
        self.assertIn("Retry with the same exported IPA", result.stderr)
        self.assertEqual(len((self.repo / "called").read_text().splitlines()), 2)


if __name__ == "__main__":
    unittest.main()
