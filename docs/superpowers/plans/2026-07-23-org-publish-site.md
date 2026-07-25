# Org-publish Personal Site Implementation Plan (Teaching Edition)

> **Execution mode:** Guided/inline — Gaelan writes the code, Claude explains concepts and reviews. No implementation code is pre-written here; each task states the requirement and the verification check the code must satisfy. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a local-only, working org-publish site (static pages + blog posts + RSS feed) that builds into `public/` and previews with a local static server.

**Architecture:** A single Elisp build script (`publish.el`) defines an `org-publish-project-alist` with four components — `pages`, `assets`, `posts`, `rss` — combined under one `"website"` master project. Each component owns one content type and one output shape.

**Tech Stack:** GNU Emacs (batch mode), `org` / `ox-publish` (built in), `ox-rss` (fetched from MELPA at build time — confirmed available and reachable from this machine), no other dependencies.

## Global Constraints

- Directory layout: `pages/`, `posts/`, `assets/styles/`, `assets/images/`, `public/`, `publish.el`. See `docs/superpowers/specs/2026-07-23-org-publish-site-design.md`.
- `public/` is build output — gitignored, never committed. Same for `.packages/` (Task 5) and any file `:auto-sitemap` generates into a source directory (`posts/index.org`, `posts/rss.org`). Add each `.gitignore` entry only in the task that actually introduces the thing it excludes — not preemptively.
- No GitHub Actions / CI, no repo rename, no tags/categories/search/pagination/comments — all explicitly deferred per spec.
- Build entrypoint is always: `emacs --batch -l publish.el -f org-publish-all`, run from the repo root.

---

## File Structure

```
pages/index.org          static home page (source)
pages/about.org           static about page (source)
posts/2026-01-01-first-post.org    sample post (source)
posts/2026-07-23-second-post.org   sample post (source)
assets/styles/style.css   hand-written stylesheet (source)
assets/images/            image assets directory (source, empty for now)
publish.el                org-publish-project-alist + build entrypoint
.gitignore                excludes public/, .packages/, posts/index.org, posts/rss.org
public/                   build output (gitignored)
```

---

### Task 1: Scaffold source content and .gitignore

**Files:** `pages/index.org`, `pages/about.org`, `assets/images/.gitkeep`, `.gitignore`

This task is mostly plumbing plus two pages of your own copy — write the actual words yourself, they're your homepage. **The stylesheet is deferred** — decided to style against real rendered content (Task 6+) rather than guess at values now. `assets/styles/style.css` and Task 3 (the assets component that copies it) come later, once there's something real to look at.

- [x] **Write `pages/index.org`.** Requirement: an org file whose `#+TITLE:` keyword is exactly `Home`, plus at least one line of body text — whatever you want your homepage to say.
- [x] **Write `pages/about.org`.** Requirement: `#+TITLE:` exactly `About`, plus a line or two about you.
- [x] **Create the images placeholder:** `mkdir -p assets/images && touch assets/images/.gitkeep` (run directly — nothing to design here).
- [x] **Write `.gitignore`** with `public/` (build output — nothing else needs excluding yet; `.packages/`, `posts/index.org`, `posts/rss.org` get added in the tasks that actually introduce them, Task 4/5, not pre-emptively).

**Verify:**
```bash
grep -q "^#+TITLE:" pages/index.org
grep -q "^#+TITLE:" pages/about.org
test -f assets/images/.gitkeep
grep -qx "public/" .gitignore
```
Expected: every command exits 0.

- [X] **Commit:** `git add pages assets .gitignore && git commit -m "Scaffold pages and gitignore for org-publish site"`

---

### Task 2: `publish.el` — pages component and build entrypoint

**Files:** create `publish.el`

**Concept:** `org-publish-project-alist` is a list of named plists (Elisp's "property list" — alternating keyword/value pairs, e.g. `:base-directory "pages/"`). Each entry describes one "project": where its source files live, where output goes, and which function converts one file. A project named `"website"` with a `:components` key doesn't publish anything itself — it just bundles other named projects so one call (`org-publish-all`) builds everything.

Before writing code, look up (`C-h f` in Emacs, or the org manual's Publishing chapter) what these do — you'll need them for this task's `"pages"` entry: `:base-directory`, `:base-extension`, `:publishing-directory`, `:recursive`, `:publishing-function`. For `:publishing-function`, the built-in function that converts one `.org` file to one `.html` file is `org-html-publish-to-html`.

**Requirement for `publish.el`:**
1. Near the top, before requiring anything: set `default-directory` to this file's own directory (look up `load-file-name` and `file-name-directory` — this makes relative paths in the alist resolve correctly no matter where `emacs --batch` is invoked from).
2. `(require 'org)` and `(require 'ox-publish)`.
3. Define `org-publish-project-alist` with one entry named `"pages"`: builds every `.org` file directly inside `pages/` (not recursive) into `public/`, via `org-html-publish-to-html`.
4. Add a second entry named `"website"` whose only key is `:components`, listing `"pages"`.

(Keep the project/component names exactly `"pages"` and `"website"` — later tasks extend this same list and need those names to match.)

**Verify:**
```bash
cd /home/gaelan/code/robotdisco.github.com
rm -rf public
emacs --batch -l publish.el -f org-publish-all
grep -q "Home" public/index.html
grep -q "About" public/about.html
```
Expected: build exits 0 with no `Error` in its output; both `grep`s exit 0.

- [x] **Commit:** `git add publish.el && git commit -m "Add publish.el with pages component"`

---

### Task 3: `publish.el` — assets component

**Deferred** — do this once `assets/styles/style.css` actually exists (styling against real rendered pages, per the decision above). Skip ahead to Task 4/5 first, then come back.

**Files:** modify `publish.el`

**Concept:** CSS/images shouldn't be run through the org→HTML exporter — they need to be copied byte-for-byte. Org-publish's built-in `org-publish-attachment` function does exactly that: given a matching file, it copies it unchanged into the publishing directory.

**Requirement:** Add an `"assets"` entry to `org-publish-project-alist`: source directory `assets/`, **recursive this time** (so it descends into `styles/` and `images/`), matching CSS/PNG/JPG/GIF/SVG/ICO/WebP extensions (you'll need a regex alternation for `:base-extension` — look at how `:base-extension` is used for `"pages"` first), output directory `public/`, publishing function `org-publish-attachment`. Add `"assets"` to `"website"`'s `:components` list.

**Also wire the stylesheet into rendered pages (per the design spec, folded into this task rather than deferred):** copying the CSS file into `public/` doesn't make any page load it. Define one Elisp variable — a string of HTML, e.g. a `<link rel="stylesheet" ...>` tag pointing at `/styles/style.css` — above the `(setq org-publish-project-alist ...)` form, then reference it via the `:html-head` key on **both** the `"pages"` and `"posts"` entries (the `"posts"` entry doesn't exist yet — Task 4 will add `:html-head` there too, using the same variable). Defining it once and referencing it twice avoids duplicating the tag if the path ever changes.

**Verify:**
```bash
rm -rf public
emacs --batch -l publish.el -f org-publish-all
diff assets/styles/style.css public/styles/style.css
test -d public/images
grep -q 'styles/style.css' public/index.html
```
Expected: `diff` prints nothing (files identical); all commands exit 0. If `public/styles/` doesn't appear, check whether `:recursive` is set and whether your extension regex actually matches `css`. If the `grep` for the stylesheet link fails, check that `:html-head` is actually set on the `"pages"` entry.

- [ ] **Commit:** `git add publish.el && git commit -m "Add assets component to publish.el"`

---

### Task 4: `publish.el` — posts component with a newest-first blog index

**Files:** create `posts/2026-01-01-first-post.org`, `posts/2026-07-23-second-post.org`; modify `publish.el`

**Write the two sample posts yourself first.** Each needs `#+TITLE:` and `#+DATE:` (org timestamp syntax, e.g. `<2026-01-01 Thu>` — the weekday name must match the actual date or Emacs will complain) plus a line of body text. Give the first one an earlier date, the second a later one.

**Concept — this is the meaty part of the project.** Org-publish can auto-generate an index/listing page for a project via `:auto-sitemap t`. By default it writes an alphabetically-sorted `sitemap.org` **into your source directory** (a real gotcha — add `posts/index.org` to `.gitignore` now, before it exists, so it's never at risk of getting committed). You control it with:
- `:sitemap-filename` — what to name the generated org file (use `"index.org"` so it becomes `posts/index.html`).
- `:sitemap-sort-files` — set to `anti-chronologically` for newest-first (look this symbol up — it's one of a small fixed set org-publish recognizes).
- `:sitemap-format-entry` — a function `(entry style project)` you write, called once per file, returning the string to use for that file's line in the listing, or **nil to omit the file entirely**. Use `org-publish-find-title` and `org-publish-find-date` (both take `(entry project)`) to pull each post's title/date, and `format-time-string` to render the date.
- `:sitemap-function` — a function `(title list)` you write, returning the whole generated org document as a string (`"#+TITLE: " title` plus a rendered list). `list` is a nested Lisp list structure — the two Org built-ins that render it to text are `org-list-to-org` and `org-list-to-subtree`.

**The self-reference trap:** once a build runs, `posts/index.org` exists on disk. The *next* build's file scan will see it sitting in `posts/` alongside your real posts — if your `:sitemap-format-entry` doesn't recognize and skip it (return nil for it), your blog index will list itself as a post. Handle this in the function you write for `:sitemap-format-entry`.

**Requirement:** add `posts/index.org` as a new line in `.gitignore`. Add a `"posts"` entry to `org-publish-project-alist`: source `posts/`, not recursive, output `public/posts/`, `org-html-publish-to-html`, plus the four sitemap keys above wired to functions you write above the `(setq org-publish-project-alist ...)` form, plus `:html-head` referencing the same stylesheet-link variable you defined in Task 3 (so posts get styled too). Add `"posts"` to `"website"`'s `:components`.

**Verify:**
```bash
rm -rf public
emacs --batch -l publish.el -f org-publish-all
grep -q "This is the first post" public/posts/first-post.html   # adjust wording to whatever you wrote
grep -q "This is the second" public/posts/second-post.html       # adjust wording to whatever you wrote
first_line=$(grep -n "Second Post" public/posts/index.html | head -1 | cut -d: -f1)
second_line=$(grep -n "First Post" public/posts/index.html | head -1 | cut -d: -f1)
test -n "$first_line" -a -n "$second_line" -a "$first_line" -lt "$second_line"
git check-ignore posts/index.org
```
Expected: build exits 0; every check exits 0; the last command prints `posts/index.org` (confirming it's ignored, not about to get committed by accident).

- [ ] **Commit:** `git add publish.el posts .gitignore && git commit -m "Add posts component with newest-first blog index"`

---

### Task 5: `publish.el` — RSS feed via ox-rss

**Files:** modify `publish.el`

**Concept:** `ox-rss` is a contrib package, not built into vanilla Emacs — confirmed missing from this install, but confirmed available on MELPA and this machine can reach melpa.org. Rather than installing it globally (which wouldn't be reproducible for anyone else who clones this repo, including a future CI runner), bootstrap it *inside* `publish.el` itself: point `package-user-dir` at a repo-local `.packages/` directory, initialize `package.el`, and `package-install` it if not already present. Look at how `package-initialize`, `package-refresh-contents`, `package-installed-p`, and `package-install` fit together — this exact pattern (self-contained, repo-local package bootstrap) is common in real org-publish repos for pulling in `htmlize`. Add `.packages/` to `.gitignore` before it exists.

RSS generation reuses the same `:auto-sitemap` mechanism as Task 4, but the "list" it builds is a feed, not a webpage:
- The rss project's `:base-directory` is `posts/` again (same posts, different output).
- `:sitemap-filename` this time is `"rss.org"` — add that to `.gitignore` too.
- Its `:publishing-function` can't be plain `org-html-publish-to-html` — `ox-rss` provides `org-rss-publish-to-rss`, which expects to run on exactly one org file (the generated sitemap) formatted as a flat list of headline entries, each with `RSS_PERMALINK` and `PUBDATE` properties (`org-set-property` sets these on the headline at point). Since this component's file scan also sees your real posts (not just `rss.org`), write a small wrapper function around `org-rss-publish-to-rss` that only actually calls it when the filename being published is `rss.org` — otherwise do nothing.
- Its `:sitemap-format-entry` function is different from Task 4's: instead of returning a link-and-date string, it needs to return an org headline (`"* " title "\n"`) with `RSS_PERMALINK` (a relative link like `posts/first-post.html`) and `PUBDATE` properties set on it, built with a temp buffer in `org-mode`. Same self-reference rule applies — skip both `index.org` and `rss.org` themselves.
- Its `:sitemap-function` is `org-list-to-subtree` instead of `org-list-to-org` (a subtree, not a flat list — because each feed item needs to be its own headline with properties).

Exclude the leftover `rss.org` from the **posts** component too (`:exclude "rss\\.org\\'"` on `"posts"`) — otherwise once `rss.org` exists on disk, `"posts"` will try to HTML-export it and list it in the blog index like a real post.

**Requirement:** add the MELPA/`ox-rss` bootstrap near the top of `publish.el` (before requiring `ox-rss`), add `(require 'ox-rss)`, write the wrapper + two sitemap functions described above, add an `"rss"` entry to `org-publish-project-alist`, add `:exclude` to `"posts"`, and add `"rss"` to `"website"`'s `:components`.

**Verify:**
```bash
rm -rf public .packages
emacs --batch -l publish.el -f org-publish-all
test -f public/rss.xml
grep -q "<rss" public/rss.xml
grep -q "First Post" public/rss.xml   # adjust to your actual post titles
grep -q "Second Post" public/rss.xml
first_line=$(grep -n "Second Post" public/rss.xml | head -1 | cut -d: -f1)
second_line=$(grep -n "First Post" public/rss.xml | head -1 | cut -d: -f1)
test -n "$first_line" -a -n "$second_line" -a "$first_line" -lt "$second_line"
git check-ignore posts/rss.org .packages
```
Expected: first build takes a few extra seconds (downloading `ox-rss` — you should see `Contacting host: melpa.org` in the output); every check after that exits 0.

- [ ] **Commit:** `git add publish.el .gitignore && git commit -m "Add RSS component via ox-rss"`

---

### Task 6: End-to-end local preview verification

Nothing new to write — confirm the whole thing actually works together, served over HTTP like a browser would see it. Do this once Tasks 2, 4, and 5 are done; Task 3 (styling) can happen before or after this — it isn't a dependency of anything else.

- [ ] **Clean rebuild:** `rm -rf public .packages && emacs --batch -l publish.el -f org-publish-all`
- [ ] **Serve it locally:** `python3 -m http.server 8000 --directory public &` then `sleep 1`
- [ ] **Fetch every page and the feed:**
```bash
curl -sf -o /dev/null -w "%{http_code}\n" http://localhost:8000/index.html
curl -sf http://localhost:8000/about.html | grep -q "About"       # adjust to your actual content
curl -sf http://localhost:8000/posts/index.html | grep -q "Second Post"
curl -sf http://localhost:8000/rss.xml | grep -q "<rss"
```
Expected: first line prints `200`; every other command exits 0. (Skip the `styles/style.css` check until Task 3 is actually done — add it back in yourself at that point.)
- [ ] **Stop the server:** `kill %1` — no live URL remains, matching "local preview only, no live site yet."
- [ ] **Confirm nothing stray is tracked:** `git status --porcelain` should print nothing (everything committed already; `public/`/`.packages/` are gitignored).

---

## How This Differs From a Normal Plan

The original version of this plan had every file's contents written out in full. Per your request, this edition keeps only: what each file needs to accomplish, the org-publish concepts and API functions involved, the traps to watch for (the self-reference issue in particular), and the shell checks your code needs to pass. The actual Elisp and org content is yours to write — ask if you get stuck on a specific function's behavior rather than asking "what should this file contain."
