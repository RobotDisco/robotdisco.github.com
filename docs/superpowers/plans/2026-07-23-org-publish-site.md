# Org-publish Personal Site Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a local-only, working org-publish site (static pages + blog posts + RSS feed) that builds into `public/` and previews with a local static server.

**Architecture:** A single Elisp build script (`publish.el`) defines an `org-publish-project-alist` with four components — `pages`, `assets`, `posts`, `rss` — combined under one `"website"` master project. Each component owns one content type and one output shape; nothing is shared across components except a couple of small helper functions.

**Tech Stack:** GNU Emacs (batch mode), `org` / `ox-publish` (built in), `ox-rss` (fetched from MELPA at build time), no other dependencies.

## Global Constraints

- Directory layout is fixed by the approved design: `pages/`, `posts/`, `assets/styles/`, `assets/images/`, `public/`, `publish.el`. See `docs/superpowers/specs/2026-07-23-org-publish-site-design.md`.
- `public/` is build output — gitignored, never committed.
- No GitHub Actions / CI in this plan — build and preview are local-only. (Deferred per spec; do not add a workflow file.)
- No repo rename — the `.github.com` → `.github.io` rename is handled by the user separately. Do not touch repo settings or remotes.
- No tags, categories, search, pagination, or comments — explicitly out of scope per spec.
- Any generated file that `org-publish`'s `:auto-sitemap` writes into a source directory (e.g. `posts/index.org`, `posts/rss.org`) must be gitignored — it's build output that happens to land inside a source tree, not source content.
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

**Files:**
- Create: `pages/index.org`
- Create: `pages/about.org`
- Create: `assets/styles/style.css`
- Create: `assets/images/.gitkeep`
- Create: `.gitignore`

**Interfaces:**
- Consumes: nothing (first task).
- Produces: the org source files and stylesheet that Tasks 2–4 will point `org-publish-project-alist` at. Task 2 depends on `pages/index.org` and `pages/about.org` existing with the exact `#+TITLE:` values below. Task 3 depends on `assets/styles/style.css` existing at that exact path.

- [ ] **Step 1: Create the home page**

`pages/index.org`:
```org
#+TITLE: Home
#+OPTIONS: toc:nil num:nil

Welcome to my corner of the web.
```

- [ ] **Step 2: Create the about page**

`pages/about.org`:
```org
#+TITLE: About
#+OPTIONS: toc:nil num:nil

A bit about me.
```

- [ ] **Step 3: Create the stylesheet**

`assets/styles/style.css`:
```css
:root {
  color-scheme: light dark;
}

body {
  max-width: 40rem;
  margin: 2rem auto;
  padding: 0 1rem;
  font-family: system-ui, sans-serif;
  line-height: 1.5;
}

nav ul {
  display: flex;
  gap: 1rem;
  list-style: none;
  padding: 0;
}

a {
  color: #0969da;
}
```

- [ ] **Step 4: Create the (empty for now) images directory**

```bash
mkdir -p assets/images
touch assets/images/.gitkeep
```

- [ ] **Step 5: Create .gitignore**

`.gitignore`:
```
public/
.packages/
posts/index.org
posts/rss.org
```

- [ ] **Step 6: Verify the files exist with the expected content**

Run:
```bash
grep -q "^#+TITLE: Home$" pages/index.org
grep -q "^#+TITLE: About$" pages/about.org
test -f assets/styles/style.css
test -f assets/images/.gitkeep
grep -q "^public/$" .gitignore
```
Expected: every command exits 0 (no output, no error).

- [ ] **Step 7: Commit**

```bash
git add pages assets .gitignore
git commit -m "Scaffold pages, assets, and gitignore for org-publish site"
```

---

### Task 2: `publish.el` — pages component and build entrypoint

**Files:**
- Create: `publish.el`

**Interfaces:**
- Consumes: `pages/index.org`, `pages/about.org` from Task 1.
- Produces: `org-publish-project-alist` with a `"pages"` component and a `"website"` master project with `:components '("pages")`. Task 3 will append `"assets"` to this components list; Task 4 will append `"posts"`; Task 5 will append `"rss"`. Later tasks edit this same list — the entry must be named `"website"` and the variable must be named `org-publish-project-alist` for those edits to apply.

- [ ] **Step 1: Write the build script with just the pages component**

`publish.el`:
```elisp
;;; publish.el --- org-publish build script for robotdisco.github.com

;; Resolve all relative paths against this file's directory, so the
;; build works the same regardless of the caller's working directory.
(setq default-directory (file-name-directory (or load-file-name buffer-file-name)))

(require 'org)
(require 'ox-publish)

(setq org-publish-project-alist
      '(("pages"
         :base-directory "pages/"
         :base-extension "org"
         :publishing-directory "public/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil)

        ("website" :components ("pages"))))
```

- [ ] **Step 2: Run the build and verify it currently only has the pages component**

Run:
```bash
cd /home/gaelan/code/robotdisco.github.com
rm -rf public
emacs --batch -l publish.el -f org-publish-all
```
Expected: exits 0, no `Error` in output, and `public/` now exists.

- [ ] **Step 3: Verify the generated HTML**

Run:
```bash
grep -q "Home" public/index.html
grep -q "About" public/about.html
```
Expected: both commands exit 0.

- [ ] **Step 4: Commit**

```bash
git add publish.el
git commit -m "Add publish.el with pages component"
```

---

### Task 3: `publish.el` — assets component

**Files:**
- Modify: `publish.el`

**Interfaces:**
- Consumes: `assets/styles/style.css`, `assets/images/` from Task 1; the `org-publish-project-alist` list from Task 2.
- Produces: an `"assets"` component that copies `assets/styles/` and `assets/images/` verbatim into `public/`, preserving the `styles/` and `images/` subdirectory names. Adds `"assets"` to `"website"`'s `:components`.

- [ ] **Step 1: Add the assets component**

In `publish.el`, replace the `org-publish-project-alist` block with:
```elisp
(setq org-publish-project-alist
      '(("pages"
         :base-directory "pages/"
         :base-extension "org"
         :publishing-directory "public/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil)

        ("assets"
         :base-directory "assets/"
         :base-extension "css\\|png\\|jpg\\|jpeg\\|gif\\|svg\\|ico\\|webp"
         :publishing-directory "public/"
         :recursive t
         :publishing-function org-publish-attachment)

        ("website" :components ("pages" "assets"))))
```

- [ ] **Step 2: Rebuild and verify the stylesheet was copied**

Run:
```bash
rm -rf public
emacs --batch -l publish.el -f org-publish-all
diff assets/styles/style.css public/styles/style.css
```
Expected: `diff` produces no output (files identical) and exits 0.

- [ ] **Step 3: Verify the images directory was created under public/**

Run:
```bash
test -d public/images
```
Expected: exits 0.

- [ ] **Step 4: Commit**

```bash
git add publish.el
git commit -m "Add assets component to publish.el"
```

---

### Task 4: `publish.el` — posts component with a newest-first blog index

**Files:**
- Create: `posts/2026-01-01-first-post.org`
- Create: `posts/2026-07-23-second-post.org`
- Modify: `publish.el`

**Interfaces:**
- Consumes: the `org-publish-project-alist` list from Task 3.
- Produces: a `"posts"` component publishing `posts/*.org` to `public/posts/`, with `org-publish`'s `:auto-sitemap` mechanism generating `posts/index.org` (source-tree side effect, gitignored) → `public/posts/index.html` (a blog index sorted newest-first). Defines helper functions `rd/sitemap-format-entry` and `rd/sitemap-function`, which Task 5's RSS component does **not** reuse (RSS defines its own equivalents) — but both follow the same "return nil to omit an entry" convention, so Task 5's reviewer can recognize the pattern.

- [ ] **Step 1: Create two sample posts with distinct dates**

`posts/2026-01-01-first-post.org`:
```org
#+TITLE: First Post
#+DATE: <2026-01-01 Thu>
#+OPTIONS: toc:nil num:nil

This is the first post.
```

`posts/2026-07-23-second-post.org`:
```org
#+TITLE: Second Post
#+DATE: <2026-07-23 Thu>
#+OPTIONS: toc:nil num:nil

This is the second, more recent post.
```

- [ ] **Step 2: Add the posts component with a custom sitemap**

In `publish.el`, add these two functions above the `(setq org-publish-project-alist ...)` form:
```elisp
(defun rd/sitemap-format-entry (entry style project)
  "Format ENTRY as a dated, linked list item, or nil to omit it.
Omits ENTRY when it is the generated sitemap/rss file itself, so a
rebuild never lists the index (or feed) as one of its own posts."
  (cond
   ((not (stringp entry)) entry)
   ((member (file-name-nondirectory entry) '("index.org" "rss.org")) nil)
   (t (format "%s [[file:%s][%s]]"
              (format-time-string "%Y-%m-%d" (org-publish-find-date entry project))
              entry
              (org-publish-find-title entry project)))))

(defun rd/sitemap-function (title list)
  "Render the posts sitemap LIST as an org document titled TITLE.
Drops entries that `rd/sitemap-format-entry' omitted (nil)."
  (concat "#+TITLE: " title "\n\n"
          (org-list-to-org
           (org-remove-if (lambda (elem) (and (listp elem) (null (car elem))))
                           list))))
```

Then update `org-publish-project-alist` to:
```elisp
(setq org-publish-project-alist
      '(("pages"
         :base-directory "pages/"
         :base-extension "org"
         :publishing-directory "public/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil)

        ("assets"
         :base-directory "assets/"
         :base-extension "css\\|png\\|jpg\\|jpeg\\|gif\\|svg\\|ico\\|webp"
         :publishing-directory "public/"
         :recursive t
         :publishing-function org-publish-attachment)

        ("posts"
         :base-directory "posts/"
         :base-extension "org"
         :exclude "rss\\.org\\'"
         :publishing-directory "public/posts/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil
         :auto-sitemap t
         :sitemap-filename "index.org"
         :sitemap-title "Posts"
         :sitemap-style list
         :sitemap-sort-files anti-chronologically
         :sitemap-format-entry rd/sitemap-format-entry
         :sitemap-function rd/sitemap-function)

        ("website" :components ("pages" "assets" "posts"))))
```

- [ ] **Step 3: Rebuild**

Run:
```bash
rm -rf public
emacs --batch -l publish.el -f org-publish-all
```
Expected: exits 0, no `Error` in output.

- [ ] **Step 4: Verify both posts were published**

Run:
```bash
grep -q "This is the first post" public/posts/first-post.html
grep -q "This is the second" public/posts/second-post.html
```
Expected: both exit 0.

- [ ] **Step 5: Verify the blog index lists the newer post first**

Run:
```bash
first_line=$(grep -n "Second Post" public/posts/index.html | head -1 | cut -d: -f1)
second_line=$(grep -n "First Post" public/posts/index.html | head -1 | cut -d: -f1)
test -n "$first_line" -a -n "$second_line" -a "$first_line" -lt "$second_line"
```
Expected: exits 0 (Second Post appears before First Post in the HTML).

- [ ] **Step 6: Verify the generated sitemap source file is gitignored, not tracked**

Run:
```bash
git check-ignore posts/index.org
```
Expected: prints `posts/index.org` and exits 0 (confirms `.gitignore` from Task 1 already covers it).

- [ ] **Step 7: Commit**

```bash
git add publish.el posts
git commit -m "Add posts component with newest-first blog index"
```

---

### Task 5: `publish.el` — RSS feed via ox-rss

**Files:**
- Modify: `publish.el`

**Interfaces:**
- Consumes: the `org-publish-project-alist` list and sample posts from Task 4.
- Produces: an `"rss"` component publishing `public/rss.xml`, bootstrapping `ox-rss` from MELPA into a repo-local `.packages/` directory (gitignored) at build time — no manual package install step required for a fresh checkout. Adds `"rss"` to `"website"`'s `:components`.

- [ ] **Step 1: Add the MELPA/ox-rss bootstrap to the top of publish.el**

Insert this block in `publish.el`, immediately after the `default-directory` line and before `(require 'org)`:
```elisp
(require 'package)
(setq package-user-dir (expand-file-name ".packages" default-directory))
(setq package-archives '(("melpa" . "https://melpa.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))
(dolist (pkg '(ox-rss))
  (unless (package-installed-p pkg)
    (package-install pkg)))
```

- [ ] **Step 2: Add `(require 'ox-rss)` alongside the other requires**

`publish.el` should now have, near the top:
```elisp
(require 'org)
(require 'ox-publish)
(require 'ox-rss)
```

- [ ] **Step 3: Add the RSS helper functions**

Add these below the `rd/sitemap-function` definition from Task 4:
```elisp
(defun rd/rss-publish-to-rss (plist filename pub-dir)
  "Publish FILENAME via `org-rss-publish-to-rss', but only when
FILENAME is the generated rss.org sitemap file — every other file
`org-publish' hands this component is a real post, which the RSS
component must not try to export a second time."
  (when (equal "rss.org" (file-name-nondirectory filename))
    (org-rss-publish-to-rss plist filename pub-dir)))

(defun rd/rss-format-entry (entry style project)
  "Format ENTRY as an RSS item entry, or nil to omit it.
Omits ENTRY when it is the generated sitemap/rss file itself."
  (cond
   ((not (stringp entry)) entry)
   ((member (file-name-nondirectory entry) '("index.org" "rss.org")) nil)
   (t
    (let* ((title (org-publish-find-title entry project))
           (date (format-time-string "%Y-%m-%d" (org-publish-find-date entry project)))
           (link (concat "posts/" (file-name-sans-extension entry) ".html")))
      (with-temp-buffer
        (org-mode)
        (insert (format "* %s\n" title))
        (org-set-property "RSS_PERMALINK" link)
        (org-set-property "PUBDATE" date)
        (buffer-string))))))

(defun rd/rss-format-feed (title list)
  "Render the RSS feed LIST as an org document titled TITLE.
Drops entries that `rd/rss-format-entry' omitted (nil)."
  (concat "#+TITLE: " title "\n\n"
          (org-list-to-subtree
           (org-remove-if (lambda (elem) (and (listp elem) (null (car elem))))
                           list)
           1 '(:icount "" :istart ""))))
```

- [ ] **Step 4: Add the rss component and add it to website's components**

Update `org-publish-project-alist` in `publish.el` to:
```elisp
(setq org-publish-project-alist
      '(("pages"
         :base-directory "pages/"
         :base-extension "org"
         :publishing-directory "public/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil)

        ("assets"
         :base-directory "assets/"
         :base-extension "css\\|png\\|jpg\\|jpeg\\|gif\\|svg\\|ico\\|webp"
         :publishing-directory "public/"
         :recursive t
         :publishing-function org-publish-attachment)

        ("posts"
         :base-directory "posts/"
         :base-extension "org"
         :exclude "rss\\.org\\'"
         :publishing-directory "public/posts/"
         :recursive nil
         :publishing-function org-html-publish-to-html
         :with-toc nil
         :section-numbers nil
         :auto-sitemap t
         :sitemap-filename "index.org"
         :sitemap-title "Posts"
         :sitemap-style list
         :sitemap-sort-files anti-chronologically
         :sitemap-format-entry rd/sitemap-format-entry
         :sitemap-function rd/sitemap-function)

        ("rss"
         :base-directory "posts/"
         :base-extension "org"
         :exclude "index\\.org\\'"
         :html-link-home "https://robotdisco.github.io/"
         :html-link-use-abs-url t
         :publishing-directory "public/"
         :publishing-function rd/rss-publish-to-rss
         :section-numbers nil
         :auto-sitemap t
         :sitemap-filename "rss.org"
         :sitemap-title "RobotDisco"
         :sitemap-style list
         :sitemap-sort-files anti-chronologically
         :sitemap-function rd/rss-format-feed
         :sitemap-format-entry rd/rss-format-entry)

        ("website" :components ("pages" "assets" "posts" "rss"))))
```

- [ ] **Step 5: Rebuild**

Run:
```bash
rm -rf public .packages
emacs --batch -l publish.el -f org-publish-all
```
Expected: exits 0, no `Error` in output. (First run downloads `ox-rss` from MELPA — expect a few seconds' delay and `Contacting host: melpa.org` in the output.)

- [ ] **Step 6: Verify the feed exists and is well-formed**

Run:
```bash
test -f public/rss.xml
grep -q "<rss" public/rss.xml
grep -q "First Post" public/rss.xml
grep -q "Second Post" public/rss.xml
```
Expected: all four commands exit 0.

- [ ] **Step 7: Verify the feed lists the newer post first**

Run:
```bash
first_line=$(grep -n "Second Post" public/rss.xml | head -1 | cut -d: -f1)
second_line=$(grep -n "First Post" public/rss.xml | head -1 | cut -d: -f1)
test -n "$first_line" -a -n "$second_line" -a "$first_line" -lt "$second_line"
```
Expected: exits 0.

- [ ] **Step 8: Verify posts/rss.org and .packages/ are gitignored**

Run:
```bash
git check-ignore posts/rss.org .packages
```
Expected: prints both paths and exits 0.

- [ ] **Step 9: Commit**

```bash
git add publish.el
git commit -m "Add RSS component via ox-rss"
```

---

### Task 6: End-to-end local preview verification

**Files:**
- None created or modified — this task only verifies the site that Tasks 1–5 already built.

**Interfaces:**
- Consumes: `public/` as built by Task 5's final `org-publish-all` run.
- Produces: nothing persisted — a verification record that the whole site is servable and internally consistent.

- [ ] **Step 1: Do a completely clean rebuild**

Run:
```bash
rm -rf public .packages
emacs --batch -l publish.el -f org-publish-all
```
Expected: exits 0, no `Error` in output.

- [ ] **Step 2: Start a local static server against public/**

Run:
```bash
python3 -m http.server 8000 --directory public &
sleep 1
```
Expected: server starts in the background; no immediate error.

- [ ] **Step 3: Fetch every page and the feed, verify HTTP 200 and expected content**

Run:
```bash
curl -sf -o /dev/null -w "%{http_code}\n" http://localhost:8000/index.html
curl -sf http://localhost:8000/about.html | grep -q "A bit about me"
curl -sf http://localhost:8000/posts/index.html | grep -q "Second Post"
curl -sf http://localhost:8000/posts/first-post.html | grep -q "This is the first post"
curl -sf http://localhost:8000/styles/style.css | grep -q "color-scheme"
curl -sf http://localhost:8000/rss.xml | grep -q "<rss"
```
Expected: the first command prints `200`; every other command exits 0.

- [ ] **Step 4: Stop the local server**

Run:
```bash
kill %1
```
Expected: server process terminates, no live URL remains — matching the spec's "local preview only, no live site yet."

- [ ] **Step 5: Confirm the working tree is clean (nothing untracked besides gitignored output)**

Run:
```bash
git status --porcelain
```
Expected: no output (everything from Tasks 1–5 was already committed; `public/` and `.packages/` don't show because they're gitignored).

---

## Self-Review Notes

**Spec coverage:** `pages/` → Task 1+2. `posts/` → Task 4. `assets/styles/` + `assets/images/` → Task 1+3. `public/` gitignored → Task 1 (.gitignore) verified throughout. `publish.el` four-component structure → Tasks 2–5. Custom newest-first sitemap → Task 4. RSS via `ox-rss` → Task 5. Local build/preview, no live URL → Task 6. Repo rename and CI explicitly out of scope → not touched by any task, called out in Global Constraints.

**Placeholder scan:** no TBD/TODO markers; every step has runnable code or commands with concrete expected output.

**Type/name consistency:** `org-publish-project-alist` and the `"website"` master project name are introduced in Task 2 and referenced identically in Tasks 3–5. `rd/sitemap-format-entry` / `rd/sitemap-function` (Task 4) and `rd/rss-format-entry` / `rd/rss-format-feed` / `rd/rss-publish-to-rss` (Task 5) are distinct, non-colliding names, each defined once and used once, in the component that defines them.
