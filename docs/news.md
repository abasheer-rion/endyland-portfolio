# News

> **Current as of:** 2026-12-03 · **Code:** `news/`, `data/news.json`, `#latest` on home, `../scripts/add-news.mjs`

`/news/` is a timeline of Ayan's own LinkedIn posts, rewritten in plain third person. Home shows the newest three.
`data/news.json` is the source. The list, the JSON-LD and the home strip are also written into the HTML, so they work
without JavaScript. The page script redraws only if the JSON differs from the HTML.

LinkedIn has no public API for personal posts and blocks logged-out fetches, so nothing updates this automatically.

## Update path 1: run the script

From `~/endyland-infra`:

```
node scripts/add-news.mjs --title "..." --date 2026-12-01 --approx --summary "Two or three plain sentences." \
  --image ~/Downloads/photo.jpg --alt "What the picture shows." \
  --url "https://www.linkedin.com/posts/..." --related /projects/safe-home/ --related-label "Safe Home"
```

- Required: `--title`, `--date`, `--summary`, `--image`.
- `--approx`: the day is a guess. Only the month is shown.
- Without `--url` the item links to the LinkedIn activity page.
- Also: `--id`, `--more-url` with `--more-label`.
- It makes the webp (needs `cwebp`), adds the item, redraws the pages, updates the sitemap date and runs the check.
- The picture must already be upright. Rotation tags are not applied.
- It does not commit or deploy.

After editing `data/news.json` by hand, run `node scripts/add-news.mjs --sync`.

## Update path 2: ask Claude

Say "update news from LinkedIn". Claude opens the logged-in activity page
(https://www.linkedin.com/in/ayanbasheer/recent-activity/all/) in the built-in browser, compares it with
`data/news.json`, and adds the missing posts with the script. You have to be signed in to LinkedIn there.

## Rules

- Only posts Ayan wrote. No reposts, no token-usage post.
- Facts from the post only. Another person's claims (for example store results) are attributed or left out.
- No customer or store names, phone numbers or addresses. Blur screens and papers in photos.
- Name people in `alt` text only when the post does.
