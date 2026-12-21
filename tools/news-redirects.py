#!/usr/bin/env python3
"""Build the news.fogproject.org redirect site from this repo's news posts.

Usage: python3 -I tools/news-redirects.py <repo-root> <out-dir> [target-base]

GitHub Pages cannot send a 301, and GoDaddy DNS forwarding drops the path,
so every old Ghost URL gets a small page that sends the reader to the same
slug under fogproject.org/news/. Each stub carries a canonical link and a
zero-second meta refresh; search engines treat that as a permanent move.
404.html sends any URL with no stub (tag, author, paging) to the news index:
every post has a stub, so those URLs have no single new page.
"""
import html
import json
import os
import re
import sys

STUB = """<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<title>Moved</title>
<link rel="canonical" href="{url}">
<meta http-equiv="refresh" content="0; url={url}">
<meta name="robots" content="noindex">
</head><body><p>This page moved to <a href="{url}">{url}</a>.</p></body></html>
"""

CATCH_ALL = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Moved</title>
<script>location.replace({base_js});</script>
</head><body><p>FOG Project news moved to <a href="{base}">{base}</a>.</p></body></html>
"""


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def main():
    root, out = sys.argv[1], sys.argv[2]
    base = sys.argv[3] if len(sys.argv) > 3 else "https://fogproject.org/news/"
    news = os.path.join(root, "content", "news")
    count = 0
    for name in sorted(os.listdir(news)):
        if name.startswith("_"):
            continue
        with open(os.path.join(news, name), encoding="utf-8") as fh:
            text = fh.read()
        # ghost-to-hugo.py writes front matter as JSON-quoted scalars; Ghost
        # slugs are plain ASCII, so this match needs no unescaping.
        m = re.search(r'^slug: "([^"]+)"$', text, re.M)
        if not m or not re.search(r"^ghost_id: ", text, re.M):
            continue  # only imported posts ever lived on news.fogproject.org
        slug = m.group(1)
        write(os.path.join(out, slug, "index.html"), STUB.format(url=html.escape(base + slug + "/")))
        count += 1
    write(os.path.join(out, "index.html"), STUB.format(url=html.escape(base)))
    # Feed readers do not follow a meta refresh; they reach the new feed only
    # if the subscriber updates it. The stub still helps a browser.
    write(os.path.join(out, "rss", "index.html"), STUB.format(url=html.escape(base + "index.xml")))
    write(os.path.join(out, "404.html"), CATCH_ALL.format(base=base, base_js=json.dumps(base)))
    print(f"wrote {count} post stubs to {out}")


if __name__ == "__main__":
    main()
