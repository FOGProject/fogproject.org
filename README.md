# fogproject.org

The FOG Project website, built with [Hugo](https://gohugo.io/) and published
to GitHub Pages by `.github/workflows/pages.yml` on every push to `main`.

## Edit a page

The pages are HTML files in `content/`: `_index.html` (home), `about.html`,
`donate.html`, `support.html`, `sponsors.html`. Edit one on GitHub and open a
pull request. The shared header, navigation and footer are in
`layouts/_default/baseof.html`.

The download page (`/download.php`) is built from the latest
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
