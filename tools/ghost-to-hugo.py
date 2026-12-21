#!/usr/bin/env python3
"""One-time import of the news.fogproject.org Ghost export into content/news/.

Usage: python3 -I tools/ghost-to-hugo.py <ghost-export.json> <repo-root>

Writes one content/news/<slug>.html per published post or page, keeping
Ghost's rendered HTML as the body, so nothing is lost converting to markdown.
New posts after the import are plain markdown files in content/news/.

Never commit the export itself: it also carries user password hashes,
API keys and session tokens. This script reads only posts, tags and users.
"""
import json
import os
import re
import sys


def main():
    export_path, root = sys.argv[1], sys.argv[2]
    with open(export_path, encoding="utf-8") as fh:
        data = json.load(fh)["db"][0]["data"]

    users = {u["id"]: u["name"] for u in data["users"]}
    tags = {t["id"]: t["name"] for t in data["tags"]}
    post_tags, post_authors = {}, {}
    for pt in sorted(data["posts_tags"], key=lambda r: r.get("sort_order", 0)):
        post_tags.setdefault(pt["post_id"], []).append(tags[pt["tag_id"]])
    for pa in sorted(data["posts_authors"], key=lambda r: r.get("sort_order", 0)):
        post_authors.setdefault(pa["post_id"], []).append(users[pa["author_id"]])

    out_dir = os.path.join(root, "content", "news")
    os.makedirs(out_dir, exist_ok=True)
    count = 0
    for post in data["posts"]:
        if post["status"] != "published" or post["visibility"] != "public":
            continue
        body = post["html"] or ""
        # Links between posts pointed at the old host; keep them on this site.
        body = re.sub(r"https?://news\.fogproject\.org/", "/news/", body)
        front = {
            "title": post["title"],
            "slug": post["slug"],
            "date": post["published_at"],
            "lastmod": post["updated_at"],
            "authors": post_authors.get(post["id"], []),
            "tags": post_tags.get(post["id"], []),
            "ghost_id": post["id"],
        }
        if post["type"] == "page":
            # A Ghost page was never in the post list; keep it out of /news/.
            front["build"] = {"list": "never"}
        if post["custom_excerpt"]:
            front["summary"] = post["custom_excerpt"]
        # JSON scalars are valid YAML, so json.dumps gives safe quoting.
        lines = "".join(f"{k}: {json.dumps(v)}\n" for k, v in front.items())
        path = os.path.join(out_dir, post["slug"] + ".html")
        with open(path, "w", encoding="utf-8") as fh:
            fh.write("---\n" + lines + "---\n" + body + "\n")
        count += 1
    print(f"wrote {count} posts to {out_dir}")


if __name__ == "__main__":
    main()
