# Org-publish personal site — design

## Purpose

A personal homepage + blog, combining a portfolio/landing page with
chronological posts. Built with Emacs's `org-publish` (`ox-publish`),
hosted on GitHub Pages.

## Repository naming (out of scope here)

GitHub Pages requires a user/org site's repository to be named exactly
`<owner>.github.io`. This repo is currently named
`robotdisco.github.com`, a naming convention GitHub Pages stopped
recognizing after it moved off the `.com` TLD around 2013 — confirmed
against GitHub's current docs, which state the repo "must be stored in
a repository named `<owner>.github.io`." The user will handle the
rename separately; it's not part of this spec.

## Directory layout

```
pages/             top-level static pages (index.org, about.org, etc.)
posts/             blog posts, one org file per post
assets/styles/     CSS
assets/images/     images
public/            build output — gitignored, never committed
publish.el         org-publish-project-alist + build entrypoint
.gitignore         public/
```

`pages/` and `posts/` are separate top-level directories rather than
one shared source directory with posts nested inside. A survey of
real-world org-publish sites on GitHub found no dominant convention
here — flat single-directory repos, one shared `org/`/`content/` dir
with nested posts, and separate top-level dirs (as chosen here) all
appear in active use, with roughly equal frequency. `org-publish`
imposes no requirement that components share a base directory; each
project-alist component declares its own independent
`:base-directory`. Any HTML settings shared between the `pages` and
`posts` components (preamble, footer, stylesheet link) are defined
once as an Elisp variable and referenced in both entries, rather than
duplicated.

## org-publish project structure (`publish.el`)

Four components combined into one top-level `"website"` project:

- **`pages`** — `pages/*.org` → `public/`, HTML export via
  `org-html-publish-to-html`, not recursive.
- **`posts`** — `posts/*.org` → `public/posts/`, HTML export, with a
  custom `:sitemap-function` that builds the blog index sorted
  newest-first (by each post's `#+DATE`), rather than org-publish's
  default alphabetical sitemap.
- **`rss`** — uses `ox-rss`, reusing the same posts sitemap data to
  emit `public/rss.xml`.
- **`assets`** — copies `assets/styles/` and `assets/images/` into
  `public/` verbatim via `org-publish-attachment`.

## Build & preview

`emacs --batch -l publish.el -f org-publish-all` builds everything
into `public/`. Preview locally with a static file server (e.g.
`python3 -m http.server -d public`).

No CI, no GitHub Actions workflow, and no live URL yet — this is
local-only for now, matching the eventual CI shape exactly. When
automatic deploy is set up later, an Actions workflow will run this
same `publish.el` and upload `public/` as a Pages build artifact via
`actions/upload-pages-artifact` + `actions/deploy-pages` (the current
idiomatic GitHub Pages deploy mechanism — confirmed against several
live org-publish sites' workflows). Nothing about the repo structure
needs to change when that happens.

## Styling

One hand-written stylesheet in `assets/styles/`, linked via
`:html-head` in the project config. Kept minimal for v1 — no theme
framework.

## Explicitly out of scope (future work, not forgotten)

- GitHub Actions / automatic deploy
- Custom domain / repo rename (handled separately by the user)
- Tags, categories, search, pagination, comments
- Self-hosting Georgia (or another chosen serif) so typography is consistent
  on Linux, which has no Georgia/Palatino equivalent pre-installed and
  currently falls back to Liberation Serif (a Times New Roman clone,
  losing the intended warmer character). Accepted gap for v1.
