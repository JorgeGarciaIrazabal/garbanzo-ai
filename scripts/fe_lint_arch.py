#!/usr/bin/env python3
"""Static architecture and localization lint gate for the Flutter frontend.

Enforces invariants that `flutter analyze` does not check:
1. Localization parity & hygiene: `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`
   must define the exact same message keys, matching ICU `{placeholder}` names,
   and zero unreferenced keys across `lib/`, `test/`, and `integration_test/`.
2. UI layer & cross-feature boundaries (including conditional import URIs):
   - `lib/core/` must not import `lib/features/` (except `router.dart` and
     `auth_state.dart`'s logout push-token cleanup).
   - `models/`, `services/`, and `providers/` must never import `widgets/` or
     `pages/` (data/state layers stay independent of Flutter widget trees).
   - Features must never import another feature's `pages/` (route wiring lives
     in `lib/core/router.dart`).
   - Cross-feature `widgets/` imports are restricted to documented shared UI
     surfaces; genuinely generic primitives belong in `lib/core/widgets/`.
   - Raw `Dio()` construction is restricted to `ApiClient` and explicit
     unauthenticated external/blob transport helpers.
   - `try { context.read<T>(); } catch` fallbacks are forbidden; optional
     ancestor lookups must use `context.read<T?>()`.
3. Reachability & file-size ceiling:
   - Every non-generated `lib/**/*.dart` file must be transitively reachable
     from `lib/main.dart`.
   - Every non-generated `lib/**/*.dart` file must stay at or below
     `DEFAULT_MAX_LINES` (800), with no stale entries in allowlists/ceilings.
"""

from __future__ import annotations

import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
LIB_DIR = ROOT / "lib"
FEATURES_DIR = LIB_DIR / "features"
EN_ARB = LIB_DIR / "l10n" / "app_en.arb"
ES_ARB = LIB_DIR / "l10n" / "app_es.arb"

DEFAULT_MAX_LINES = 800

# Ratcheted ceilings for legacy files over 800 lines. Currently zero exceptions!
LEGACY_LINE_CEILINGS: dict[str, int] = {}

ALLOWED_CORE_TO_FEATURE_IMPORTS: dict[str, frozenset[str]] = {
    "lib/core/auth_state.dart": frozenset(
        {"features/notifications/services/push_service.dart"}
    ),
}

# Shared feature widget subtrees intentionally reused by sibling features
# (e.g. rooms reusing chat composer/message building blocks).
ALLOWED_CROSS_FEATURE_WIDGET_PREFIXES: tuple[str, ...] = (
    "features/chat/widgets/input/",
    "features/chat/widgets/message/",
    "features/mentions/widgets/",
)

ALLOWED_CROSS_FEATURE_WIDGET_FILES: frozenset[str] = frozenset(
    {
        "features/admin/widgets/mcp_server_dialog.dart",
        "features/chat/widgets/tool_bubble_widget.dart",
        "features/folders/widgets/chat_folder_attachments.dart",
        "features/folders/widgets/folder_download_button.dart",
        "features/friends/widgets/friend_picker_field.dart",
        "features/friends/widgets/share_with_friend_dialog.dart",
        "features/microapps/widgets/micro_app_panel.dart",
        "features/reports/widgets/submit_report_dialog.dart",
        "features/rooms/widgets/create_room_dialog.dart",
        "features/rooms/widgets/room_chat_view.dart",
        "features/rooms/widgets/rooms_list_view.dart",
        "features/settings/widgets/settings_drawer.dart",
        "features/topics/widgets/active_context_panel.dart",
        "features/topics/widgets/topic_context_empty_state.dart",
        "features/topics/widgets/topic_greeting_card.dart",
        "features/topics/widgets/topic_landing.dart",
    }
)

# Files permitted to construct raw `Dio()` instances (authenticated backend API
# calls must go through `ApiClient` in `lib/core/api_client.dart`).
DIO_CLIENT_ALLOWLIST: frozenset[str] = frozenset(
    {
        "lib/core/api_client.dart",
        "lib/core/error_reporter.dart",
        "lib/features/chat/widgets/input/voice_recording_helper_stub.dart",
        "lib/features/settings/services/update_installer.dart",
        "lib/features/settings/services/update_service.dart",
    }
)

_DIRECTIVE_RE = re.compile(r"^\s*(import|export|part)\s+([^;]+);", re.MULTILINE)
_URI_TOKEN_RE = re.compile(r"""['"]([^'"]+)['"]""")
_IDENT_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
_DART_IDENT_SCAN_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*\b")
_DIO_CTOR_RE = re.compile(r"\bDio\s*\(")
_TRY_CONTEXT_READ_RE = re.compile(
    r"try\s*\{\s*(?:return\s+|(?:final\s+|var\s+)?\w+\s*=\s*)?context\.read<[^>]+>\(\)\s*;\s*\}\s*catch",
    re.DOTALL,
)


def _is_generated_dart(rel: str) -> bool:
    return (
        rel.startswith("lib/l10n/gen/")
        or rel.endswith(".freezed.dart")
        or rel.endswith(".g.dart")
    )


def _iter_directive_uris(content: str) -> list[tuple[str, str]]:
    """Yield `(directive_kind, uri)` pairs, including conditional `if (...)` URIs."""
    results: list[tuple[str, str]] = []
    for match in _DIRECTIVE_RE.finditer(content):
        stmt = match.group(0).lstrip()
        if stmt.startswith("part of "):
            continue
        kind = match.group(1)
        for uri in _URI_TOKEN_RE.findall(match.group(2)):
            results.append((kind, uri))
    return results


def _resolve_package_rel(src: Path, uri: str) -> str | None:
    """Return path relative to `lib/` when `uri` targets an internal library."""
    if uri.startswith("dart:"):
        return None
    if uri.startswith("package:garbanzo_ai/"):
        return uri.removeprefix("package:garbanzo_ai/")
    if uri.startswith("package:"):
        return None
    resolved = (src.parent / uri).resolve()
    if resolved.is_relative_to(LIB_DIR.resolve()):
        return resolved.relative_to(LIB_DIR.resolve()).as_posix()
    return None


def _extract_icu_placeholders(text: str) -> set[str]:
    """Extract ICU message parameter names, handling nested plural/select forms."""
    found: set[str] = set()
    n = len(text)

    def parse_segment(start: int, stop_on_close: bool) -> int:
        i = start
        while i < n:
            ch = text[i]
            if stop_on_close and ch == "}":
                return i + 1
            if ch == "{":
                i = parse_placeholder(i + 1)
                continue
            i += 1
        return i

    def parse_placeholder(start: int) -> int:
        comma = text.find(",", start)
        close = text.find("}", start)
        if close == -1:
            return n
        if comma == -1 or close < comma:
            token = text[start:close].strip()
            if _IDENT_RE.match(token):
                found.add(token)
            return close + 1
        token = text[start:comma].strip()
        if _IDENT_RE.match(token):
            found.add(token)
        i = comma + 1
        while i < n:
            if text[i] == "}":
                return i + 1
            if text[i] == "{":
                i = parse_segment(i + 1, stop_on_close=True)
            else:
                i += 1
        return n

    parse_segment(0, stop_on_close=False)
    return found


def check_arb_parity_and_usage() -> list[str]:
    errors: list[str] = []
    en_data = json.loads(EN_ARB.read_text(encoding="utf-8"))
    es_data = json.loads(ES_ARB.read_text(encoding="utf-8"))

    en_keys = {k for k in en_data if not k.startswith("@")}
    es_keys = {k for k in es_data if not k.startswith("@")}

    missing_es = sorted(en_keys - es_keys)
    missing_en = sorted(es_keys - en_keys)
    if missing_es:
        errors.append(
            f"ARB parity: keys in app_en.arb missing from app_es.arb: {', '.join(missing_es)}"
        )
    if missing_en:
        errors.append(
            f"ARB parity: keys in app_es.arb missing from app_en.arb: {', '.join(missing_en)}"
        )

    for key in sorted(en_keys & es_keys):
        en_ph = _extract_icu_placeholders(str(en_data[key]))
        es_ph = _extract_icu_placeholders(str(es_data[key]))
        if en_ph != es_ph:
            errors.append(
                f"ARB placeholder mismatch for '{key}': en={sorted(en_ph)} vs es={sorted(es_ph)}"
            )

    used_idents: set[str] = set()
    for base in ("lib", "test", "integration_test"):
        base_dir = ROOT / base
        if not base_dir.exists():
            continue
        for dart_path in base_dir.rglob("*.dart"):
            if "lib/l10n/gen/" in dart_path.as_posix():
                continue
            used_idents.update(
                _DART_IDENT_SCAN_RE.findall(dart_path.read_text(encoding="utf-8"))
            )

    unused = sorted(en_keys - used_idents)
    if unused:
        preview = ", ".join(unused[:12])
        suffix = f" (+{len(unused) - 12} more)" if len(unused) > 12 else ""
        errors.append(
            f"ARB hygiene: {len(unused)} unused localization key(s) in app_en.arb: {preview}{suffix}"
        )
    return errors


def check_import_and_provider_boundaries() -> list[str]:
    errors: list[str] = []

    # 1. Core -> features boundary
    for path in sorted((LIB_DIR / "core").rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if _is_generated_dart(rel) or rel == "lib/core/router.dart":
            continue
        allowed_targets = ALLOWED_CORE_TO_FEATURE_IMPORTS.get(rel, frozenset())
        content = path.read_text(encoding="utf-8")
        for _, uri in _iter_directive_uris(content):
            target = _resolve_package_rel(path, uri)
            if target and target.startswith("features/") and target not in allowed_targets:
                errors.append(
                    f"{rel}: lib/core/ must not import feature module '{target}'"
                )

    # 2. Feature UI & cross-feature boundaries
    for path in sorted(FEATURES_DIR.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if _is_generated_dart(rel):
            continue
        parts = path.relative_to(FEATURES_DIR).parts
        if len(parts) < 2:
            continue
        src_feature = parts[0]
        src_layer = parts[1]
        content = path.read_text(encoding="utf-8")

        for _, uri in _iter_directive_uris(content):
            target = _resolve_package_rel(path, uri)
            if not target or not target.startswith("features/"):
                continue
            t_parts = target.split("/")
            if len(t_parts) < 3 or t_parts[2] not in {"widgets", "pages"}:
                continue
            dst_feature, dst_layer = t_parts[1], t_parts[2]
            if src_layer in {"models", "services", "providers"}:
                errors.append(
                    f"{rel}: non-UI layer '{src_layer}/' must not import UI file '{target}'"
                )
                continue
            if dst_feature == src_feature:
                continue
            if dst_layer == "pages":
                errors.append(
                    f"{rel}: cross-feature page import '{target}' is forbidden (navigate via GoRouter instead)"
                )
                continue
            allowed = target in ALLOWED_CROSS_FEATURE_WIDGET_FILES or any(
                target.startswith(prefix)
                for prefix in ALLOWED_CROSS_FEATURE_WIDGET_PREFIXES
            )
            if not allowed:
                errors.append(
                    f"{rel}: undocumented cross-feature widget import '{target}' "
                    "(extract shared UI to lib/core/widgets/ or register intentional shared surface in scripts/fe_lint_arch.py)"
                )

    # 3. Raw Dio() instantiation & context.read try/catch fallback bans across lib/
    for path in sorted(LIB_DIR.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if _is_generated_dart(rel):
            continue
        content = path.read_text(encoding="utf-8")
        if rel not in DIO_CLIENT_ALLOWLIST and _DIO_CTOR_RE.search(content):
            errors.append(
                f"{rel}: raw Dio() construction is forbidden outside ApiClient "
                "(use ApiClient.instance or document an unauthenticated external client in DIO_CLIENT_ALLOWLIST)"
            )
        if _TRY_CONTEXT_READ_RE.search(content):
            errors.append(
                f"{rel}: do not wrap context.read<T>() in try/catch for optional providers; use context.read<T?>() instead"
            )
    return errors


def check_reachability_and_allowlists() -> list[str]:
    errors: list[str] = []
    visited: set[Path] = set()
    stack = [(LIB_DIR / "main.dart").resolve()]
    while stack:
        cur = stack.pop()
        if cur in visited or not cur.exists():
            continue
        visited.add(cur)
        content = cur.read_text(encoding="utf-8")
        for _, uri in _iter_directive_uris(content):
            target = _resolve_package_rel(cur, uri)
            if target is None:
                continue
            nxt = (LIB_DIR / target).resolve()
            if nxt not in visited:
                stack.append(nxt)

    for path in sorted(LIB_DIR.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if _is_generated_dart(rel):
            continue
        if path.resolve() not in visited:
            errors.append(
                f"{rel}: unreachable from lib/main.dart (delete dead file or wire it in)"
            )

    for rel in sorted(LEGACY_LINE_CEILINGS):
        if not (ROOT / rel).is_file():
            errors.append(f"LEGACY_LINE_CEILINGS contains missing file '{rel}'")
    for rel in sorted(DIO_CLIENT_ALLOWLIST):
        if not (ROOT / rel).is_file():
            errors.append(f"DIO_CLIENT_ALLOWLIST contains missing file '{rel}'")
    for feat_rel in sorted(ALLOWED_CROSS_FEATURE_WIDGET_FILES):
        if not (LIB_DIR / feat_rel).is_file():
            errors.append(
                f"ALLOWED_CROSS_FEATURE_WIDGET_FILES contains missing file 'lib/{feat_rel}'"
            )
    return errors


def check_file_sizes() -> list[str]:
    errors: list[str] = []
    for path in sorted(LIB_DIR.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        if _is_generated_dart(rel):
            continue
        line_count = sum(1 for _ in path.open(encoding="utf-8"))
        ceiling = LEGACY_LINE_CEILINGS.get(rel, DEFAULT_MAX_LINES)
        if line_count > ceiling:
            errors.append(
                f"{rel}: {line_count} lines exceeds ceiling of {ceiling} lines "
                "(split into focused widgets/controllers)"
            )
        elif rel in LEGACY_LINE_CEILINGS and line_count <= DEFAULT_MAX_LINES:
            errors.append(
                f"{rel}: {line_count} lines is now <= {DEFAULT_MAX_LINES}; remove it from LEGACY_LINE_CEILINGS"
            )
    return errors


def main() -> int:
    errors = [
        *check_arb_parity_and_usage(),
        *check_import_and_provider_boundaries(),
        *check_reachability_and_allowlists(),
        *check_file_sizes(),
    ]
    if errors:
        print("Frontend architecture lint failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("Frontend architecture lint passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
