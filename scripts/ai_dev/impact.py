"""Deterministic change-impact mapper for fast agentic context, doc sync, and test selection."""

from __future__ import annotations

import subprocess
from pathlib import Path, PurePosixPath
from typing import Any

from .common import environment


def _git_changed_files(root: Path) -> list[str]:
    result = subprocess.run(
        ["git", "status", "--porcelain", "-uall"],
        cwd=root,
        env=environment(root),
        text=True,
        capture_output=True,
        check=False,
    )
    if result.returncode != 0:
        return []
    files: set[str] = set()
    for raw_line in result.stdout.splitlines():
        if len(raw_line) < 4:
            continue
        entry = raw_line[3:].strip()
        if " -> " in entry:
            entry = entry.split(" -> ", 1)[1].strip()
        entry = entry.strip('"')
        if entry:
            files.add(PurePosixPath(entry).as_posix())
    return sorted(files)


def _normalize_inputs(root: Path, paths: list[str]) -> list[str]:
    if not paths:
        return _git_changed_files(root)
    cleaned: set[str] = set()
    for raw in paths:
        p = Path(raw)
        if p.is_absolute():
            try:
                rel = p.resolve().relative_to(root.resolve()).as_posix()
            except ValueError:
                continue
        else:
            rel = PurePosixPath(raw).as_posix().lstrip("./")
        if rel:
            cleaned.add(rel)
    return sorted(cleaned)


def analyze_impact(root: Path, paths: list[str] | None = None) -> dict[str, Any]:
    """Map changed or target files to scoped docs, doc-sync reminders, focused tests, and gates."""
    changed = _normalize_inputs(root, list(paths or []))
    scoped_docs: set[str] = {"AGENTS.md"}
    doc_sync: set[str] = set()
    focused_tests: set[str] = set()
    gates: list[str] = []

    touches_backend = False
    touches_frontend = False
    touches_ai_dev = False
    touches_deploy = False
    touches_migrations = False

    be_tests_dir = root / "backend" / "tests"
    fe_tests_dir = root / "test"
    ai_tests_dir = root / "scripts" / "ai_dev" / "tests"

    for rel in changed:
        # 1. Scoped AGENTS.md routing
        if rel.startswith("backend/"):
            touches_backend = True
            scoped_docs.add("backend/AGENTS.md")
            if rel.startswith("backend/app/topics/"):
                scoped_docs.add("backend/app/topics/AGENTS.md")
        if rel.startswith(("lib/", "test/", "pubspec.")):
            touches_frontend = True
            scoped_docs.add("lib/AGENTS.md")
            if rel.startswith("lib/features/chat/"):
                scoped_docs.add("lib/features/chat/AGENTS.md")
            elif rel.startswith("lib/features/rooms/"):
                scoped_docs.add("lib/features/rooms/AGENTS.md")
            elif rel.startswith("lib/features/topics/"):
                scoped_docs.add("lib/features/topics/AGENTS.md")
        if rel.startswith(("deploy/", "scripts/deploy", "scripts/prod-")):
            touches_deploy = True
            scoped_docs.add("deploy/AGENTS.md")
        if rel.startswith("scripts/ai_dev/"):
            touches_ai_dev = True
            scoped_docs.add("docs/ai-workflow-guide.md")

        # 2. Doc-sync candidates (from AGENTS.md "Maintaining agent docs" table)
        if rel.startswith("backend/app/api/"):
            doc_sync.add("docs/api.md")
        if rel.startswith(
            ("backend/app/models/", "backend/app/topics/models.py", "backend/migrations/")
        ):
            doc_sync.add("docs/database.md")
        if rel.startswith("backend/migrations/"):
            touches_migrations = True
        if rel == "backend/app/core/config.py":
            doc_sync.add("docs/environment.md")
            doc_sync.add("deploy/.env.example")
        if rel.startswith(("backend/app/services/", "lib/features/", "lib/core/router.dart")):
            doc_sync.add("docs/architecture.md")
        if rel == "lib/l10n/app_en.arb":
            doc_sync.add("lib/l10n/app_es.arb")
        elif rel == "lib/l10n/app_es.arb":
            doc_sync.add("lib/l10n/app_en.arb")

        # 3. Focused test discovery
        p = PurePosixPath(rel)
        if rel.startswith("backend/tests/test_") and rel.endswith(".py"):
            if (root / rel).is_file():
                focused_tests.add(f"just be-test {rel.removeprefix('backend/')}")
        elif rel.startswith("backend/app/") and rel.endswith(".py") and p.stem != "__init__":
            stem = p.stem.removesuffix("_service").removesuffix("_worker").removesuffix("_job")
            if be_tests_dir.is_dir():
                for candidate in sorted(be_tests_dir.glob(f"test_*{stem}*.py")):
                    focused_tests.add(f"just be-test tests/{candidate.name}")

        if rel.startswith("test/") and rel.endswith("_test.dart"):
            if (root / rel).is_file():
                focused_tests.add(f"just fe-test {rel}")
        elif (
            rel.startswith("lib/")
            and rel.endswith(".dart")
            and not rel.endswith((".g.dart", ".freezed.dart"))
        ):
            stem = p.stem
            if fe_tests_dir.is_dir():
                for candidate in sorted(fe_tests_dir.rglob(f"*{stem}*_test.dart")):
                    focused_tests.add(f"just fe-test {candidate.relative_to(root).as_posix()}")

        if rel.startswith("scripts/ai_dev/tests/test_") and rel.endswith(".py"):
            if (root / rel).is_file():
                focused_tests.add(
                    f"python3 -m unittest {rel.removesuffix('.py').replace('/', '.')}"
                )
        elif (
            rel.startswith("scripts/ai_dev/")
            and rel.endswith(".py")
            and p.stem not in {"__init__", "__main__"}
        ):
            candidate = ai_tests_dir / f"test_{p.stem}.py"
            if candidate.is_file():
                focused_tests.add(f"python3 -m unittest scripts.ai_dev.tests.{candidate.stem}")

    if touches_backend or "scripts/be_lint_arch.py" in changed:
        gates.extend(["just be-lint", "just be-lint-arch"])
    if touches_migrations:
        gates.append("just ai-migration-smoke")
    if touches_frontend or "scripts/fe_lint_arch.py" in changed:
        gates.extend(["just fe-lint", "just fe-lint-arch"])
    if touches_ai_dev:
        gates.extend(["just ai-lint", "just ai-test"])
    if touches_deploy:
        gates.append("just deploy-test")

    # Filter out doc-sync reminders that are already among the changed files
    changed_set = set(changed)
    pending_doc_sync = sorted(d for d in doc_sync if d not in changed_set)

    return {
        "status": "ok",
        "changed_count": len(changed),
        "changed_files": changed,
        "scoped_docs": sorted(d for d in scoped_docs if (root / d).exists()),
        "doc_sync_candidates": pending_doc_sync,
        "focused_tests": sorted(focused_tests)[:25],
        "required_gates": gates,
    }


def handle(args) -> dict[str, Any]:
    return analyze_impact(args.root, args.paths)


def register(subparsers) -> None:
    parser = subparsers.add_parser(
        "impact",
        help="Map changed or target files to scoped AGENTS.md docs, doc syncs, and focused tests",
    )
    parser.add_argument(
        "paths",
        nargs="*",
        help="Optional repo-relative paths (defaults to git status modified/untracked files)",
    )
    parser.set_defaults(func=handle)
