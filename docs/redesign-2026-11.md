# Redesign, November 2026

> **Current as of:** 2026-12-03 · **Code:** whole `portfolio/` repo. Passes up to the first 2026-11-30 one are committed (202fc92, 59d658b, b3707ec, 4863b5e). Pass 7 is built and checked, not committed or deployed.
> Living doc. Rules for pages stay in `DESIGN.md`; this file records what the November pass changed
> and what is still open. Change history for the box is in `../../CHANGELOG.md`. All docs: `README.md` in this folder.

## Where the work lives

- `portfolio/` is its own git repo (the parent `endyland-infra` ignores it). Branch
  `portfolio/safe-home-argus-ended-refresh`. The 2026-11-11 work is commit 202fc92 and was deployed by hand.
- The 2026-11-13 pass is commits 59d658b and b3707ec. The first 2026-11-30 pass is commit 4863b5e, and its Education
  tab answers on endyland.com (checked 2026-12-03). Pass 7 sits on top as uncommitted changes. Owner rule stands: ship
  to endyland.com only when told.

## What changed

- **Home** is one long scroll: hero (gold dot canvas that follows the pointer), bio, Recently added (one big Safe Home
  card plus three more), one chapter per room (web design, projects, experience, research, startup work), contact.
  How to edit it: `home-sections.md`.
- **Navigation**: the thumb index and folio are gone. Every page has the same floating glass top bar (brand link, five
  tabs, menu button on phones) with the right tab marked. Rules are in `DESIGN.md`.
- **Look**: "printed book and brass workshop". Matte browns, paper, brass, stippled gold, serif display type.
  Banned on purpose: glass on page content, glows, gradient borders, neon, cursor spotlights on everything.
  Brand pages keep their own colors in the body.
- **All five tabs and every project page** were rewritten with fresh write-ups, drawn or screenshot visuals and
  readable layouts. Tab builders: web design, research, startup work, projects, experience.
- **Stock photos are gone.** Pages use client screenshots or drawings made for this site. No credit lines or unused
  images remain. `THIRD_PARTY.md` lists the sources.
- **Safe Home** (`/projects/safe-home/`, short link `/safehome`): HackUTD 2026 project. The first version stated no
  place or track. The 2026-11-13 section below has the verified wording. Clicking a node in the mesh animation takes it offline and packets
  reroute. Repo is private.
- **Argus** was first written as ended. That was wrong and is corrected in the 2026-11-13 section below.
- **Parity** (`/research/parity/`): built from the real repo, with the honest negative result.
- **Privacy and Terms** (`/privacy/`, `/terms/`): written, linked from every footer, in `sitemap.xml`. Privacy says no
  cookies, no forms, no accounts, and names Google Fonts and Cloudflare as the outside services.
- **Motion** follows the `/animations` skill. Reduced motion is ignored on purpose (owner decision), so no rules or
  checks for it exist in the site.
- **Check script**: `.github/scripts/check-site.sh` now checks the new bar and the absence of the old thumb index. Two
  bugs were fixed on 2026-11-11: it exited silently on the home page, and a shared-file check was skipped by a glob
  setting. It now prints "Site checks passed."

## Pass 7, dated 2026-11-30, finished 2026-12-03 (built, not committed or deployed)

LinkedIn posts read on 2026-11-30 are the source for this pass, with the repos and resumes.

- **News.** New `/news/` page with 10 items from Ayan's posts and a "Latest" strip on home. Linked from every footer and
  the phone menu. Update steps: `news.md`. The script `../scripts/add-news.mjs` is outside this repo.
- **RehabFlow.** New page `projects/rehabflow/`.
- **Argus.** Title is now "Co-Founder and Lead Engineer", April 2025 to October 2026.
- **Deeper pages.** Experience pages, several startup work, research and web design pages: more text, drawings, photos
  from the posts and faint page backgrounds (rules in `DESIGN.md`).
- **Claims corrected.** Backups were lab-tested, not run on 200+ devices. NEXUS retry and Stripe sync claims removed
  (code no longer in the repo). Claims about the RION website, Swadesi checkout and Detail Theory booking relay fixed.
  The $480K figure is marked estimated. MERCURY results are attributed to Rayan Sikkandar.
- **Privacy.** An unblurred client store photo on two Argus pages was replaced with the blurred copy.
- **Fixes.** Top bar cut off on Argus and RION pages, a white-on-white chart label, clipped Parity chart labels, an
  indented home heading.
- Replaced files are in `../_to_delete/pass7/`.

### Verified (pass 7)

- 47 pages at 1440 and 500 wide: 265 internal URLs answer 200, no CSP refusals or uncaught errors, no webp over 250 KB.
- `check-site.sh` passes. Sitemap has 46 URLs.

### Still open (pass 7)

- Not committed, pushed or deployed.
- Personal photo shortlist is waiting for approval. None of those photos are on the site.
- Owner to confirm: the list in `../../CHANGELOG.md` (2026-12-03).
- News items link to the LinkedIn activity page, not each post. Dates are month-level.
- Not re-verified in code: county API, intake, DFW and spending figures (resumes only), Argus speed numbers, and parts
  of the YoTummy, RION website, Argus site and Detail Theory pages.
- `themes/argus.md` still says not to name cofounders.
- `research-figures.py` draws an older Parity growth chart. Rerunning it would overwrite the fixed figure.
- In-store board 3D labels overlap at 500 wide. Widths under 500 were not checked in the final pass. Contrast over the
  new backgrounds was judged by eye.

## Pass of 2026-11-30 (committed as 4863b5e)

Owner asked for deeper project pages with pictures, Argus and RION under Experience, an Education tab, and fresh
GitHub numbers. Agent notes are in the session scratchpad, not in the repo.

- **Projects.** New drawn diagrams: the hosting map (endyland-infra), the request path (Claude for GoHighLevel) and
  "How it is built" (bulk email app). Sensor node hero is a render of the shared 3D model. Bench rig and FPGA show their
  existing drawings. New card thumbs where missing. Text added from the repos: uptime and the Oct 23 outage, the
  server and backups, the 48-tool route and its key check, the three sending paths and encrypted credentials.
  Safe Home unchanged. OpenDiag left out (unfinished).
- **Experience.** New role pages `experience/argus/` (lead engineer, 2025 to 2026, left after handing off, company
  continues) and `experience/rion/` (automation engineer, Sep 2025 to Jun 2026). Figures come from the existing
  startup-work pages and the resume. Every entry now has a picture. Argus resume numbers that conflict with measured
  facts stay off.
- **Education tab** (`/education/`). UT Dallas BSEE (expected May 2028) and the resume's courses with syllabus lines.
  Dallas College and Collin College courses from the transcripts. No grades, GPA, IDs or credit hours. In every top bar,
  the sitemap (now 44 pages), the social images and `check-site.sh`.
- **GitHub refresh fix.** The daily job had been green but doing nothing since 2026-11-13: without the `GH_STATS_TOKEN`
  secret it refused to overwrite the owner-token numbers and exited quietly. It now fails loudly instead, and pulls
  before pushing. `data/github.json` refreshed by hand on 2026-11-30. See `code-page.md`.
- **Fixes found while checking.** RION logo invisible on paper, duplicate RION and Argus images, two stretched
  screenshots, Calculus II term and school, RIDE course code, one overstated Cloudflare line.
- Unused images moved to `../_to_delete/pass6/`, not deleted.

### Verified (2026-11-30)

- 21 pages at 390 and 1440 wide (top bar also at 768 and 1024) with the production CSP: no sideways scroll, no broken
  images, no CSP errors. 254 internal links and assets return 200.
- Every new fact checked against its source. Privacy grep of the whole site is clean.
- `check-site.sh` passes.

### Still open (2026-11-30)

- Since committed as 4863b5e.
- The daily GitHub job will now fail every day until `GH_STATS_TOKEN` is added (or the schedule is turned off).
- Owner to confirm: Calculus II (Dallas College Summer 2025, also on the UT Dallas transcript for Fall 2025); adding
  more UT Dallas courses from the transcript; keeping New Door named on two project pages.
- HSTS: the weekly job checks for it but endyland.com sends no HSTS header.
- Home "Experience" chapter still lists only Verizon, property manager and food bank.
- Sensor node page shows the same board twice (render and live model).

## Pass of 2026-11-13 (committed as 59d658b, live)

Notes from the agents that did the work are in the session scratchpad, not in the repo. What changed:

- **Logo.** A capital E drawn as one trace. The three arms end in dots on a slant, like three antenna elements. It is
  in the top bar, favicon, apple icon, manifest and social images. Files and geometry: `brand.md`.
- **3D model kit.** Eight procedural three.js models and one viewer in `shared/models/` (sensor box, mesh, edge unit,
  patch array, FPGA board, logo, sensor node, pose). They sit beside the text on home, Projects, Safe Home, FPGA,
  sensor node, RF direction finder, Argus One and the edge board. Without WebGL 2 a WebP poster shows. Details:
  `models.md`.
- **`/code/` page.** GitHub activity: the past year as a dot plate, totals, languages, public repos. Home has a short
  strip that links to it. Data flow and the daily refresh job: `code-page.md`.
- **Search.** Unique title, description, canonical, Open Graph and Twitter tags, JSON-LD, social images and a
  41-page sitemap. Details: `seo.md`.
- **Declutter.** Small explainer text, captions that explain the page, eyebrows over every block, badges, numbering,
  stat tiles with captions and meta commentary were removed or folded into normal-size body text. Body text is 17 to
  19px, lines are 70 to 74 characters. The rules are now standing rules in `DESIGN.md`.
- **New sites.** Web design lists seven sites: Safe Home (its own page, covering the public site and UI) joins
  YoTummy, New Door, Detail Theory, Swadesi Mangoes, the RION website and endyland.com.
- **Safe Home and Argus depth.** Safe Home covers the sensors, the radio mesh, the API and the risk engine. Argus has an
  architecture diagram and the model and tuning work. Safe Home says it was Ayan's first hackathon and that the team
  won two awards, including 3rd place in the State Farm track.
- **Argus wording corrected.** Argus did not end. Ayan handed off his work and left in 2026 to spend more time on
  school and electrical engineering. The company continues under Rayan Sikkandar and team. The ended chips and past-tense
  company wording were changed on every Argus page, on home and on the tab.
- **Fact check.** Claims without a source were removed or reworded (list in the owner to-do in `../../CHANGELOG.md`).
  Examples: "cofounded" became "lead engineer", the RF array is described as designed and simulated, and the Parity
  claim is "none passed all 11 tests".
- **Fixes found while checking.** Wipe reveals never fired (the home "Recently added" heading stayed invisible); fixed in
  `shared/base.css` and `shared/motion.js`. Also: case-page flow diagrams touching the next paragraph, the 404 page
  stipple over its links on phones, breadcrumb wrapping on phones, and several phone diagram overlaps.
- **Performance.** Model posters went from PNG to WebP (804 KB to 263 KB). The model pixel ratio cap is 1.5 on phones
  and touch screens. `/data/*` is cached for 5 minutes.
- **Check script** also verifies brand files, the manifest, per-page search tags, unique titles and descriptions, and
  the GitHub data file.

## Verified (2026-11-13)

- All 41 sitemap pages at 1440 and 390 wide: no console errors, failed requests, CSP violations or sideways overflow.
- Internal links and assets returned 200 on every page checked in the verify passes.
- Model stages: 14 checks on 9 pages. Drawing stops off screen, no page errors, disposal frees the renderer. With WebGL
  off, all 7 stages on 5 pages show their poster and three.js is never requested.
- `/code/` and the home strip with the data file missing, a 404, invalid JSON or `{}`: one-line message, nothing else breaks.
- Fact check of every sitemap page against the repos, GitHub data and live sites. Corrections are in the changelog.
- Page JavaScript time in the home hero: median 2.0 ms per frame.
- `check-site.sh` passes.

## Still open (2026-11-13)

- Since committed and deployed. Items below that the 2026-11-30 pass did not close are still open.
- Facts only the owner can confirm: the list in `../../CHANGELOG.md` (2026-11-13) and the full list in the fact check.
- The daily GitHub refresh has not run on GitHub. It needs a repo secret `GH_STATS_TOKEN` to keep counting private work.
  Without it the job changes nothing and the numbers stay as fetched on 2026-11-12. See `code-page.md`.
- Hero frame rate was not re-measured cleanly: the machine was busy and software rendering gave about 8 fps. The earlier
  60 fps figure is not confirmed.
- Lighthouse mobile score (target 85) has not been rerun since the rebuild.
- Contrast of text over images and canvases was not measured.
- Not looked at on a real phone. Safe Home is 18,000 px tall on desktop and 23,000 px on phones.
- Several labels are under the 17px body target: 3D label chips and code samples (15 to 16px), breadcrumbs, footer and
  remaining figure captions (16px), edge-board model labels (14 to 15px).
- The Cloudflare tuning (HSTS, www redirect) is not live. The hosting page no longer claims it.
- Privacy and Terms are plain-language drafts. The owner should read them before ship.
- Plain headless screenshots show blank sections on home and Safe Home because reveals and WebGL need real rendering.
