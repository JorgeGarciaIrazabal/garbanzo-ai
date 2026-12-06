"""Extract text from a client-uploaded file's bytes (idea 17: folder reads).

For the "include a folder" feature the attached folder lives *only* on the
desktop client. When the model calls ``read_file``, the client reads the file
locally and sends its raw bytes to the backend; this module turns those bytes
into text. The backend never reads the host filesystem — it only processes an
upload, exactly like a chat attachment.

Known PDF/Office/HTML documents use the shared isolated parser. Plain text is
decoded directly; unknown formats retain content detection.
"""

from __future__ import annotations

import tempfile
from pathlib import Path

from app.file_limits import MAX_FILE_BYTES
from app.services.document_extraction import DocumentExtractionError, extract_isolated
from app.services.document_text import (
    MARKITDOWN_EXTENSIONS,
    STRUCTURED_EXTENSIONS,
    TEXT_EXTENSIONS,
    looks_like_text,
)


def _extract_with_markitdown(filename: str, data: bytes) -> str | None:
    """Convert ``data`` to markdown via markitdown, or ``None`` on failure.

    markitdown dispatches on the file extension, so the bytes are written to a
    short-lived server temp file (never the client's path) to preserve it.
    """
    try:
        from markitdown import MarkItDown  # noqa: PLC0415 — defer Magika ONNX init

        suffix = Path(filename).suffix or ".bin"
        with tempfile.NamedTemporaryFile(suffix=suffix) as tmp:
            tmp.write(data)
            tmp.flush()
            return MarkItDown().convert(tmp.name).text_content
    except Exception:
        return None


def extract_file_text(filename: str, data: bytes) -> str:
    """Turn client-provided file ``data`` into text, choosing the best extractor.

    Known document formats use the bounded isolated parser. Parser failures
    propagate so the caller can return an explicit failed tool result.
    """
    if len(data) > MAX_FILE_BYTES:
        raise DocumentExtractionError(
            f"File '{filename}' is too large to read "
            f"({len(data) // 1024} KB > {MAX_FILE_BYTES // 1024} KB limit)."
        )

    suffix = Path(filename).suffix.lower()

    if suffix in STRUCTURED_EXTENSIONS | MARKITDOWN_EXTENSIONS:
        return extract_isolated(filename, data)

    if suffix in TEXT_EXTENSIONS or suffix == "":
        return data.decode("utf-8", errors="replace")

    # Unknown extension: try markitdown, then a mojibake-guarded plain read.
    text = _extract_with_markitdown(filename, data)
    if text is not None:
        return text
    decoded = data.decode("utf-8", errors="replace")
    if looks_like_text(decoded):
        return decoded
    return f"File '{filename}' does not appear to be readable text."
