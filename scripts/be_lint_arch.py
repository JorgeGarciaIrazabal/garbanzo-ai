#!/usr/bin/env python3
"""Static architecture, boundary, and repo-hygiene lint gate for the backend.

Enforces invariants documented in `AGENTS.md` and `backend/AGENTS.md` that Ruff
cannot express:
1. Import-free package initializers (`app/__init__.py`, `app/db/__init__.py`,
   `app/services/__init__.py`, `app/schemas/__init__.py`, `app/topics/__init__.py`,
   `app/api/**/__init__.py`) so isolated subprocess workers never trigger
   database, conversation, or LLM provider import graphs.
2. Isolated document-worker import closure (`file_limits.py`, `document_text.py`,
   `document_extraction.py`, `document_extract_worker.py` must not import any
   other `app.*` module).
3. Test-safe DB session access: modules must never bind `async_session_maker` or
   `engine` via `from app.db.session import ...` (which defeats `conftest.py`'s
   per-test SQLite swap); use `from app.db import session as db_session` instead.
4. Layer boundaries:
   - Non-API packages (`core`, `db`, `models`, `schemas`, `services`, `topics`,
     `jobs`) must never import `app.api.*`.
   - Endpoint modules under `app/api/v1/endpoints/` must not import sibling
     endpoint modules (extract shared HTTP/SSE helpers to `app/api/` or services).
5. Ratcheted 800-line ceiling on `backend/app/**/*.py` so large modules cannot
   regrow or proliferate silently.
6. Repo hygiene:
   - Unique numeric prefixes across `backend/migrations/NNN_*.sql`.
   - Every `CLAUDE.md` is a symlink to `AGENTS.md`, and every `AGENTS.md` is
     indexed in `scripts/ai_dev/knowledge.py:DOCUMENTS`.
   - No unescaped `%` format specifiers in `ArgumentParser.add_argument(..., help=...)`
     across `scripts/ai_dev/*.py`.
"""

from __future__ import annotations

import ast
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
APP_DIR = ROOT / "backend" / "app"
MIGRATIONS_DIR = ROOT / "backend" / "migrations"
AI_DEV_DIR = ROOT / "scripts" / "ai_dev"

DEFAULT_MAX_LINES = 800

# Ratcheted ceilings for the 5 remaining >800-line backend modules. Lower or
# remove entries as modules are decomposed; never raise them or add new files.
LEGACY_LINE_CEILINGS: dict[str, int] = {
    "backend/app/services/chat_service.py": 1125,
    "backend/app/services/native_tools.py": 1275,
    "backend/app/services/room_chat_service.py": 1170,
    "backend/app/topics/topic_context_compiler.py": 1795,
    "backend/app/topics/topic_ingestion_service.py": 865,
}

# Only ORM model registration and the internal consolidation subpackage facade
# may carry imports in `__init__.py`.
ALLOWED_NONEMPTY_INIT_FILES: frozenset[str] = frozenset(
    {
        "backend/app/models/__init__.py",
        "backend/app/topics/consolidation/__init__.py",
    }
)

DOCUMENT_WORKER_MODULES: tuple[str, ...] = (
    "file_limits.py",
    "services/document_text.py",
    "services/document_extraction.py",
    "services/document_extract_worker.py",
)

DOCUMENT_WORKER_ALLOWED_APP_IMPORTS: frozenset[str] = frozenset(
    {
        "app",
        "app.file_limits",
        "app.services",
        "app.services.document_text",
        "app.services.document_extraction",
        "app.services.document_extract_worker",
    }
)

_UNESCAPED_PERCENT_RE = re.compile(r"(?<!%)%(?!%)")


def _iter_imported_modules(tree: ast.AST) -> list[tuple[int, str, set[str]]]:
    """Return `(lineno, module_path, imported_names)` for all imports in `tree`."""
    found: list[tuple[int, str, set[str]]] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                found.append((node.lineno, alias.name, set()))
        elif isinstance(node, ast.ImportFrom) and node.module:
            names = {alias.name for alias in node.names}
            found.append((node.lineno, node.module, names))
    return found


def check_init_and_worker_isolation() -> list[str]:
    errors: list[str] = []
    for init_path in sorted(APP_DIR.rglob("__init__.py")):
        rel = init_path.relative_to(ROOT).as_posix()
        if rel in ALLOWED_NONEMPTY_INIT_FILES:
            continue
        tree = ast.parse(init_path.read_text(encoding="utf-8"), filename=rel)
        imports = [
            n for n in tree.body if isinstance(n, (ast.Import, ast.ImportFrom))
        ]
        if imports:
            errors.append(
                f"{rel}: package __init__.py must stay import-free "
                "(import symbols from their owning modules instead)"
            )

    for mod_rel in DOCUMENT_WORKER_MODULES:
        path = APP_DIR / mod_rel
        rel = path.relative_to(ROOT).as_posix()
        tree = ast.parse(path.read_text(encoding="utf-8"), filename=rel)
        for lineno, mod, _ in _iter_imported_modules(tree):
            if (mod == "app" or mod.startswith("app.")) and (
                mod not in DOCUMENT_WORKER_ALLOWED_APP_IMPORTS
            ):
                errors.append(
                    f"{rel}:{lineno}: isolated document worker module must not import '{mod}'"
                )
    return errors


def check_session_and_layer_boundaries() -> list[str]:
    errors: list[str] = []
    for path in sorted(APP_DIR.rglob("*.py")):
        rel = path.relative_to(ROOT).as_posix()
        app_rel = path.relative_to(APP_DIR).as_posix()
        tree = ast.parse(path.read_text(encoding="utf-8"), filename=rel)

        for lineno, mod, names in _iter_imported_modules(tree):
            forbidden_session = names & {"async_session_maker", "engine"}
            if mod == "app.db.session" and forbidden_session:
                joined = ", ".join(sorted(forbidden_session))
                errors.append(
                    f"{rel}:{lineno}: do not import {joined} directly from app.db.session "
                    "(use `from app.db import session as db_session` so conftest SQLite swaps apply)"
                )

            if app_rel != "main.py" and not app_rel.startswith("api/"):
                if mod == "app.api" or mod.startswith("app.api."):
                    errors.append(
                        f"{rel}:{lineno}: non-API module must not import API layer '{mod}'"
                    )

            if app_rel.startswith("api/v1/endpoints/") and (
                mod.startswith("app.api.v1.endpoints.")
            ):
                errors.append(
                    f"{rel}:{lineno}: endpoint must not import sibling endpoint '{mod}' "
                    "(extract shared helpers to app/api/ or app/services/)"
                )
    return errors


def check_file_sizes() -> list[str]:
    errors: list[str] = []
    for rel in sorted(LEGACY_LINE_CEILINGS):
        if not (ROOT / rel).is_file():
            errors.append(f"LEGACY_LINE_CEILINGS contains missing file '{rel}'")

    for path in sorted(APP_DIR.rglob("*.py")):
        rel = path.relative_to(ROOT).as_posix()
        line_count = sum(1 for _ in path.open(encoding="utf-8"))
        ceiling = LEGACY_LINE_CEILINGS.get(rel, DEFAULT_MAX_LINES)
        if line_count > ceiling:
            errors.append(
                f"{rel}: {line_count} lines exceeds ceiling of {ceiling} lines "
                "(extract cohesive helpers/services)"
            )
        elif rel in LEGACY_LINE_CEILINGS and line_count <= DEFAULT_MAX_LINES:
            errors.append(
                f"{rel}: {line_count} lines is now <= {DEFAULT_MAX_LINES}; remove it from LEGACY_LINE_CEILINGS"
            )
    return errors


def check_migrations_and_repo_hygiene() -> list[str]:
    errors: list[str] = []

    # 1. Unique migration numeric prefixes
    seen_prefixes: dict[str, str] = {}
    for mig in sorted(MIGRATIONS_DIR.glob("*.sql")):
        prefix = mig.name.split("_", 1)[0]
        if not prefix.isdigit():
            errors.append(f"backend/migrations/{mig.name}: filename must start with NNN_ numeric prefix")
            continue
        if prefix in seen_prefixes:
            errors.append(
                f"Duplicate migration number {prefix}: {seen_prefixes[prefix]} and {mig.name}"
            )
        seen_prefixes[prefix] = mig.name

    # 2. AGENTS.md <-> CLAUDE.md symlink parity & QMD index membership
    knowledge_path = AI_DEV_DIR / "knowledge.py"
    knowledge_tree = ast.parse(knowledge_path.read_text(encoding="utf-8"))
    indexed_docs: set[str] = set()
    for node in knowledge_tree.body:
        if isinstance(node, ast.Assign):
            for target in node.targets:
                if isinstance(target, ast.Name) and target.id == "DOCUMENTS":
                    if isinstance(node.value, ast.List):
                        for elt in node.value.elts:
                            if isinstance(elt, ast.Constant) and isinstance(elt.value, str):
                                indexed_docs.add(elt.value)

    def _is_ignored_tree(p: Path) -> bool:
        parts = p.relative_to(ROOT).parts
        return any(
            part.startswith(".") or part in {"node_modules", "build", "dist", "web"}
            for part in parts[:-1]
        )

    for agents_file in sorted(ROOT.rglob("AGENTS.md")):
        if _is_ignored_tree(agents_file):
            continue
        rel = agents_file.relative_to(ROOT).as_posix()
        if agents_file.is_symlink():
            errors.append(f"{rel}: AGENTS.md must be a regular file, not a symlink")
        claude_sibling = agents_file.parent / "CLAUDE.md"
        if not claude_sibling.is_symlink() or claude_sibling.readlink() != Path("AGENTS.md"):
            errors.append(
                f"{claude_sibling.relative_to(ROOT).as_posix()}: must be a symlink -> AGENTS.md"
            )
        if rel not in indexed_docs:
            errors.append(
                f"{rel}: missing from scripts/ai_dev/knowledge.py:DOCUMENTS"
            )

    for claude_file in sorted(ROOT.rglob("CLAUDE.md")):
        if _is_ignored_tree(claude_file):
            continue
        rel = claude_file.relative_to(ROOT).as_posix()
        if not claude_file.is_symlink() or claude_file.readlink() != Path("AGENTS.md"):
            errors.append(f"{rel}: CLAUDE.md must be a symlink -> AGENTS.md")

    # 3. Unescaped % in argparse help strings under scripts/ai_dev/
    for py_path in sorted(AI_DEV_DIR.glob("*.py")):
        rel = py_path.relative_to(ROOT).as_posix()
        tree = ast.parse(py_path.read_text(encoding="utf-8"), filename=rel)
        for node in ast.walk(tree):
            if (
                isinstance(node, ast.Call)
                and isinstance(node.func, ast.Attribute)
                and node.func.attr == "add_argument"
            ):
                for kw in node.keywords:
                    if (
                        kw.arg == "help"
                        and isinstance(kw.value, ast.Constant)
                        and isinstance(kw.value.value, str)
                        and _UNESCAPED_PERCENT_RE.search(kw.value.value)
                    ):
                        errors.append(
                            f"{rel}:{kw.value.lineno}: unescaped '%' in argparse help= string (use '%%')"
                        )

    return errors


def main() -> int:
    errors = [
        *check_init_and_worker_isolation(),
        *check_session_and_layer_boundaries(),
        *check_file_sizes(),
        *check_migrations_and_repo_hygiene(),
    ]
    if errors:
        print("Backend architecture lint failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("Backend architecture lint passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
