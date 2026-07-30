from pathlib import Path
import hashlib
import json
import struct
import unittest


ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / "mods" / "sanguine-adaptation"
REDS = MOD / "r6" / "scripts" / "sanguine_adaptation"
CET = MOD / "bin" / "x64" / "plugins" / "cyber_engine_tweaks" / "mods" / "sanguine_adaptation"
DIAGNOSTICS = ROOT / "tools" / "diagnostics"
ALPHA_MANIFEST = ROOT / "config" / "alpha-compatibility.json"
ALPHA_GUIDE = ROOT / "docs" / "testing" / "ALPHA_TESTER_GUIDE.md"
ALPHA_REPORT = ROOT / "docs" / "testing" / "ALPHA_REPORT_TEMPLATE.md"
CONTRACT_CONFIG = ROOT / "config" / "redscript-contract.json"
CONTRACT_ROOT = ROOT / "tools" / "redscript-contract"
NEXUS_MANIFEST = ROOT / "config" / "nexus-release.json"
NEXUS_LISTING = ROOT / "docs" / "nexus" / "LISTING.md"
NEXUS_MEDIA = ROOT / "docs" / "assets" / "nexus"
NEXUS_MEDIA_PROVENANCE = ROOT / "docs" / "nexus" / "MEDIA_PROVENANCE.md"


def read(path):
    return path.read_text(encoding="utf-8")


class ContractTests(unittest.TestCase):
    def setUp(self):
        self.system = read(REDS / "SanguineAdaptationSystem.reds")
        self.attribution = read(REDS / "KillAttribution.reds")
        self.health = read(REDS / "HealthModifier.reds")
        self.init = read(CET / "init.lua")
        self.ui = read(CET / "ui.lua")
        self.config = read(CET / "config.lua")

    def test_required_source_files_exist(self):
        required = [
            REDS / "SanguineAdaptationSystem.reds",
            REDS / "KillAttribution.reds",
            REDS / "HealthModifier.reds",
            CET / "init.lua",
            CET / "config.lua",
            CET / "ui.lua",
            CET / "logging.lua",
        ]
        self.assertTrue(all(path.is_file() for path in required))

    def test_player_attribution_contract(self):
        self.assertIn("evt.instigator.IsPlayer()", self.attribution)

    def test_exclusion_contract(self):
        self.assertIn("IsCharacterPolice()", self.attribution)
        self.assertIn("IsCharacterCivilian()", self.attribution)
        self.assertIn("IsPlayerCompanion()", self.attribution)

    def test_firearm_classification_contract(self):
        self.assertIn("gamedataAttackType.Ranged", self.attribution)
        self.assertIn("SanguineKillMethod.Firearm", self.attribution)

    def test_melee_classification_contract(self):
        self.assertIn("gamedataAttackType.Melee", self.attribution)
        self.assertIn("SanguineKillMethod.Melee", self.attribution)

    def test_quickhack_classification_contract(self):
        self.assertIn("gamedataAttackType.Hack", self.attribution)
        self.assertIn("hitFlag.QuickHack", self.attribution)
        self.assertIn("SanguineKillMethod.Quickhack", self.attribution)

    def test_ambiguous_attack_fails_closed(self):
        self.assertIn("return SanguineKillMethod.Invalid;", self.attribution)

    def test_duplicate_guard_contract(self):
        self.assertIn("ArrayContains(this.m_processedVictims, victimID)", self.system)
        self.assertIn('n"duplicate_victim"', self.system)

    def test_schema_mismatch_fails_closed(self):
        self.assertIn("if !this.IsSchemaCompatible()", self.system)
        self.assertIn("return Equals(this.m_schemaVersion, 1);", self.system)

    def test_disable_retains_counters_contract(self):
        configure = self.system.split("public func Configure(", 1)[1].split("public func AttachPlayer", 1)[0]
        self.assertNotIn("m_totalKills = 0", configure)
        self.assertIn("this.RefreshHealthModifier();", configure)
        self.assertIn("if !this.m_enabled", self.system)

    def test_modifier_is_idempotent_contract(self):
        refresh = self.system.split("private func RefreshHealthModifier()", 1)[1]
        self.assertLess(refresh.index("this.RemoveHealthModifier();"), refresh.index("SanguineHealthModifier.Add"))
        self.assertIn("RemoveModifier", self.health)

    def test_reset_requires_confirmation(self):
        self.assertIn("resetArmed", self.ui)
        self.assertIn('ImGui.Button("Confirm reset")', self.ui)
        self.assertIn("callbacks.reset()", self.ui)
        self.assertIn("system:ResetProgress()", self.init)
        self.assertIn(
            'config.enabled, changed = ImGui.Checkbox("Enabled", config.enabled)',
            self.ui,
        )
        self.assertIn(
            "config.killsPerMilestone, changed = ImGui.SliderInt(",
            self.ui,
        )

    def test_death_hook_calls_wrapped_method_once(self):
        hook = self.attribution.split("@wrapMethod(NPCPuppet)", 1)[1]
        self.assertEqual(hook.count("wrappedMethod(evt)"), 1)

    def test_kill_recording_is_not_polled(self):
        update = self.init.split('registerForEvent("onUpdate"', 1)[1]
        self.assertNotIn("RecordKill", update)
        self.assertNotIn("OnDeath", update)

    def test_forbidden_capabilities_are_absent(self):
        source = "\n".join(
            read(path)
            for path in MOD.rglob("*")
            if path.is_file()
        ).lower()
        forbidden = [
            "getquestssystem",
            "setfact",
            "addtoinventory",
            "removefrominventory",
            "http://",
            "https://",
            "socket.",
            "os.execute",
        ]
        for token in forbidden:
            with self.subTest(token=token):
                self.assertNotIn(token, source)

    def test_fixture_and_lua_presets_match(self):
        fixture = json.loads(
            (ROOT / "tests" / "fixtures" / "progression-v1.json").read_text(encoding="utf-8")
        )
        for name, values in fixture["presets"].items():
            self.assertIn(name, self.config)
            for value in values.values():
                self.assertIn(f"= {value}", self.config)

    def test_documented_presets_match_fixture(self):
        fixture = json.loads(
            (ROOT / "tests" / "fixtures" / "progression-v1.json").read_text(encoding="utf-8")
        )
        documents = [
            read(ROOT / "README.md"),
            read(ROOT / "docs" / "SANGUINE_ADAPTATION.md"),
        ]
        for name, values in fixture["presets"].items():
            row = (
                f"| {name} | {values['killsPerMilestone']} | "
                f"{values['healthPerMilestone']} | {values['maximumBonus']} |"
            )
            for document in documents:
                with self.subTest(preset=name):
                    self.assertIn(row, document)

    def test_diagnostic_helper_security_contract(self):
        source = "\n".join(
            [
                read(DIAGNOSTICS / "Collect-SanguineDiagnostics.ps1"),
                read(DIAGNOSTICS / "SanguineDiagnostics.psm1"),
            ]
        )
        self.assertIn(r"r6\logs\redscript_rCURRENT.log", source)
        self.assertIn(
            r"bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log",
            source,
        )
        self.assertIn("$script:MaximumInputBytes", source)
        self.assertIn("$script:MaximumExcerptLines", source)
        self.assertIn("networkUpload = $false", source)
        self.assertIn("must be outside the game installation", source)
        for token in [
            "Invoke-WebRequest",
            "Invoke-RestMethod",
            "System.Net",
            "HttpClient",
            "Start-Process",
            "Register-ScheduledTask",
            "New-ScheduledTask",
        ]:
            with self.subTest(token=token):
                self.assertNotIn(token, source)

    def test_diagnostic_documentation_matches_delivery_boundary(self):
        readme = read(ROOT / "README.md")
        diagnostics = read(ROOT / "docs" / "DIAGNOSTICS.md")
        development = read(ROOT / "docs" / "DEVELOPMENT.md")
        self.assertIn("sanguine-adaptation-diagnostics.zip", readme)
        self.assertIn("The helper is not included in the game-file ZIP.", readme)
        self.assertIn("It does not upload the report", diagnostics)
        self.assertIn("Do not weaken the machine-wide PowerShell execution policy.", diagnostics)
        self.assertIn("The diagnostic archive is separate", development)

    def test_alpha_manifest_and_stage_authority_contract(self):
        manifest = json.loads(ALPHA_MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(manifest["schemaVersion"], 1)
        self.assertEqual(manifest["artifactId"], "sanguine-adaptation-alpha-2")
        self.assertEqual(manifest["modVersion"], "0.1.0-mvp")
        self.assertEqual(manifest["readiness"], "pre-alpha-compile-test")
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
        self.assertEqual(manifest["stageA"], "not-run")
        self.assertEqual(manifest["stageB"], "locked")

    def test_redscript_contract_is_advisory_pinned_and_source_only(self):
        configuration = json.loads(CONTRACT_CONFIG.read_text(encoding="utf-8"))
        provenance = json.loads(
            (CONTRACT_ROOT / "provenance.json").read_text(encoding="utf-8")
        )
        declarations = read(
            CONTRACT_ROOT / "stubs" / "cyberpunk-2.31-api.reds"
        )
        runner = read(ROOT / "scripts" / "check_redscript_contract.py")
        powershell_entry = read(
            CONTRACT_ROOT / "Invoke-SanguineContractCheck.ps1"
        )
        self.assertEqual(configuration["mode"], "advisory-api-contract")
        self.assertEqual(configuration["target"]["cyberpunk"], "2.31")
        self.assertEqual(configuration["target"]["redscript"], "0.5.31")
        self.assertEqual(
            configuration["compiler"]["sha256"],
            "cdcbed2e0c943322bbcbbac4a9c62ef29adc5620e4b0934f0d2a31a8282b5b62",
        )
        self.assertEqual(
            configuration["bootstrapBundle"]["sha256"],
            "16413ac7ccd89d864780a749239e1629889e07864fd984bd0a1d159d29be0d29",
        )
        self.assertIn(
            "cannot establish live game compatibility",
            " ".join(provenance["limitations"]),
        )
        self.assertNotIn("IScriptable", declarations)
        for control in [
            "positive",
            "syntax-error",
            "type-error",
            "missing-member",
            "wrapped-signature",
        ]:
            self.assertTrue((CONTRACT_ROOT / "fixtures" / control).is_dir())
        self.assertIn("urllib.request.urlopen", runner)
        self.assertIn("--prepare", runner)
        self.assertIn("--game-bundle", runner)
        self.assertIn(").ProviderPath", powershell_entry)
        self.assertNotIn(
            "urlopen",
            "\n".join(read(path) for path in MOD.rglob("*") if path.is_file()),
        )

    def test_alpha_tester_documents_fail_closed(self):
        guide = read(ALPHA_GUIDE)
        report = read(ALPHA_REPORT)
        readme = read(ROOT / "README.md")
        normalized_guide = " ".join(guide.split())
        normalized_report = " ".join(report.split())
        for version in ["2.31", "0.5.31", "1.30.0", "1.37.1"]:
            with self.subTest(version=version):
                self.assertIn(version, guide)
                self.assertIn(version, readme)
        self.assertIn("Do not enable Stage B", guide)
        self.assertIn("Stop after Stage A.", guide)
        self.assertIn("result as **blocked**", guide)
        for prohibited in [
            "save files",
            "game files",
            "raw logs",
            "`final.redscripts`",
        ]:
            with self.subTest(prohibited=prohibited):
                self.assertIn(prohibited, normalized_guide)
                self.assertIn(prohibited, normalized_report)
        self.assertIn("Owner authorization reference", report)
        self.assertIn("not-run / pass / fail / blocked", report)

    def test_nexus_public_beta_contract_is_transparent(self):
        manifest = json.loads(NEXUS_MANIFEST.read_text(encoding="utf-8"))
        listing = read(NEXUS_LISTING)
        project_spec = read(ROOT / "docs" / "PROJECT_SPEC.md")
        self.assertEqual(manifest["schemaVersion"], 1)
        self.assertEqual(
            manifest["artifactId"], "sanguine-adaptation-0.1.0-beta"
        )
        self.assertEqual(manifest["modVersion"], "0.1.0")
        self.assertEqual(manifest["readiness"], "experimental-public-beta")
        self.assertEqual(
            manifest["mainFile"], "Sanguine-Adaptation-0.1.0-beta.zip"
        )
        self.assertEqual(
            manifest["mainFileSha256"],
            "d8b5a1ba5975401127d9e95e384ac1312885f254f6201fd1365bb606625bf5be",
        )
        self.assertEqual(
            manifest["validation"],
            {
                "offlineDeterministicTests": "passed",
                "advisoryApiContract": "passed",
                "maintainerGameCompile": "not-run",
                "maintainerStartup": "not-run",
                "maintainerGameplay": "not-run",
            },
        )
        self.assertFalse(manifest["feedback"]["automaticTelemetry"])
        for statement in [
            "experimental public beta",
            "does not have a Cyberpunk 2077 installation",
            "Nexus **Posts** tab",
            "contains no telemetry",
            "Use a disposable save first",
        ]:
            with self.subTest(statement=statement):
                self.assertIn(statement, listing)
        self.assertIn(
            "owner authorized Nexus page creation", project_spec
        )

    def test_nexus_media_is_versioned_and_disclosed(self):
        expected_hashes = {
            "sanguine-adaptation-hero.png":
                "dec1f59486466d461d5a0673ea0dbcc13747daa6498b2352b842ff817fb757e5",
            "sanguine-adaptation-progression.png":
                "06dfe543d05cdc00ea37bf89a11581e87c135deaa5272a38ea41f52b031c24e8",
            "sanguine-adaptation-public-beta.png":
                "09e22fd93a1200d858f15a9bdc1d1aa591286d053a06d5bf3101688420747c0d",
            "sanguine-adaptation-settings-preview.png":
                "376158e598da248fac91cf4244bfd0ae87e59557237b85e61741d14518d4d8d1",
        }
        provenance = read(NEXUS_MEDIA_PROVENANCE)
        normalized_provenance = " ".join(provenance.split())
        for filename, expected_hash in expected_hashes.items():
            with self.subTest(filename=filename):
                path = NEXUS_MEDIA / filename
                data = path.read_bytes()
                self.assertEqual(data[:8], b"\x89PNG\r\n\x1a\n")
                self.assertEqual(struct.unpack(">II", data[16:24]), (1920, 1080))
                self.assertEqual(hashlib.sha256(data).hexdigest(), expected_hash)
                self.assertIn(filename, provenance)
                self.assertIn(expected_hash, provenance)
        self.assertIn("not in-game screenshots", provenance)
        self.assertIn(
            "No Money On Kill image was copied", normalized_provenance
        )

    def test_repository_git_policy_preserves_authority_and_work(self):
        policy = read(ROOT / "AGENTS.md")
        project_spec = read(ROOT / "docs" / "PROJECT_SPEC.md")
        workpad = read(ROOT / "docs" / "WORKPAD.md")
        self.assertIn("Policy version: `1.0.0`", policy)
        self.assertIn("Branch prefix", policy)
        self.assertIn("`agent/`", policy)
        self.assertIn("identity guard before every commit and", policy)
        self.assertIn("Never bypass hooks", policy)
        self.assertIn("contains no unique work", policy)
        self.assertIn("Do not merge", workpad)
        self.assertIn("feature-branch commits and pushes are authorized", project_spec)


if __name__ == "__main__":
    unittest.main()
