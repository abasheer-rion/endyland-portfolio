# Gallery

> **Current as of:** 2026-12-25 (built and checked, not committed or deployed) · **Code:** `gallery/`, the Gallery link in every top bar, `shared/nav.js`, `docs/make-og.py`, check 1d7b in `.github/scripts/check-site.sh`

`/gallery/` shows photos from Ayan's LinkedIn posts, newest first, in a three-column masonry (two on tablets, one on phones).
Each photo has alt text, width, height, lazy loading, a short caption with month and year, and a "View the post" link.
Clicking a photo opens a lightbox (native `<dialog>`): Escape closes, Left and Right Arrow move, Tab stays inside, focus
returns to the photo. Without JavaScript the photos are plain figures.

## Files

- `gallery/index.html`: the page. The photo list is written by hand in the HTML and again in the JSON-LD (ImageGallery).
- `gallery/style.css`, `gallery/main.js`: look and lightbox. No inline scripts.
- `gallery/img/`: WebP photos, 200 KB or less each (the check enforces 204800 bytes). Names are `YYYY-MM-subject.webp`.
- `shared/brand/og/gallery.png`: social image, drawn by `docs/make-og.py`.

## Top bar

Gallery is the last link, after Code, in the markup of every page (56 files with a top bar). `shared/nav.js` has it in the
`order` list for page transitions and adds it if a page lost it. The desktop bar now holds eight links; it was checked at
761 px and wider. The phone menu lists them in a column.

## Add a photo

1. Make an upright WebP of 200 KB or less (`cwebp -q 80 in.jpg -o gallery/img/2026-12-name.webp`). Blur screens, papers and faces of people who did not post it.
2. Add an `<li class="g-item">` at the top (newest first) with `alt`, `width`, `height`, caption and date. Copy an existing one.
3. Add the same photo to the ImageObject list in the JSON-LD and raise `numberOfItems`.
4. Run `python3 docs/make-sitemap.py` and `bash .github/scripts/check-site.sh`.

## Notes and open items

- The LinkedIn post links all point at the activity page, `https://www.linkedin.com/in/ayanbasheer/recent-activity/all/`,
  because the exact post addresses were not known. Replace each `href` on "View the post" with the post address when you have it.
- The photo of teammates in a living room was re-encoded (quality 80) to get under the size limit.
- Rules for photos: only posts Ayan made, no customer or store names, name people in alt text only when the post does.
