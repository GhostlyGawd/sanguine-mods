#!/usr/bin/env python3
"""Build a deterministic Sanguine Adaptation game-root ZIP archive."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import stat
import zipfile


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
MOD_ROOT = REPOSITORY_ROOT / "mods" / "sanguine-adaptation"
DEFAULT_OUTPUT = REPOSITORY_ROOT / "dist" / "sanguine-adaptation-mvp.zip"
DIAGNOSTICS_ROOT = REPOSITORY_ROOT / "tools" / "diagnostics"
DEFAULT_DIAGNOSTICS_OUTPUT = REPOSITORY_ROOT / "dist" / "sanguine-adaptation-diagnostics.zip"
DEFAULT_CONTRACT_OUTPUT = REPOSITORY_ROOT / "dist" / "sanguine-adaptation-redscript-contract.zip"
ALPHA_MANIFEST = REPOSITORY_ROOT / "config" / "alpha-compatibility.json"
ALPHA_GUIDE = REPOSITORY_ROOT / "docs" / "testing" / "ALPHA_TESTER_GUIDE.md"
ALPHA_REPORT_TEMPLATE = REPOSITORY_ROOT / "docs" / "testing" / "ALPHA_REPORT_TEMPLATE.md"
ALPHA_ARTIFACT_ID = "sanguine-adaptation-alpha-2"
DEFAULT_ALPHA_OUTPUT = REPOSITORY_ROOT / "dist" / f"{ALPHA_ARTIFACT_ID}.zip"
ALLOWED_PREFIXES = (
    "r6/scripts/sanguine_adaptation/",
    "bin/x64/plugins/cyber_engine_tweaks/mods/sanguine_adaptation/",
)
DIAGNOSTIC_PACKAGE_FILES = (
    (DIAGNOSTICS_ROOT / "Collect-SanguineDiagnostics.ps1", "Collect-SanguineDiagnostics.ps1"),
    (DIAGNOSTICS_ROOT / "SanguineDiagnostics.psm1", "SanguineDiagnostics.psm1"),
    (REPOSITORY_ROOT / "docs" / "DIAGNOSTICS.md", "DIAGNOSTICS.md"),
)
CONTRACT_PACKAGE_FILES = (
    (
        REPOSITORY_ROOT / "config" / "redscript-contract.json",
        "config/redscript-contract.json",
    ),
    (
        REPOSITORY_ROOT / "scripts" / "check_redscript_contract.py",
        "scripts/check_redscript_contract.py",
    ),
    (
        REPOSITORY_ROOT
        / "tools"
        / "redscript-contract"
        / "Invoke-SanguineContractCheck.ps1",
        "tools/redscript-contract/Invoke-SanguineContractCheck.ps1",
    ),
    (
        REPOSITORY_ROOT / "tools" / "redscript-contract" / "provenance.json",
        "tools/redscript-contract/provenance.json",
    ),
    (
        REPOSITORY_ROOT
        / "tools"
        / "redscript-contract"
        / "stubs"
        / "cyberpunk-2.31-api.reds",
        "tools/redscript-contract/stubs/cyberpunk-2.31-api.reds",
    ),
)
FIXED_TIMESTAMP = (2026, 1, 1, 0, 0, 0)


def collect_package_files(mod_root: Path = MOD_ROOT) -> list[tuple[Path, str]]:
    """Return validated source paths and normalized archive names."""
    if not mod_root.is_dir():
        raise FileNotFoundError(f"mod root does not exist: {mod_root}")

    files: list[tuple[Path, str]] = []
    for source in sorted(mod_root.rglob("*")):
        if source.is_symlink():
            raise ValueError(f"symbolic links are not permitted: {source}")
        if not source.is_file():
            continue

        resolved = source.resolve()
        if not resolved.is_relative_to(mod_root.resolve()):
            raise ValueError(f"path escapes the mod root: {source}")

        archive_name = source.relative_to(mod_root).as_posix()
        if not any(archive_name.startswith(prefix) for prefix in ALLOWED_PREFIXES):
            raise ValueError(f"file is outside an approved install root: {archive_name}")
        files.append((source, archive_name))

    if not files:
        raise ValueError("the package contains no files")
    return files


def build_package(output: Path, mod_root: Path = MOD_ROOT) -> str:
    """Write the archive and return its SHA-256 digest."""
    files = collect_package_files(mod_root)
    output = output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for source, archive_name in files:
            info = zipfile.ZipInfo(archive_name, FIXED_TIMESTAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(info, source.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)

    return hashlib.sha256(output.read_bytes()).hexdigest()


def build_diagnostics_package(output: Path) -> str:
    """Write the source-only Windows diagnostic helper archive."""
    output = output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    for source, _ in DIAGNOSTIC_PACKAGE_FILES:
        if source.is_symlink():
            raise ValueError(f"symbolic links are not permitted: {source}")
        if not source.is_file():
            raise FileNotFoundError(f"diagnostic package source does not exist: {source}")

    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for source, archive_name in DIAGNOSTIC_PACKAGE_FILES:
            info = zipfile.ZipInfo(archive_name, FIXED_TIMESTAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(
                info,
                source.read_bytes(),
                compress_type=zipfile.ZIP_DEFLATED,
                compresslevel=9,
            )

    return hashlib.sha256(output.read_bytes()).hexdigest()


def collect_contract_package_files() -> list[tuple[Path, str]]:
    """Return source-only contract files and exact archive names."""
    files = list(CONTRACT_PACKAGE_FILES)
    fixture_root = REPOSITORY_ROOT / "tools" / "redscript-contract" / "fixtures"
    for source in sorted(fixture_root.rglob("*.reds")):
        files.append(
            (
                source,
                "tools/redscript-contract/fixtures/"
                + source.relative_to(fixture_root).as_posix(),
            )
        )
    redscript_root = MOD_ROOT / "r6" / "scripts" / "sanguine_adaptation"
    for source in sorted(redscript_root.glob("*.reds")):
        files.append(
            (
                source,
                "mods/sanguine-adaptation/r6/scripts/sanguine_adaptation/"
                + source.name,
            )
        )
    return files


def build_contract_package(output: Path) -> str:
    """Write the source-only advisory and real-bundle compile helper archive."""
    output = output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    files = collect_contract_package_files()
    for source, _ in files:
        if source.is_symlink():
            raise ValueError(f"symbolic links are not permitted: {source}")
        if not source.is_file():
            raise FileNotFoundError(f"contract package source does not exist: {source}")

    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for source, archive_name in files:
            info = zipfile.ZipInfo(archive_name, FIXED_TIMESTAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(
                info,
                source.read_bytes(),
                compress_type=zipfile.ZIP_DEFLATED,
                compresslevel=9,
            )

    return hashlib.sha256(output.read_bytes()).hexdigest()


def build_alpha_kit(
    output: Path,
    mod_package: Path = DEFAULT_OUTPUT,
    diagnostics_package: Path = DEFAULT_DIAGNOSTICS_OUTPUT,
    contract_package: Path = DEFAULT_CONTRACT_OUTPUT,
) -> str:
    """Write the deterministic external alpha tester kit."""
    output = output.resolve()
    mod_package = mod_package.resolve()
    diagnostics_package = diagnostics_package.resolve()
    contract_package = contract_package.resolve()
    if output in (mod_package, diagnostics_package, contract_package):
        raise ValueError("alpha output must not overwrite a nested package")
    output.parent.mkdir(parents=True, exist_ok=True)

    source_files = (
        ALPHA_GUIDE,
        ALPHA_MANIFEST,
        ALPHA_REPORT_TEMPLATE,
        mod_package,
        diagnostics_package,
        contract_package,
    )
    for source in source_files:
        if source.is_symlink():
            raise ValueError(f"symbolic links are not permitted: {source}")
        if not source.is_file():
            raise FileNotFoundError(f"alpha kit source does not exist: {source}")

    manifest = json.loads(ALPHA_MANIFEST.read_text(encoding="utf-8"))
    if manifest.get("artifactId") != ALPHA_ARTIFACT_ID:
        raise ValueError("alpha manifest artifactId does not match the package root")

    mod_bytes = mod_package.read_bytes()
    diagnostics_bytes = diagnostics_package.read_bytes()
    contract_bytes = contract_package.read_bytes()
    checksums = (
        f"{hashlib.sha256(mod_bytes).hexdigest()}  "
        "packages/sanguine-adaptation-mvp.zip\n"
        f"{hashlib.sha256(diagnostics_bytes).hexdigest()}  "
        "packages/sanguine-adaptation-diagnostics.zip\n"
        f"{hashlib.sha256(contract_bytes).hexdigest()}  "
        "packages/sanguine-adaptation-redscript-contract.zip\n"
    ).encode("utf-8")

    entries = (
        ("START_HERE.md", ALPHA_GUIDE.read_bytes()),
        ("ALPHA_MANIFEST.json", ALPHA_MANIFEST.read_bytes()),
        ("CHECKSUMS.sha256", checksums),
        ("packages/sanguine-adaptation-mvp.zip", mod_bytes),
        ("packages/sanguine-adaptation-diagnostics.zip", diagnostics_bytes),
        ("packages/sanguine-adaptation-redscript-contract.zip", contract_bytes),
        ("reports/ALPHA_REPORT_TEMPLATE.md", ALPHA_REPORT_TEMPLATE.read_bytes()),
    )

    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for relative_name, content in entries:
            archive_name = f"{ALPHA_ARTIFACT_ID}/{relative_name}"
            info = zipfile.ZipInfo(archive_name, FIXED_TIMESTAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(
                info,
                content,
                compress_type=zipfile.ZIP_DEFLATED,
                compresslevel=9,
            )

    return hashlib.sha256(output.read_bytes()).hexdigest()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output",
        type=Path,
        default=DEFAULT_OUTPUT,
        help="archive path (default: dist/sanguine-adaptation-mvp.zip)",
    )
    parser.add_argument(
        "--diagnostics-output",
        type=Path,
        default=DEFAULT_DIAGNOSTICS_OUTPUT,
        help="diagnostic helper archive path",
    )
    parser.add_argument(
        "--contract-output",
        type=Path,
        default=DEFAULT_CONTRACT_OUTPUT,
        help="Redscript contract helper archive path",
    )
    parser.add_argument(
        "--alpha-output",
        type=Path,
        default=DEFAULT_ALPHA_OUTPUT,
        help="alpha tester kit archive path",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    digest = build_package(args.output)
    diagnostics_digest = build_diagnostics_package(args.diagnostics_output)
    contract_digest = build_contract_package(args.contract_output)
    alpha_digest = build_alpha_kit(
        args.alpha_output,
        mod_package=args.output,
        diagnostics_package=args.diagnostics_output,
        contract_package=args.contract_output,
    )
    print(f"Created {args.output.resolve()}")
    print(f"SHA-256 {digest}")
    print(f"Created {args.diagnostics_output.resolve()}")
    print(f"SHA-256 {diagnostics_digest}")
    print(f"Created {args.contract_output.resolve()}")
    print(f"SHA-256 {contract_digest}")
    print(f"Created {args.alpha_output.resolve()}")
    print(f"SHA-256 {alpha_digest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
