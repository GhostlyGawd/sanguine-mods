#!/usr/bin/env python3
"""Run the advisory Sanguine Adaptation Redscript API-contract checks."""

from __future__ import annotations

import argparse
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import urllib.request


SCRIPT_PATH = Path(__file__).resolve()


@dataclass(frozen=True)
class CompileCase:
    name: str
    source: Path
    should_compile: bool


@dataclass(frozen=True)
class CompileResult:
    name: str
    passed: bool
    compiled: bool
    returncode: int
    output: str


def find_contract_root() -> Path:
    """Find the repository or extracted source-kit root."""
    for candidate in (SCRIPT_PATH.parents[1], SCRIPT_PATH.parent):
        if (candidate / "config" / "redscript-contract.json").is_file():
            return candidate
    raise FileNotFoundError("config/redscript-contract.json was not found")


def sha256(path: Path) -> str:
    """Return a lowercase SHA-256 digest."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load_json(path: Path) -> dict:
    """Load one UTF-8 JSON object."""
    value = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(value, dict):
        raise ValueError(f"expected a JSON object: {path}")
    return value


def download_verified(url: str, destination: Path, expected_digest: str) -> None:
    """Download one pinned asset and replace no verified existing file."""
    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = destination.with_suffix(destination.suffix + ".download")
    try:
        with urllib.request.urlopen(url, timeout=30) as response:
            temporary.write_bytes(response.read())
        actual = sha256(temporary)
        if actual != expected_digest:
            raise ValueError(
                f"download digest mismatch for {destination.name}: "
                f"expected {expected_digest}, got {actual}"
            )
        temporary.replace(destination)
    finally:
        temporary.unlink(missing_ok=True)


def resolve_tool(
    tool_directory: Path,
    description: dict,
    prepare: bool,
) -> Path:
    """Resolve and verify one pinned compiler asset."""
    path = tool_directory / description["asset"]
    if not path.is_file():
        if not prepare:
            raise FileNotFoundError(
                f"missing {path}; rerun with --prepare to download pinned tools"
            )
        download_verified(description["url"], path, description["sha256"])
    actual = sha256(path)
    if actual != description["sha256"]:
        raise ValueError(
            f"digest mismatch for {path.name}: "
            f"expected {description['sha256']}, got {actual}"
        )
    return path


def sanitize_output(
    output: str,
    contract_root: Path,
    work_directory: Path,
    game_bundle: Path | None,
) -> str:
    """Replace local paths in compiler output before display."""
    replacements = {
        str(contract_root): "<contract-root>",
        str(work_directory): "<contract-work>",
    }
    if game_bundle is not None:
        replacements[str(game_bundle)] = "<game-bundle>"
        replacements[str(game_bundle.parent)] = "<game-cache>"
    sanitized = output
    for original, replacement in sorted(
        replacements.items(), key=lambda item: len(item[0]), reverse=True
    ):
        sanitized = sanitized.replace(original, replacement)
        sanitized = sanitized.replace(original.replace("\\", "/"), replacement)
    return sanitized


def run_compile_case(
    compiler: Path,
    bundle: Path,
    case: CompileCase,
    work_directory: Path,
    timeout_seconds: int,
    contract_root: Path,
    game_bundle: Path | None = None,
) -> CompileResult:
    """Compile one source root and compare artifact creation with expectation."""
    output_bundle = work_directory / f"{case.name}.redscripts"
    command = [
        str(compiler),
        "compile",
        "-s",
        str(case.source),
        "-b",
        str(bundle),
        "-o",
        str(output_bundle),
    ]
    try:
        completed = subprocess.run(
            command,
            check=False,
            capture_output=True,
            text=True,
            timeout=timeout_seconds,
        )
        compiled = output_bundle.is_file()
        passed = completed.returncode == 0 and compiled == case.should_compile
        output = sanitize_output(
            completed.stdout + completed.stderr,
            contract_root,
            work_directory,
            game_bundle,
        )
        return CompileResult(
            case.name,
            passed,
            compiled,
            completed.returncode,
            output,
        )
    except subprocess.TimeoutExpired as error:
        captured = (error.stdout or "") + (error.stderr or "")
        if isinstance(captured, bytes):
            captured = captured.decode("utf-8", errors="replace")
        output = sanitize_output(
            captured + f"\ncompiler timed out after {timeout_seconds} seconds\n",
            contract_root,
            work_directory,
            game_bundle,
        )
        return CompileResult(case.name, False, False, 124, output)


def print_results(results: list[CompileResult], mode: str) -> bool:
    """Print bounded local results and return the aggregate state."""
    passed = all(result.passed for result in results)
    for result in results:
        state = "PASS" if result.passed else "FAIL"
        artifact = "created" if result.compiled else "not-created"
        print(f"{state} {result.name}: artifact={artifact}")
        if not result.passed and result.output:
            lines = result.output.strip().splitlines()
            print("\n".join(lines[-80:]))
    print(f"{'PASS' if passed else 'FAIL'} {mode}")
    return passed


def run_advisory_suite(
    contract_root: Path,
    compiler: Path,
    bootstrap_bundle: Path,
    timeout_seconds: int,
) -> bool:
    """Compile declarations, controls, and the mod against the synthetic API."""
    fixture_root = contract_root / "tools" / "redscript-contract" / "fixtures"
    declarations = (
        contract_root
        / "tools"
        / "redscript-contract"
        / "stubs"
        / "cyberpunk-2.31-api.reds"
    )
    provenance = load_json(
        contract_root / "tools" / "redscript-contract" / "provenance.json"
    )
    if sha256(declarations) != provenance["declarationSha256"]:
        raise ValueError("declaration digest does not match provenance.json")

    cases = [
        CompileCase("positive-control", fixture_root / "positive", True),
        CompileCase(
            "sanguine-adaptation",
            contract_root
            / "mods"
            / "sanguine-adaptation"
            / "r6"
            / "scripts"
            / "sanguine_adaptation",
            True,
        ),
        CompileCase("syntax-error-control", fixture_root / "syntax-error", False),
        CompileCase("type-error-control", fixture_root / "type-error", False),
        CompileCase(
            "missing-member-control", fixture_root / "missing-member", False
        ),
        CompileCase(
            "wrapped-signature-control",
            fixture_root / "wrapped-signature",
            False,
        ),
    ]

    with tempfile.TemporaryDirectory(prefix="sanguine-contract-") as temporary:
        work_directory = Path(temporary)
        api_case = CompileCase("synthetic-api", declarations.parent, True)
        api_result = run_compile_case(
            compiler,
            bootstrap_bundle,
            api_case,
            work_directory,
            timeout_seconds,
            contract_root,
        )
        if not api_result.passed:
            return print_results([api_result], "advisory-api-contract")
        api_bundle = work_directory / "synthetic-api.redscripts"
        results = [api_result]
        results.extend(
            run_compile_case(
                compiler,
                api_bundle,
                case,
                work_directory,
                timeout_seconds,
                contract_root,
            )
            for case in cases
        )
        return print_results(results, "advisory-api-contract")


def run_real_bundle_check(
    contract_root: Path,
    compiler: Path,
    game_bundle: Path,
    timeout_seconds: int,
) -> bool:
    """Compile the mod against a tester-owned game bundle without copying it."""
    if not game_bundle.is_file():
        raise FileNotFoundError(f"game bundle does not exist: {game_bundle}")
    source = (
        contract_root
        / "mods"
        / "sanguine-adaptation"
        / "r6"
        / "scripts"
        / "sanguine_adaptation"
    )
    with tempfile.TemporaryDirectory(prefix="sanguine-real-compile-") as temporary:
        work_directory = Path(temporary)
        result = run_compile_case(
            compiler,
            game_bundle,
            CompileCase("supplied-bundle-compile", source, True),
            work_directory,
            timeout_seconds,
            contract_root,
            game_bundle,
        )
        return print_results([result], "supplied-bundle-compile")


def parse_args() -> argparse.Namespace:
    """Parse command-line arguments."""
    root = find_contract_root()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--tool-directory",
        type=Path,
        default=root / ".tools" / "redscript-contract",
        help="directory for pinned compiler inputs",
    )
    parser.add_argument(
        "--prepare",
        action="store_true",
        help="download missing pinned compiler inputs from their recorded URLs",
    )
    parser.add_argument(
        "--game-bundle",
        type=Path,
        help="tester-owned final.redscripts for the separate real-bundle check",
    )
    parser.add_argument(
        "--timeout-seconds",
        type=int,
        default=30,
        help="per-compile timeout (default: 30)",
    )
    return parser.parse_args()


def main() -> int:
    """Run the selected contract mode."""
    if sys.platform != "win32":
        print(
            "This pinned checkpoint uses the official Windows redscript CLI. "
            "Run it from Windows PowerShell.",
            file=sys.stderr,
        )
        return 2

    args = parse_args()
    if args.timeout_seconds < 1 or args.timeout_seconds > 300:
        print("--timeout-seconds must be from 1 through 300", file=sys.stderr)
        return 2

    try:
        contract_root = find_contract_root()
        configuration = load_json(
            contract_root / "config" / "redscript-contract.json"
        )
        tool_directory = args.tool_directory.resolve()
        compiler = resolve_tool(
            tool_directory,
            configuration["compiler"],
            args.prepare,
        )
        bootstrap_bundle = resolve_tool(
            tool_directory,
            configuration["bootstrapBundle"],
            args.prepare,
        )
        if args.game_bundle is not None:
            passed = run_real_bundle_check(
                contract_root,
                compiler,
                args.game_bundle.resolve(),
                args.timeout_seconds,
            )
        else:
            passed = run_advisory_suite(
                contract_root,
                compiler,
                bootstrap_bundle,
                args.timeout_seconds,
            )
        return 0 if passed else 1
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(f"Contract check failed: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
