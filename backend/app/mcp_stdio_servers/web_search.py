# /// script
# requires-python = ">=3.11"
# dependencies = [
#   "mcp>=1,<2",
#   "rich",
#   "ollama",
#   "httpx>=0.27",
# ]
# ///
"""
MCP stdio server exposing ``web_search`` and ``web_fetch`` tools.

Supports two explicit backends selected by ``WEB_SEARCH_PROVIDER`` (no silent
fallback between them):

- ``ollama`` (default): Ollama hosted web search/fetch using ``OLLAMA_API_KEY``.
- ``searxng``: Self-hosted SearXNG JSON API at ``SEARXNG_BASE_URL`` for search,
  plus direct SSRF-guarded HTTP/HTML fetching for ``web_fetch``.

Missing env vars are loaded from ``backend/.env`` in dev when not already set
in the process environment.
"""

from __future__ import annotations

import ipaddress
import math
import os
import re
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
from typing import Any
from urllib.parse import urljoin, urlparse

_ENV_KEYS = ("OLLAMA_API_KEY", "WEB_SEARCH_PROVIDER", "SEARXNG_BASE_URL")


def _load_api_key_from_env_file() -> None:
    """Populate web-search env vars from backend/.env if not already set.

    A real environment variable always wins, so prod (which injects vars into
    the container) never overrides them from disk.
    """
    missing = {k for k in _ENV_KEYS if not os.environ.get(k)}
    if not missing:
        return

    candidates = [
        Path(__file__).resolve().parents[2] / ".env",  # backend/.env
        Path.cwd() / ".env",
        Path.cwd() / "backend" / ".env",
    ]
    for env_path in candidates:
        if not env_path.is_file():
            continue
        for raw in env_path.read_text().splitlines():
            line = raw.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, _, value = line.partition("=")
            key = key.strip()
            if key in missing:
                os.environ.setdefault(key, value.strip().strip("'\""))
                missing.discard(key)
        if not missing:
            return


_load_api_key_from_env_file()

import httpx  # noqa: E402
from mcp.server.fastmcp import FastMCP  # noqa: E402
from ollama import Client  # noqa: E402  (imports after the key is in the environment)

client = Client()

_HTTP_TIMEOUT = 20.0
_MAX_FETCH_BYTES = 2 * 1024 * 1024
_USER_AGENT = "GarbanzoAI-WebFetch/1.0 (+https://github.com/JorgeGarciaIrazabal/garbanzo-ai)"
_SKIP_HTML_TAGS = frozenset({"script", "style", "noscript", "svg", "template"})
_BLOCK_HTML_TAGS = frozenset(
    {
        "p",
        "div",
        "br",
        "li",
        "tr",
        "h1",
        "h2",
        "h3",
        "h4",
        "h5",
        "h6",
        "article",
        "section",
        "header",
        "footer",
        "blockquote",
        "pre",
    }
)

SEARCH_EXCERPT_CHARS = 1200
FETCH_EXCERPT_CHARS = 6000
MAX_FETCH_CHARS = 12000
_PASSAGE_CHARS = 600
_STOP_WORDS = frozenset(
    [
        "a",
        "an",
        "and",
        "are",
        "as",
        "at",
        "be",
        "by",
        "for",
        "from",
        "how",
        "i",
        "in",
        "is",
        "it",
        "of",
        "on",
        "or",
        "that",
        "the",
        "this",
        "to",
        "was",
        "what",
        "when",
        "where",
        "which",
        "who",
        "with",
        "de",
        "del",
        "el",
        "en",
        "es",
        "la",
        "las",
        "los",
        "para",
        "por",
        "que",
        "un",
        "una",
        "y",
    ]
)


def _terms(text: str) -> set[str]:
    return set(re.findall(r"\w+", text.casefold())) - _STOP_WORDS


def _passages(text: str) -> list[str]:
    """Split even a single long paragraph so relevant endings remain retrievable."""
    passages = []
    start = 0
    while start < len(text):
        end = min(start + _PASSAGE_CHARS, len(text))
        if end < len(text):
            boundary = text.rfind(" ", start + _PASSAGE_CHARS // 2, end)
            if boundary != -1:
                end = boundary
        passage = text[start:end].strip()
        if passage:
            passages.append(passage)
        start = end
    return passages


def _excerpt(content: str, query: str, max_chars: int) -> tuple[str, bool]:
    """Extract source passages without spending another LLM call or inventing text.

    Rare query terms receive more weight than repeated navigation terms. Selected
    passages retain document order; omissions are marked. No matches is explicit.
    """
    if len(content) <= max_chars:
        return content, bool(_terms(query) & _terms(content))
    passages = _passages(content)
    terms = _terms(query)
    hits = [_terms(passage) & terms for passage in passages]
    counts = Counter(term for hit in hits for term in hit)
    scores = [sum(math.log1p(len(passages) / counts[term]) for term in hit) for hit in hits]
    ranked = sorted(range(len(passages)), key=lambda i: (-scores[i], i))
    if not any(scores):
        return content[:max_chars], False
    selected: dict[int, str] = {}
    remaining = max_chars
    seen = set()
    for index in ranked:
        if scores[index] == 0 or remaining <= 5:
            break
        passage = passages[index]
        if passage in seen:
            continue
        seen.add(passage)
        # Reserve the separator so the returned content always fits its budget.
        allowance = remaining - (5 if selected else 0)
        selected[index] = passage[:allowance]
        remaining -= len(selected[index]) + (5 if len(selected) > 1 else 0)
    return "\n...\n".join(selected[i] for i in sorted(selected)), True


def _active_provider() -> str:
    provider = (os.environ.get("WEB_SEARCH_PROVIDER") or "ollama").strip().lower()
    if provider not in ("ollama", "searxng"):
        raise RuntimeError(
            f"Unsupported WEB_SEARCH_PROVIDER={provider!r}; expected 'ollama' or 'searxng'"
        )
    return provider


def _searxng_base_url() -> str:
    base_url = (os.environ.get("SEARXNG_BASE_URL") or "").strip().rstrip("/")
    if not base_url:
        raise RuntimeError("WEB_SEARCH_PROVIDER=searxng requires SEARXNG_BASE_URL to be set")
    return base_url


def _validate_public_http_url(url: str) -> None:
    parsed = urlparse(url)
    if parsed.scheme not in ("http", "https") or not parsed.hostname:
        raise ValueError(f"Unsupported URL (expected public http/https URL): {url!r}")
    host = parsed.hostname.strip().lower().rstrip(".")
    if (
        host == "localhost"
        or host.endswith((".local", ".internal", ".localhost"))
        or "." not in host
    ):
        raise ValueError(f"Refusing to fetch private or internal host: {host!r}")
    try:
        ip = ipaddress.ip_address(host)
    except ValueError:
        return
    if (
        ip.is_private
        or ip.is_loopback
        or ip.is_link_local
        or ip.is_multicast
        or ip.is_reserved
        or ip.is_unspecified
    ):
        raise ValueError(f"Refusing to fetch non-public IP address: {host!r}")


class _HTMLTextExtractor(HTMLParser):
    """Extract readable text, title, and absolute http(s) links from HTML."""

    def __init__(self, base_url: str):
        super().__init__(convert_charrefs=True)
        self._base_url = base_url
        self._skip_depth = 0
        self._in_title = False
        self.title_parts: list[str] = []
        self.text_parts: list[str] = []
        self.links: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        lower = tag.lower()
        if lower in _SKIP_HTML_TAGS:
            self._skip_depth += 1
            return
        if self._skip_depth:
            return
        if lower == "title":
            self._in_title = True
        elif lower in _BLOCK_HTML_TAGS:
            self.text_parts.append("\n")
        elif lower == "a":
            for attr_name, attr_val in attrs:
                if attr_name.lower() == "href" and attr_val:
                    resolved = urljoin(self._base_url, attr_val.strip())
                    if urlparse(resolved).scheme in ("http", "https"):
                        self.links.append(resolved)
                    break

    def handle_endtag(self, tag: str) -> None:
        lower = tag.lower()
        if lower in _SKIP_HTML_TAGS and self._skip_depth:
            self._skip_depth -= 1
            return
        if lower == "title":
            self._in_title = False
        elif not self._skip_depth and lower in _BLOCK_HTML_TAGS:
            self.text_parts.append("\n")

    def handle_data(self, data: str) -> None:
        if self._skip_depth:
            return
        if self._in_title:
            self.title_parts.append(data)
        else:
            self.text_parts.append(data)

    def extracted(self) -> tuple[str, str, list[str]]:
        title = re.sub(r"\s+", " ", "".join(self.title_parts)).strip()
        raw_text = "".join(self.text_parts)
        lines = [re.sub(r"[ \t]+", " ", line).strip() for line in raw_text.splitlines()]
        clean_text = "\n".join(line for line in lines if line)
        return title, clean_text, self.links


def _searxng_search(query: str, max_results: int) -> list[tuple[str, str, str]]:
    base_url = _searxng_base_url()
    response = httpx.get(
        f"{base_url}/search",
        params={"q": query, "format": "json"},
        headers={
            "Accept": "application/json",
            "User-Agent": _USER_AGENT,
            "X-Forwarded-For": "127.0.0.1",
        },
        timeout=_HTTP_TIMEOUT,
    )
    response.raise_for_status()
    payload = response.json()
    raw_results = payload.get("results") if isinstance(payload, dict) else []
    if not isinstance(raw_results, list):
        return []
    items: list[tuple[str, str, str]] = []
    for entry in raw_results:
        if not isinstance(entry, dict):
            continue
        url = str(entry.get("url") or "").strip()
        title = str(entry.get("title") or "").strip()
        content = str(entry.get("content") or "").strip()
        published = str(entry.get("publishedDate") or "").strip()
        if published and published not in content:
            content = f"[{published}] {content}" if content else published
        items.append((title, url, content))
        if len(items) >= max_results * 2:
            break
    return items


def _direct_web_fetch(url: str) -> tuple[str, str, list[str]]:
    _validate_public_http_url(url)
    response = httpx.get(
        url,
        follow_redirects=True,
        headers={
            "User-Agent": _USER_AGENT,
            "Accept": "text/html,text/plain,application/json;q=0.9,*/*;q=0.8",
        },
        timeout=_HTTP_TIMEOUT,
    )
    response.raise_for_status()
    final_url = str(response.url)
    _validate_public_http_url(final_url)
    raw_bytes = response.content[:_MAX_FETCH_BYTES]
    encoding = response.encoding or "utf-8"
    body = raw_bytes.decode(encoding, errors="replace")
    content_type = (response.headers.get("content-type") or "").lower()
    if "html" in content_type or body.lstrip().startswith(("<!doctype", "<html", "<HTML")):
        parser = _HTMLTextExtractor(final_url)
        parser.feed(body)
        parser.close()
        return parser.extracted()
    return "", body, []


def _web_search_impl(query: str, max_results: int = 3) -> dict[str, Any]:
    if not query.strip():
        raise ValueError("query must not be empty")
    if not 1 <= max_results <= 5:
        raise ValueError("max_results must be between 1 and 5")

    provider = _active_provider()
    if provider == "searxng":
        raw_items = _searxng_search(query=query, max_results=max_results)
    else:
        res = client.web_search(query=query, max_results=max_results)
        raw_items = [
            (r.title or "", r.url or "", r.content or "") for r in res.results[:max_results]
        ]

    results = []
    seen_urls: set[str] = set()
    for title, url, content in raw_items:
        if url and url in seen_urls:
            continue
        if url:
            seen_urls.add(url)
        excerpt, matched = _excerpt(content, query, SEARCH_EXCERPT_CHARS)
        results.append(
            {
                "title": title[:300],
                "url": url,
                "content": excerpt,
                "total_chars": len(content),
                "truncated": len(content) > len(excerpt),
                "query_matched": matched,
            }
        )
        if len(results) >= max_results:
            break
    return {
        "results": results,
        "content_limit_per_result": SEARCH_EXCERPT_CHARS,
        "usage": "Use these excerpts first; web_fetch(url, query=...) retrieves focused details.",
    }


def _web_fetch_impl(
    url: str, query: str = "", max_chars: int = FETCH_EXCERPT_CHARS, offset: int = 0
) -> dict[str, Any]:
    if not 500 <= max_chars <= MAX_FETCH_CHARS:
        raise ValueError(f"max_chars must be between 500 and {MAX_FETCH_CHARS}")
    if offset < 0:
        raise ValueError("offset must not be negative")
    if query.strip() and offset:
        raise ValueError(
            "offset is only supported without a query; use another query for more excerpts"
        )

    provider = _active_provider()
    if provider == "searxng":
        title, content, raw_links = _direct_web_fetch(url)
    else:
        res = client.web_fetch(url=url)
        title = res.title or ""
        content = res.content or ""
        raw_links = list(res.links or [])

    if query.strip():
        excerpt, matched = _excerpt(content, query, max_chars)
        return {
            "url": url,
            "title": title[:300],
            "content": excerpt,
            "total_chars": len(content),
            "truncated": len(content) > len(excerpt),
            "selection": "query_excerpts",
            "query_matched": matched,
            "usage": "Change query for other details, or omit query and use offset to read pages.",
        }
    if offset > len(content):
        raise ValueError(f"offset exceeds page length ({len(content)} characters)")
    end = min(offset + max_chars, len(content))
    links = list(dict.fromkeys(raw_links))
    return {
        "url": url,
        "title": title[:300],
        "content": content[offset:end],
        "total_chars": len(content),
        "truncated": offset > 0 or end < len(content),
        "selection": "page",
        "offset": offset,
        "next_offset": end if end < len(content) else None,
        "links": links[:10],
        "links_omitted": max(0, len(links) - 10),
    }


app = FastMCP("ollama-search-fetch")


@app.tool()
def web_search(query: str, max_results: int = 3) -> dict[str, Any]:
    """
    Search the web for concise source excerpts and citation URLs.
    Use these results directly when they answer the question. Fetch only sources
    needing more detail, passing a focused query to web_fetch to save context.

    Args:
      query: The search query to run.
      max_results: Maximum results to return, 1–5 (default: 3).

    Returns:
      Source titles, URLs and at most 1200 content characters per result.
      Truncation is explicit; excerpts are source text, not generated summaries.
    """

    return _web_search_impl(query=query, max_results=max_results)


@app.tool()
def web_fetch(
    url: str, query: str = "", max_chars: int = FETCH_EXCERPT_CHARS, offset: int = 0
) -> dict[str, Any]:
    """
    Fetch focused source passages from a web page. Prefer a query describing
    the facts needed; avoid loading full pages into chat unnecessarily.

    Args:
      url: The absolute URL to fetch.
      query: Words describing the needed facts. Empty returns a sequential page.
      max_chars: Content budget, 500–12000 characters (default: 6000).
      offset: Character offset for sequential paging without a query (default: 0).

    Returns:
      Source URL, title, bounded content and explicit truncation. Query mode
      reports query_matched=false if only an opening excerpt was available.
      Sequential mode returns next_offset; pass it to read further if needed.
    """

    return _web_fetch_impl(url=url, query=query, max_chars=max_chars, offset=offset)


if __name__ == "__main__":
    app.run()
