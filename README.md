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
`tools/server/news.fogproject.org.nginx`. Old `/download.php` links need one
line in the fogproject.org server block:
`location = /download.php { return 301 /download.html; }`.

## Edit a page

The pages are HTML files in `content/`: `_index.html` (home), `about.html`,
`donate.html`, `support.html`, `sponsors.html`. Edit one on GitHub and open a
pull request. The shared header, navigation and footer are in
`layouts/_default/baseof.html`.

The home page shows four FOG screens in turn, from `static/images/screens/`
(1720x1075 WebP). Each has a light and a `-dark` file. To update them, replace
the files and keep the names. Then set
the FOG version and channel in the note below them in `content/_index.html`.

The small computer beside the laptop plays `client.webm` or `client.mp4`
(720x400, no sound) from the same folder, and shows `client.webp` until then.

The download page (`/download.html`) is built from the latest
`FOGProject/fogproject` release by `tools/fetch-release.sh`, which writes
`data/release.json` at build time. The file is not in git.

## Dark mode

The site follows the light or dark setting of the visitor's device. The dark
colors are at the end of `static/css/styles.css`. A page that sets a color of
its own needs a dark one there too.

## Version check file

`https://fogproject.org/versions.json` lists the newest version of each FOG
branch: `stable`, `dev`, `beta` (the highest `working-X.Y`) and `rc`.
`tools/fetch-versions.sh` writes it on every build. A build is scheduled every hour, but GitHub can start one late. The file is
not in git.

It is a static file, so it also works on GitHub Pages. It cannot answer the POST
that FOG 1.6 to 1.8 send to `/version/index.php`; FOGProject/fog-version-check
still does that. A server can be newer than the file, so compare by order.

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

### Release posts are automatic

Each named FOGProject/fogproject release (`1.9.0`, `1.9.0-RC-1`, not build
tags like `1.8.1.30`) gets a post, `content/news/fog-<version>-released.md`,
written by `tools/release-posts.sh` in the `posts` job. Its body is the
release notes, so write those for readers. Edit the post afterwards like any
other file. A release triggers the build at once (`fog-release` dispatch);
the hourly build catches anything missed.

## Preview locally

```sh
sh tools/fetch-release.sh .
hugo server
```

## History

The news posts in `content/news/*.html` were imported from the Ghost blog at
news.fogproject.org (Ghost 3.42) on 2026-12-21 with `tools/ghost-to-hugo.py`.
They keep Ghost's rendered HTML.
