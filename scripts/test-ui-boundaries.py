#!/usr/bin/env python3
"""Regression fixtures for imports and manifests; does not edit the workspace."""

import importlib.util
from pathlib import Path
import tempfile
import sys
import unittest

sys.dont_write_bytecode = True

spec = importlib.util.spec_from_file_location("ui_boundaries", Path(__file__).with_name("check-ui-boundaries.py"))
checker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)


class UIBoundaryTests(unittest.TestCase):
    def inspect(self, path, content):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            file = root / path
            file.parent.mkdir(parents=True)
            file.write_text(content)
            return checker.check(root)

    def manifest(self, target, dependency):
        return f'''.target(
            name: "{target}",
            product: .framework,
            sources: ["Sources/**"],
            dependencies: [
                .project(
                    target: "{dependency}",
                    path: .relativeToRoot("Project/Shared/{dependency}")
                )
            ]
        )'''

    def test_valid_ui_layers(self):
        self.assertEqual(self.inspect("Project/Shared/MulimiUISystem/Project.swift",
                                     self.manifest("MulimiUISystemImplement", "DesignSystemFoundationImplement")), [])
        self.assertEqual(self.inspect("Project/Shared/MulimiUISystem/Sources/Theme.swift",
                                     "internal import DesignSystemFoundationImplement\nimport SwiftUI"), [])
        self.assertEqual(self.inspect("Project/Shared/DesignSystemFoundation/Sources/Tokens.swift",
                                     "import SwiftUI"), [])

    def test_consumer_direct_imports(self):
        for path in ("App/Sources/App.swift", "Features/Hydration/Presentation/Sources/View.swift"):
            for prefix in ("import", "@_exported import", "internal import", "import struct"):
                with self.subTest(path=path, prefix=prefix):
                    self.assertTrue(self.inspect("Project/" + path, prefix + " DesignSystemFoundationImplement"))

    def test_reverse_imports(self):
        for module, imported in (("DesignSystemFoundationImplement", "MulimiUISystemImplement"),
                                 ("DesignSystemFoundationImplement", "AccountDomain"),
                                 ("MulimiUISystemImplement", "Localization"),
                                 ("MulimiUISystemImplement", "MulimiNavigation"),
                                 ("MulimiUISystemImplement", "HydrationData")):
            with self.subTest(module=module, imported=imported):
                self.assertTrue(self.inspect(f"Project/Shared/{module.removesuffix('Implement')}/Sources/UI.swift", "import " + imported))

    def test_domain_imports(self):
        for module in checker.UI_MODULES:
            self.assertTrue(self.inspect("Project/Features/Hydration/Domain/Sources/Entity.swift", "import " + module))

    def test_manifest_boundaries(self):
        for target, dependency in (("Mulimi", "DesignSystemFoundationImplement"),
                                   ("HydrationPresentation", "DesignSystemFoundationImplement"),
                                   ("DesignSystemFoundationImplement", "MulimiUISystemImplement"),
                                   ("MulimiUISystemImplement", "Localization"),
                                   ("MulimiUISystemImplement", "HydrationDomain"),
                                   ("HydrationDomain", "MulimiUISystemImplement"),
                                   ("HydrationDomain", "DesignSystemFoundationImplement"),
                                   ("ChallengePresentation", "DesignSystem")):
            with self.subTest(target=target, dependency=dependency):
                self.assertTrue(self.inspect("Project/Features/Hydration/Project.swift",
                                             self.manifest(target, dependency)))

    def test_local_target_dependency(self):
        source = '.target(name: "HydrationDomain", product: .framework, dependencies: [.target(name: "MulimiUISystemImplement")])'
        self.assertTrue(self.inspect("Project/Features/Hydration/Project.swift", source))

    def test_migrated_feature_dependencies(self):
        path = "Project/Features/HydrationReminder/Project.swift"
        contract = self.manifest("HydrationReminderInterface", "HydrationReminderModel")
        for target, dependency, allowed in (
            ("HydrationReminderImplement", "HydrationReminderInterface", True),
            ("HydrationReminderDomainImplement", "HydrationReminderInterface", False),
            ("HydrationReminderModel", "HydrationReminderInterface", False),
            ("HydrationReminderPresentation", "HydrationReminderDataImplement", False),
            ("HydrationReminderImplement", "HydrationReminderTesting", False),
            ("Mulimi", "DependencyInjectionPreview", False),
            ("HydrationReminderImplementTests", "HydrationReminderTesting", True),
        ):
            with self.subTest(target=target, dependency=dependency):
                errors = self.inspect(path, contract + "\n" + self.manifest(target, dependency))
                self.assertEqual(not errors, allowed)

    def test_migrated_source_roles(self):
        for directory, imported in (
            ("Model", "HealthKit"),
            ("Interface", "Localization"),
            ("Implement/Domain", "UserNotifications"),
            ("Implement/Presentation", "OtherImplement"),
            ("Implement/Presentation", "HydrationReminderTesting"),
        ):
            with self.subTest(directory=directory, imported=imported):
                path = f"Project/Features/HydrationReminder/{directory}/Sources/File.swift"
                self.assertTrue(self.inspect(path, "import " + imported))

    def test_legacy_consumer_of_migrated_feature(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Project/Features/HydrationReminder/Implement").mkdir(parents=True)
            account = root / "Project/Features/Account"
            account.mkdir()
            (account / "Project.swift").write_text(self.manifest("AccountPresentation", "HydrationReminderImplement"))
            (account / "View.swift").write_text("import HydrationReminderImplement")
            self.assertEqual(len(checker.check(root)), 2)

    def test_feature_sources_need_their_role_target(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            feature = root / "Project/Features/Account"
            (feature / "Implement").mkdir(parents=True)
            (feature / "Project.swift").write_text(self.manifest("AccountDomain", "AccountModel"))
            self.assertTrue(any("AccountImplement" in error for error in checker.check(root)))

    def test_comments_and_strings_are_not_imports(self):
        source = '// import DesignSystemFoundationImplement\n/* import DesignSystem */\nlet text = "import MulimiUISystemImplement"'
        self.assertEqual(self.inspect("Project/Features/Hydration/Domain/Sources/Entity.swift", source), [])


if __name__ == "__main__":
    unittest.main()
