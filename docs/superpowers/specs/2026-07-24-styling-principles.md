# Styling Principles — Derived from Existing Org-Mode Blogs

**Purpose:** reference doc for future styling decisions on this site (nav in
Task 6, blog index in Task 4, ongoing `style.css` work). Not a set of rules
to follow mechanically — a record of what converged across real examples,
so choices later can be made with that context instead of from scratch.

## Method

Five sites were examined two ways:

1. `WebFetch` on each URL — gets prose commentary. Useful for the four posts
   that are *about* the author's own blogging setup (andreyor.st,
   randyridenour.net, chanmo.github.io, diego.codes) since they describe
   their own design reasoning in words. Useless for CSS specifics, since
   WebFetch converts HTML to markdown and drops stylesheets.
2. `curl` on each page plus its linked `.css` file(s) — gets real, verified
   CSS values. This is the authoritative data below; the prose commentary
   is noted separately where it adds reasoning the CSS alone doesn't show.

Sources:
- https://andreyor.st/posts/2022-10-16-my-blogging-setup-with-emacs-and-org-mode/
- https://danliden.com
- https://randyridenour.net/posts/2024-12-17-blogging-with-org-mode.html
- https://chanmo.github.io/blog/2023/12/12/orgmode_blog.html
- https://diego.codes/post/blogging-with-org/

## Convergent principles (from prose commentary)

- **Readability over decoration, stated explicitly.** diego.codes: *"a
  simple style, trying to favour readability... not a fan of animations."*
- **No third-party dependencies for fonts/tracking.** diego.codes
  self-hosted fonts specifically to avoid Google Fonts' tracking, and
  dropped analytics/comments entirely.
- **Nav trimmed to essentials.** randyridenour.net cut their nav to three
  links (Blog/About/RSS) and removed a logo/image from the preamble.
  danliden.com's live nav is the same shape (Blog/About/Notes/RSS).
- **Org's auto-generated defaults get actively edited down, not accepted.**
  randyridenour.net wrote custom functions specifically to remove the
  "Published by…" byline from index pages.
- **The auto-generated sitemap/index needs deliberate design.** chanmo,
  explicitly: *"auto-generated index pages may not look good as a blog
  home page."* Relevant directly to Task 4's `:sitemap-function`.
- **Clean URLs** (diego.codes prefers `/post/slug/` over `slug.html`) — a
  real opinion, but a bigger structural change than this site's current
  scope (`public/posts/*.html` is already locked in the plan). Noted as a
  possible future consideration, not a v1 action.

## Concrete CSS data

| Site | Body font | Content width | Line-height | Blockquote treatment |
|---|---|---|---|---|
| **This site (current)** | Georgia → Palatino → serif | `max-width: 40rem` | `1.5` | solid `#bbb` background box |
| andreyor.st | `-apple-system, ... sans-serif` system stack | `max-width: 800px` (~50rem) | `1.6` | **left border only** (`.25em solid #eee`), muted text (`#666`), no fill; dark-mode variant swaps to `#424242`/`#bebebe` |
| danliden.com | `Georgia, serif` | `width: 95%; margin: 2% auto` (fluid %, no hard cap) | `1.4em` | **left border only** (`3px solid #ccc`), no fill |
| diego.codes | `nunito, monospace` fallback (an odd, deliberate pairing) | `max-width: 48rem` (their default utility class) | `1.725` (looser, matches their stated readability focus) | **no fill**, large decorative `"` via `:before` (`content: "\201C"`, 2em, colored accent), attribution in a semantic `<blockquote><footer>` styled smaller (`11px`) and muted (`#666`) |
| randyridenour.net | `Georgia, serif` (body) + `Merriweather, serif` (headings) + system-ui sans elsewhere | not exposed by static CSS (likely theme variables) | uses `clamp()` for fluid line-height across viewport widths — notable technique, beyond current scope | not exposed |
| chanmo.github.io | not exposed (Bulma-derived, likely utility classes in HTML) | not exposed | — | not exposed |

## What this changes about the current plan

**Blockquote — the clearest signal.** All three sites with an inspectable
blockquote rule (andreyor.st, danliden.com, diego.codes) use a **left
border + no background fill**, not a solid color box. This site's current
`background: #bbb` box is the outlier among every real example examined.
diego.codes' pattern — attribution in a smaller, muted `<footer>` inside
the `<blockquote>` — is close to what this site already did with
`.attribution` via `#+ATTR_HTML`, and validates that specific choice
(smaller + muted color for the citation). Worth reconsidering the
gray-box fill in favor of a left-border treatment to match the pattern.

**Content width — already in the right range.** `40rem` sits between
danliden's uncapped fluid width (weaker — no real ceiling on ultra-wide
screens) and diego's `48rem`/andreyor's ~`50rem`. No change indicated;
this site is, if anything, slightly narrower/more conservative than the
examples, which is a reasonable place to be.

**Nav (Task 6).** When a real nav gets added, match the convergent
pattern: essential links only (Blog/About/RSS), no logo/decorative image.

**Blog index (Task 4).** Treat the `:sitemap-function` output as a real
design surface — multiple sources call out the raw org default as
visually weak for a homepage-like listing.

**Not adopted:** diego.codes' decorative `:before` giant quote-mark glyph
and randyridenour's `clamp()`-based fluid line-height are both interesting
techniques but add more complexity than this "kept minimal for v1"
stylesheet currently calls for. Noted here in case they're wanted later,
not recommended now.
