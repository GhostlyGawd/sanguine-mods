from pathlib import Path
import hashlib
import io
import importlib.util
import json
import tempfile
import unittest
import zipfile


ROOT = Path(__file__).resolve().parents[1]
PACKAGE_SCRIPT = ROOT / "scripts" / "package.py"
SPEC = importlib.util.spec_from_file_location("sanguine_package", PACKAGE_SCRIPT)
PACKAGE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(PACKAGE)


class PackageTests(unittest.TestCase):
    def test_package_contains_only_install_roots(self):
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / "mod.zip"
            PACKAGE.build_package(output)
            with zipfile.ZipFile(output) as archive:
                names = archive.namelist()

        self.assertTrue(names)
        self.assertTrue(
            all(any(name.startswith(prefix) for prefix in PACKAGE.ALLOWED_PREFIXES) for name in names)
        )
        self.assertIn(
            "r6/scripts/sanguine_adaptation/SanguineAdaptationSystem.reds",
            names,
        )
        self.assertIn(
            "bin/x64/plugins/cyber_engine_tweaks/mods/sanguine_adaptation/init.lua",
            names,
        )

    def test_package_is_deterministic(self):
        with tempfile.TemporaryDirectory() as temporary:
            first = Path(temporary) / "first.zip"
            second = Path(temporary) / "second.zip"
            PACKAGE.build_package(first)
            PACKAGE.build_package(second)
            first_digest = hashlib.sha256(first.read_bytes()).hexdigest()
            second_digest = hashlib.sha256(second.read_bytes()).hexdigest()
        self.assertEqual(first_digest, second_digest)

    def test_package_rejects_unapproved_file(self):
        with tempfile.TemporaryDirectory() as temporary:
            mod_root = Path(temporary) / "mod"
            mod_root.mkdir()
            (mod_root / "unexpected.txt").write_text("no", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "outside an approved install root"):
                PACKAGE.collect_package_files(mod_root)

    def test_diagnostics_package_is_source_only_and_deterministic(self):
        with tempfile.TemporaryDirectory() as temporary:
            first = Path(temporary) / "first.zip"
            second = Path(temporary) / "second.zip"
            PACKAGE.build_diagnostics_package(first)
            PACKAGE.build_diagnostics_package(second)
            first_digest = hashlib.sha256(first.read_bytes()).hexdigest()
            second_digest = hashlib.sha256(second.read_bytes()).hexdigest()
            with zipfile.ZipFile(first) as archive:
                names = archive.namelist()

        self.assertEqual(first_digest, second_digest)
        self.assertEqual(
            names,
            [
                "Collect-SanguineDiagnostics.ps1",
                "SanguineDiagnostics.psm1",
                "DIAGNOSTICS.md",
            ],
        )
        self.assertFalse(any(name.lower().endswith((".exe", ".dll")) for name in names))

    def test_contract_package_is_source_only_exact_and_deterministic(self):
        with tempfile.TemporaryDirectory() as temporary:
            temporary = Path(temporary)
            first = temporary / "first.zip"
            second = temporary / "second.zip"
            PACKAGE.build_contract_package(first)
            PACKAGE.build_contract_package(second)
            first_digest = hashlib.sha256(first.read_bytes()).hexdigest()
            second_digest = hashlib.sha256(second.read_bytes()).hexdigest()
            with zipfile.ZipFile(first) as archive:
                names = archive.namelist()
                packaged_system = archive.read(
                    "mods/sanguine-adaptation/r6/scripts/"
                    "sanguine_adaptation/SanguineAdaptationSystem.reds"
                )

        self.assertEqual(first_digest, second_digest)
        self.assertEqual(
            names,
            [archive_name for _, archive_name in PACKAGE.collect_contract_package_files()],
        )
        self.assertFalse(
            any(name.lower().endswith((".exe", ".dll", ".redscripts")) for name in names)
        )
        self.assertEqual(
            packaged_system,
            (
                PACKAGE.MOD_ROOT
                / "r6"
                / "scripts"
                / "sanguine_adaptation"
                / "SanguineAdaptationSystem.reds"
            ).read_bytes(),
        )

    def test_alpha_kit_is_exact_and_deterministic(self):
        with tempfile.TemporaryDirectory() as temporary:
            temporary = Path(temporary)
            mod_package = temporary / "mod.zip"
            diagnostics_package = temporary / "diagnostics.zip"
            contract_package = temporary / "contract.zip"
            first = temporary / "alpha-first.zip"
            second = temporary / "alpha-second.zip"
            PACKAGE.build_package(mod_package)
            PACKAGE.build_diagnostics_package(diagnostics_package)
            PACKAGE.build_contract_package(contract_package)
            PACKAGE.build_alpha_kit(
                first, mod_package, diagnostics_package, contract_package
            )
            PACKAGE.build_alpha_kit(
                second, mod_package, diagnostics_package, contract_package
            )

            self.assertEqual(
                hashlib.sha256(first.read_bytes()).hexdigest(),
                hashlib.sha256(second.read_bytes()).hexdigest(),
            )

            root = f"{PACKAGE.ALPHA_ARTIFACT_ID}/"
            with zipfile.ZipFile(first) as archive:
                names = archive.namelist()
                manifest = json.loads(archive.read(root + "ALPHA_MANIFEST.json"))
                checksums = archive.read(root + "CHECKSUMS.sha256").decode("utf-8")
                nested_mod = archive.read(root + "packages/sanguine-adaptation-mvp.zip")
                nested_diagnostics = archive.read(
                    root + "packages/sanguine-adaptation-diagnostics.zip"
                )
                nested_contract = archive.read(
                    root + "packages/sanguine-adaptation-redscript-contract.zip"
                )

        self.assertEqual(
            names,
            [
                root + "START_HERE.md",
                root + "ALPHA_MANIFEST.json",
                root + "CHECKSUMS.sha256",
                root + "packages/sanguine-adaptation-mvp.zip",
                root + "packages/sanguine-adaptation-diagnostics.zip",
                root + "packages/sanguine-adaptation-redscript-contract.zip",
                root + "reports/ALPHA_REPORT_TEMPLATE.md",
            ],
        )
        self.assertEqual(manifest["artifactId"], PACKAGE.ALPHA_ARTIFACT_ID)
        self.assertEqual(manifest["readiness"], "pre-alpha-compile-test")
        self.assertEqual(manifest["stageA"], "not-run")
        self.assertEqual(manifest["stageB"], "locked")
        self.assertEqual(
            manifest["target"],
            {
                "platform": "Windows PC",
                "cyberpunk": "2.31",
                "redscript": "0.5.31",
                "red4ext": "1.30.0",
                "cet": "1.37.1",
                "phantomLiberty": "not-required",
            },
        )
        self.assertIn(
            hashlib.sha256(nested_mod).hexdigest()
            + "  packages/sanguine-adaptation-mvp.zip",
            checksums,
        )
        self.assertIn(
            hashlib.sha256(nested_diagnostics).hexdigest()
            + "  packages/sanguine-adaptation-diagnostics.zip",
            checksums,
        )
        self.assertIn(
            hashlib.sha256(nested_contract).hexdigest()
            + "  packages/sanguine-adaptation-redscript-contract.zip",
            checksums,
        )
        with zipfile.ZipFile(io.BytesIO(nested_mod)) as archive:
            self.assertFalse(
                any(name.lower().endswith((".exe", ".dll")) for name in archive.namelist())
            )
        with zipfile.ZipFile(io.BytesIO(nested_diagnostics)) as archive:
            self.assertFalse(
                any(name.lower().endswith((".exe", ".dll")) for name in archive.namelist())
            )
        with zipfile.ZipFile(io.BytesIO(nested_contract)) as archive:
            self.assertFalse(
                any(
                    name.lower().endswith((".exe", ".dll", ".redscripts"))
                    for name in archive.namelist()
                )
            )

    def test_alpha_kit_rejects_missing_nested_package(self):
        with tempfile.TemporaryDirectory() as temporary:
            temporary = Path(temporary)
            diagnostics_package = temporary / "diagnostics.zip"
            contract_package = temporary / "contract.zip"
            PACKAGE.build_diagnostics_package(diagnostics_package)
            PACKAGE.build_contract_package(contract_package)
            with self.assertRaisesRegex(FileNotFoundError, "alpha kit source"):
                PACKAGE.build_alpha_kit(
                    temporary / "alpha.zip",
                    temporary / "missing-mod.zip",
                    diagnostics_package,
                    contract_package,
                )

    def test_alpha_kit_rejects_nested_package_output_collision(self):
        with tempfile.TemporaryDirectory() as temporary:
            temporary = Path(temporary)
            mod_package = temporary / "mod.zip"
            diagnostics_package = temporary / "diagnostics.zip"
            contract_package = temporary / "contract.zip"
            PACKAGE.build_package(mod_package)
            PACKAGE.build_diagnostics_package(diagnostics_package)
            PACKAGE.build_contract_package(contract_package)
            with self.assertRaisesRegex(ValueError, "must not overwrite"):
                PACKAGE.build_alpha_kit(
                    mod_package,
                    mod_package,
                    diagnostics_package,
                    contract_package,
                )


if __name__ == "__main__":
    unittest.main()
