# fogproject.org

The FOG Project website, built with [Hugo](https://gohugo.io/) by
`.github/workflows/pages.yml` on every push to `main`.

## Where it is served

fogproject.org stays on the project web server, because every FOG install
calls `fogproject.org/version/` (the PHP service in FOGProject/fog-version-check).
The workflow pushes the built site to the `site` branch, and the server copies
it into its web root with `tools/server/sync-site.sh` from cron. The copy never
touches `version/`.

GitHub Pages serves a preview of `main` at
<https://fogproject.github.io/fogproject.org/>.

news.fogproject.org redirects to `/news/` with
`tools/server/news.fogproject.org.nginx`.

## Edit a page

The pages are HTML files in `content/`: `_index.html` (home), `about.html`,
`donate.html`, `support.html`, `sponsors.html`. Edit one on GitHub and open a
pull request. The shared header, navigation and footer are in
`layouts/_default/baseof.html`.

The download page (`/download/`, and `/download.php` for old links) is built from the latest
`FOGProject/fogproject` release by `tools/fetch-release.sh`, which writes
`data/release.json` at build time. The file is not in git.

## Write a news post

Add `content/news/<slug>.md`:

```markdown
---
title: "FOG 1.9.0 released"
date: 2027-01-11T12:00:00Z
authors: ["Tom Elliott"]
---
The post body, in markdown.
```

It appears at `https://fogproject.org/news/<slug>/` and in the RSS feed at
`/news/index.xml`.

## Preview locally

```sh
sh tools/fetch-release.sh .
hugo server
```

## History

The news posts in `content/news/*.html` were imported from the Ghost blog at
news.fogproject.org (Ghost 3.42) on 2026-12-21 with `tools/ghost-to-hugo.py`.
They keep Ghost's rendered HTML. `tools/news-redirects.py` builds the
redirect pages that keep every old news.fogproject.org URL working.
