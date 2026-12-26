#!/usr/bin/env bash
# Checks the site files before deploy. Runs in CI and locally:
#   .github/scripts/check-site.sh
# Bash only. If started with another shell (zsh, sh), rerun under plain bash.
case "${BASH_VERSION:-none}:${SHELLOPTS:-}" in
  none:*|*posix*) exec bash "$0" "$@" ;;
esac
set -euo pipefail
set -f  # no glob expansion when splitting lines into words

cd "$(dirname "$0")/../.."
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

# Every HTML page in the site, wherever it lives.
pages=$(find . -name '*.html' -not -path './.git/*' -not -path './node_modules/*' | sed 's|^\./||' | sort)
[ -f index.html ] || err "index.html is missing"
[ -f 404.html ] || err "404.html is missing"

# resolve <from-file> <ref>: prints the file a local link points at ("" for a same-page link).
resolve() {
  local from=$1 ref=$2 target
  target=${ref%%#*}
  target=${target%%\?*}
  case "$target" in
    "") echo ""; return ;;
    /*) target=${target#/} ;;
    *) target="$(dirname "$from")/$target"; target=${target#./} ;;
  esac
  case "$target" in
    "") target=index.html ;;
    */) target="${target}index.html" ;;
  esac
  echo "$target"
}
# has_id <file> <id>: the page has an element with that id.
has_id() { grep -qE "id=\"$2\"" "$1"; }

# 1. Every local href/src in every page points at a real file, and every #anchor at a real id.
for page in $pages; do
  refs=$(grep -oE '(href|src)="[^"]*"' "$page" | sed -E 's/^(href|src)="//; s/"$//' || true)
  for ref in $refs; do
    case "$ref" in
      http:*|https:*|//*|mailto:*|tel:*|data:*) continue ;;
    esac
    frag=""
    case "$ref" in *\#*) frag=${ref#*#} ;; esac
    case "$ref" in /privacy/|/terms/) [ -f "${ref#/}index.html" ] || continue ;; esac  # legal pages come from the legal pass
    target=$(resolve "$page" "$ref")
    [ -n "$target" ] || target=$page
    if [ -f "$target" ]; then :
    elif [ -f "$target.html" ]; then target="$target.html"
    elif [ -f "$target/index.html" ]; then target="$target/index.html"
    else err "$page links to $ref but $target does not exist"; continue
    fi
    if [ -n "$frag" ] && [ "${target##*.}" = html ]; then
      has_id "$target" "$frag" || err "$page links to $ref but $target has no id=\"$frag\""
    fi
  done
done

# 1b. Every import in the site's own JS points at a real file. No bare package names.
jsfiles=$(find . -name '*.js' -not -path './.git/*' -not -path './.github/*' -not -path './shared/vendor/*' -not -path './node_modules/*' | sed 's|^\./||' | sort)
for js in $jsfiles; do
  # Comment lines are skipped, so examples in comments do not count.
  imps=$(grep -vE '^[[:space:]]*(//|/?\*)' "$js" | grep -oE "(from|import)[[:space:]]*\(?[[:space:]]*['\"][^'\"]+['\"]" | sed -E "s/^[^'\"]*['\"]//; s/['\"]$//" || true)
  for imp in $imps; do
    case "$imp" in
      /*) target=${imp#/} ;;
      .*) target="$(dirname "$js")/$imp" ;;
      *) err "$js imports \"$imp\". Browsers need a path like ./x.js or /shared/x.js"; continue ;;
    esac
    [ -f "$target" ] || err "$js imports $imp but $target does not exist"
  done
done

# 1c. No inline scripts. The CSP blocks them, so they would silently not run.
for page in $pages; do
  # <script type="application/ld+json"> is data, not code. The CSP ignores it, so it is allowed.
  nold=$(grep -vE '<script type="application/ld\+json">' "$page" || true)
  if echo "$nold" | grep -qE '<script( [^>]*)?>[[:space:]]*[^<[:space:]]' || echo "$nold" | grep -E '<script' | grep -vq 'src='; then
    err "$page has an inline <script>. Move it to a .js file."
  fi
done

# 1c2. Brand files: the logo, icons, manifest and default social image exist, and the manifest's icons resolve.
for f in favicon.svg apple-touch-icon.png site.webmanifest shared/brand/logo.svg shared/brand/logo-on-dark.svg shared/brand/logo-mono.svg \
  shared/brand/logo-wordmark.svg shared/brand/icon-32.png shared/brand/icon-192.png shared/brand/icon-512.png shared/brand/og-default.png; do
  [ -s "$f" ] || err "brand file $f is missing"
done
if [ -s site.webmanifest ]; then
  for src in $(grep -oE '"src": *"[^"]+"' site.webmanifest | sed -E 's/.*"(\/[^"]+)"/\1/'); do
    [ -s ".$src" ] || err "site.webmanifest points at $src, which is missing"
  done
fi

# 1d. The glass top bar and plain footer are on every page; the old thumb index and folio are gone.
# It is <header class="bar"> holding <nav class="bar-nav" aria-label="Sections"> with five links, plus a brand link home.
tabs="web-design research startup-work projects experience"
tabpages="index.html web-design/index.html research/index.html startup-work/index.html projects/index.html experience/index.html education/index.html"
# bar_block <file>: prints the header.bar markup.
bar_block() { awk '/<header class="bar"/{p=1} p{print} /<\/header>/{if(p) exit}' "$1"; }
# nav_block <file>: prints the <nav> inside it.
nav_block() { bar_block "$1" | awk '/<nav /{p=1} p{print} /<\/nav>/{if(p) exit}'; }
for page in $pages; do
  if grep -qE 'class="tabbar|<header class="tabbar|class="thumbs"|class="folio"' "$page"; then err "$page still has the old thumb index, folio or top bar"; fi
  block=$(bar_block "$page")
  [ -n "$block" ] || { err "$page has no top bar (<header class=\"bar\">)"; continue; }
  nb=$(nav_block "$page")
  echo "$nb" | grep -q 'aria-label="Sections"' || err "$page top bar nav has no aria-label=\"Sections\""
  for t in $tabs; do
    echo "$nb" | grep -q "href=\"/$t/\"" || err "$page top bar has no link to /$t/"
  done
  n=$(echo "$nb" | grep -oE '<a ' | wc -l | tr -d ' ')
  echo "$nb" | grep -q 'href="/code/"' || err "$page top bar has no link to /code/"
  # Eight links: the five tabs, Education, Code and Gallery. Fewer where a page leans on shared/nav.js to add the rest.
  if [ "$n" = 8 ]; then
    echo "$nb" | grep -q 'href="/education/"' || err "$page top bar has 8 links but none to /education/"
    echo "$nb" | grep -q 'href="/gallery/"' || err "$page top bar has 8 links but none to /gallery/"
  elif [ "$n" != 6 ] && [ "$n" != 7 ]; then err "$page top bar nav has $n links, want 8 (or 6 or 7 where nav.js adds the rest)"; fi
  echo "$block" | grep -qE '<a class="bar-brand" href="/"' || err "$page top bar has no brand link home"
  echo "$block" | grep -q 'class="bar-menu"' || err "$page top bar has no menu button"
  grep -q 'class="site-footer"' "$page" || err "$page has no footer (footer.site-footer)"
  foot=$(awk '/<footer class="site-footer"/{p=1} p{print} /<\/footer>/{if(p) exit}' "$page")
  for l in 'href="/privacy/"' 'href="/terms/"' 'href="/#contact"' 'github.com/abasheer-rion' 'linkedin.com/in/ayanbasheer' 'href="/news/"'; do
    case "$page:$l" in *_gallery.html:*news*) continue ;; esac  # model test page, not deployed
    echo "$foot" | grep -q "$l" || err "$page footer has no link $l"
  done
  if grep -qiE 'colophon|class="folio|prefers-reduced-motion' "$page"; then err "$page mentions colophon, a folio or reduced motion"; fi
  grep -q 'class="skip"' "$page" || err "$page has no skip link"
  grep -q '/shared/base.css' "$page" || err "$page does not load /shared/base.css"
  grep -q '/shared/nav.js' "$page" || err "$page does not load /shared/nav.js (the top bar needs it)"
  # The skip link comes before the bar.
  sk=$(grep -n 'class="skip"' "$page" | head -1 | cut -d: -f1); hb=$(grep -n '<header class="bar"' "$page" | head -1 | cut -d: -f1)
  [ -z "$sk" ] || [ -z "$hb" ] || [ "$sk" -lt "$hb" ] || err "$page has the skip link after the top bar"
done
# shared/nav.js adds a sixth link, Code, to the bar on every page. Say so while its page is not built yet (does not fail).
if grep -q "'/code/'" shared/nav.js && [ ! -f code/index.html ]; then
  echo "NOTE: the top bar links to /code/ (shared/nav.js) but code/index.html does not exist yet." >&2
fi
# A tab page marks its tab aria-current="page" (home marks none).
for page in $tabpages; do
  [ -f "$page" ] || { err "$page is missing"; continue; }
  want="/$(dirname "$page")/"; [ "$page" = index.html ] && want="/"
  n=$( (nav_block "$page" | grep -o 'aria-current' || true) | wc -l | tr -d ' ')
  if [ "$want" = "/" ]; then
    [ "$n" = 0 ] || err "$page (home) marks $n top bar links as current, want 0"
  else
    [ "$n" = 1 ] || err "$page marks $n top bar links as current, want 1"
    nav_block "$page" | grep -qE "href=\"$want\"( [^>]*)? aria-current=\"page\"" || err "$page does not mark $want as the current tab"
  fi
done

# 1d2. Every project page (/<tab>/<slug>/index.html) marks its own tab aria-current="true" in the top bar,
# and has a link back to its tab.
for t in $tabs; do
  for page in $(find "$t" -mindepth 2 -maxdepth 2 -name index.html 2>/dev/null | sort); do
    n=$(nav_block "$page" | grep -oE 'aria-current="(page|true)"' | wc -l | tr -d ' ')
    [ "$n" = 1 ] || err "$page marks $n tab links as current, want 1"
    nav_block "$page" | grep -qE "href=\"/$t/\"( [^>]*)? aria-current=\"true\"" || err "$page does not mark /$t/ as its tab"
    grep -qE "class=\"back-link\" href=\"/$t/\"" "$page" || err "$page has no back link to /$t/"
  done
done

# 1d3. Every <img> in a page has width and height, so nothing jumps while it loads.
for page in $pages; do
  bad=$(grep -oE '<img [^>]*>' "$page" | grep -vE 'width="[0-9]+"' | head -1 || true)
  [ -z "$bad" ] || err "$page has an <img> with no width: $bad"
  bad=$(grep -oE '<img [^>]*>' "$page" | grep -vE 'height="[0-9]+"' | head -1 || true)
  [ -z "$bad" ] || err "$page has an <img> with no height: $bad"
done

# 1d4. Photos in the site stay small (200 KB). Optimize to WebP or AVIF first.
while IFS= read -r f; do
  size=$(wc -c < "$f" | tr -d ' ')
  [ "$size" -le 204800 ] || err "$f is $size bytes, over 200 KB. Optimize it."
done < <(find . -type f \( -name '*.webp' -o -name '*.avif' -o -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' \) -not -path './.git/*' -not -path './docs/*')

# 1d5. The owner asked that one personal project never appears on the site. Keep it out of every file.
if grep -rIilE 'park[ -]?with[ -]?love' --exclude-dir=.git --exclude-dir=.github . >/dev/null 2>&1; then
  err "the site mentions a project the owner asked to keep off it: $(grep -rIilE 'park[ -]?with[ -]?love' --exclude-dir=.git --exclude-dir=.github . | tr '\n' ' ')"
fi

# 1d6. The /code/ page reads data/github.json. It must exist, parse, carry a date, and list no private repo.
if [ -f code/index.html ]; then
  if [ ! -s data/github.json ]; then err "data/github.json is missing (code/ needs it)"
  else
    grep -qE '"fetched_at": *"[0-9]{4}-[0-9]{2}-[0-9]{2}"' data/github.json || err "data/github.json has no fetched_at date"
    grep -qE '"counts": *\[' data/github.json || err "data/github.json has no calendar counts"
    if grep -qE '"isPrivate"|"is_private": *true' data/github.json; then err "data/github.json carries private repo entries"; fi
    if command -v node >/dev/null 2>&1; then
      node -e 'JSON.parse(require("fs").readFileSync("data/github.json","utf8"))' 2>/dev/null || err "data/github.json is not valid JSON"
    fi
  fi
  grep -q "<loc>https://endyland.com/code/</loc>" sitemap.xml || err "sitemap.xml does not list /code/"
fi

# 1d7. The Education tab: nav.js adds its link, the sitemap lists it, and it carries no private school records.
if [ -f education/index.html ]; then
  grep -q "'/education/'" shared/nav.js || err "shared/nav.js does not add the Education link to the top bar"
  grep -q "<loc>https://endyland.com/education/</loc>" sitemap.xml || err "sitemap.xml does not list /education/"
  for f in $(grep -rl --include='*.html' 'class="bar-nav"' . | grep -v '^./_'); do
    grep -q '<li><a href="/education/"' "$f" || err "$f has a top bar without the Education link in its markup"
  done
  if grep -qiE '\bGPA\b|grade point|student id|date of birth|semester hours|credit hours' education/index.html; then
    err "education/index.html mentions a GPA, grades, an ID, a birth date or credit hours"
  fi
fi

# 1d7b. The Gallery tab: every top bar carries its link, nav.js knows it, the sitemap lists it, and each photo is a
# local WebP with alt text, width and height.
if [ -f gallery/index.html ]; then
  grep -q "'/gallery/'" shared/nav.js || err "shared/nav.js does not add the Gallery link to the top bar"
  grep -q "<loc>https://endyland.com/gallery/</loc>" sitemap.xml || err "sitemap.xml does not list /gallery/"
  for f in $(grep -rl --include='*.html' 'class="bar-nav"' . | grep -v '^./_'); do
    grep -q '<li><a href="/gallery/"' "$f" || err "$f has a top bar without the Gallery link in its markup"
  done
  for img in $(grep -oE 'class="g-img" src="[^"]+"' gallery/index.html | sed -E 's/.*src="//; s/"$//'); do
    [ -f "${img#/}" ] || err "gallery/index.html uses $img but the file is missing"
  done
  grep -oE '<img class="g-img"[^>]*>' gallery/index.html | grep -vqE 'alt="[^"]+"' && err "gallery/index.html has a photo with no alt text" || true
fi

# 1d8. News: data/news.json parses, each item is complete with a local picture, and the static HTML on /news/ and
# the home strip matches it (scripts/add-news.mjs writes both; after a hand edit run it with --sync).
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY' || fail=1
import json, os, re, sys
bad = 0
def err(m):
    global bad; bad = 1; print("FAIL: " + m, file=sys.stderr)
try:
    items = json.load(open("data/news.json"))["items"]
    page, home = open("news/index.html").read(), open("index.html").read()
except Exception as e:
    print("FAIL: news files are missing or data/news.json is not valid JSON: %s" % e, file=sys.stderr); sys.exit(1)
for it in items:
    for k in ("id", "date", "title", "summary", "url", "image", "alt", "width", "height"):
        if not it.get(k): err("news item %s has no %s" % (it.get("id"), k))
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(it.get("date"))): err("news item %s has a bad date" % it.get("id"))
    img = str(it.get("image", ""))
    if not img.startswith("/news/img/") or not os.path.isfile(img[1:]): err("news item %s picture is missing: %s" % (it.get("id"), img))
    if "—" in json.dumps(it, ensure_ascii=False): err("news item %s has an em dash" % it.get("id"))
ids = [it.get("id") for it in items]
dates = [str(it.get("date")) for it in items]
if len(set(ids)) != len(ids): err("data/news.json repeats an id")
if dates != sorted(dates, reverse=True): err("data/news.json is not newest first")
if re.findall(r'<li class="nw" id="([^"]+)"', page) != ids: err("news/index.html is out of step with data/news.json (run add-news.mjs --sync)")
if re.findall(r'href="/news/#([^"]+)"', home) != ids[:3]: err("the home Latest strip is out of step with data/news.json (run add-news.mjs --sync)")
import html
for it in items:
    if html.escape(str(it.get("summary")), quote=True).replace("&#x27;", "&#39;") not in page: err("news/index.html has an old summary for %s" % it.get("id"))
if "<loc>https://endyland.com/news/</loc>" not in open("sitemap.xml").read(): err("sitemap.xml does not list /news/")
if bad: sys.exit(1)
PY
fi

# 1e. Every sitemap address is a real page.
if [ -f sitemap.xml ]; then
  for loc in $(grep -oE '<loc>[^<]+</loc>' sitemap.xml | sed -E 's|<loc>https://endyland\.com/?||; s|</loc>||'); do
    f="${loc}index.html"; [ -n "$loc" ] || f=index.html
    case "$loc" in privacy/|terms/) [ -f "$f" ] || continue ;; esac  # legal pages come from the legal pass
    [ -f "$f" ] || err "sitemap.xml lists /$loc but $f does not exist"
  done
fi

# 1e2. The sitemap lists /privacy/ and /terms/, and once those pages exist they carry the same chrome (checked above).
for loc in privacy terms; do
  grep -q "<loc>https://endyland.com/$loc/</loc>" sitemap.xml || err "sitemap.xml does not list /$loc/"
done

# 1e3. Shared CSS and JS ignore reduced motion, and have no drop caps or colophon.
for f in $(find shared -maxdepth 1 -type f \( -name '*.css' -o -name '*.js' \)); do
  if grep -qE 'prefers-reduced-motion|first-letter|dropcap|colophon' "$f"; then err "$f has a reduced-motion rule, a drop cap or a colophon"; fi
done

# 1e4. Search metadata on every sitemap page: unique title (60 characters or fewer, home may be longer) and description
# (155 or fewer), canonical equal to the sitemap address, an og:image that exists with width and height, a Twitter card,
# icons, one <h1>, valid JSON-LD with a BreadcrumbList on non-home pages, no noindex, and no clashes between pages.
if command -v python3 >/dev/null 2>&1 && [ -f sitemap.xml ]; then
  python3 - <<'PY' || fail=1
import re, os, json, sys
bad = 0
def err(m):
    global bad; bad = 1; print("FAIL: " + m, file=sys.stderr)
locs = re.findall(r"<loc>https://endyland\.com/([^<]*)</loc>", open("sitemap.xml").read())
titles, descs = {}, {}
for loc in locs:
    f = loc + "index.html"
    if not os.path.isfile(f): continue  # missing pages are reported by the sitemap check
    s = open(f).read(); head = s.split("</head>")[0]; body = s[len(head):]
    if "noindex" in head: err(f + " is in the sitemap but has noindex")
    if not re.search(r'<html lang="[a-z-]+"', s): err(f + " has no lang on <html>")
    if 'name="viewport"' not in head: err(f + " has no viewport meta")
    t = re.search(r"<title>(.*?)</title>", head, re.S)
    t = t.group(1).strip() if t else ""
    if not t: err(f + " has no <title>")
    elif len(t) > 60 and loc != "": err(f + " title is %d characters, want 60 or fewer" % len(t))
    if t in titles: err(f + " has the same title as " + titles[t])
    titles[t] = f
    d = re.search(r'<meta name="description" content="([^"]*)"', head)
    d = d.group(1) if d else ""
    if not d: err(f + " has no meta description")
    elif len(d) > 155: err(f + " description is %d characters, want 155 or fewer" % len(d))
    if d in descs: err(f + " has the same description as " + descs[d])
    descs[d] = f
    c = re.search(r'<link rel="canonical" href="([^"]*)"', head)
    if not c or c.group(1) != "https://endyland.com/" + loc: err(f + " canonical is not https://endyland.com/" + loc)
    for p in ("og:title", "og:description", "og:url", "og:type", "og:site_name", "og:image", "og:image:width", "og:image:height", "og:image:alt"):
        if 'property="%s"' % p not in head: err(f + " has no " + p)
    if 'name="twitter:card" content="summary_large_image"' not in head: err(f + " has no summary_large_image Twitter card")
    m = re.search(r'property="og:image" content="https://endyland\.com/([^"]+)"', head)
    if not m or not os.path.isfile(m.group(1)): err(f + " og:image does not point at a file in the site")
    og = re.search(r'property="og:url" content="([^"]*)"', head)
    if not og or og.group(1) != "https://endyland.com/" + loc: err(f + " og:url differs from the canonical")
    for need in ('rel="icon" href="/favicon.svg"', 'rel="apple-touch-icon"', 'rel="manifest"', 'name="theme-color"'):
        if need not in head: err(f + " head lacks " + need)
    if len(re.findall(r"<h1[ >]", body)) != 1: err(f + " does not have exactly one <h1>")
    blocks = re.findall(r'<script type="application/ld\+json">(.*?)</script>', head, re.S)
    if not blocks: err(f + " has no JSON-LD")
    for b in blocks:
        try: data = json.loads(b)
        except Exception as e: err(f + " JSON-LD does not parse: %s" % e); continue
        types = json.dumps(data)
        if loc == "":
            for need in ('"Person"', '"WebSite"'):
                if need not in types: err(f + " JSON-LD lacks " + need)
        elif '"BreadcrumbList"' not in types: err(f + " JSON-LD has no BreadcrumbList")
if bad: sys.exit(1)
PY
fi

# 1f. No em dashes in page text. House style.
for page in $pages; do
  if grep -qE '—|&mdash;' "$page"; then err "$page has an em dash"; fi
done

# 1e5. robots.txt names the sitemap and does not block the whole site.
grep -qE '^Sitemap: https://endyland\.com/sitemap\.xml' robots.txt 2>/dev/null || err "robots.txt does not point at the sitemap"
if grep -qE '^Disallow:[[:space:]]*/[[:space:]]*$' robots.txt 2>/dev/null; then err "robots.txt blocks the whole site"; fi

# 2. _redirects: 2 or 3 fields, status 301/302/307/308.
if [ -f _redirects ]; then
  n=0
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
    case "$line" in ''|\#*) continue ;; esac
    # shellcheck disable=SC2086 # split on purpose; globbing is off
    set -- $line
    if [ $# -lt 2 ] || [ $# -gt 3 ]; then
      err "_redirects line $n has $# fields: $line"
    else
      if [ $# -eq 3 ]; then
        case "$3" in 301|302|307|308) ;; *) err "_redirects line $n has status $3" ;; esac
      fi
      case "$2" in
        /*)
          dest=$(resolve index.html "$2"); frag=""
          case "$2" in *\#*) frag=${2#*#} ;; esac
          if [ ! -f "$dest" ]; then err "_redirects line $n sends to $2 but $dest does not exist"
          elif [ -n "$frag" ] && ! has_id "$dest" "$frag"; then err "_redirects line $n sends to $2 but $dest has no id=\"$frag\""
          fi ;;
      esac
    fi
  done < _redirects
fi

# 3. security.txt has Contact and an Expires at least 30 days out.
sec=.well-known/security.txt
if [ -f "$sec" ]; then
  grep -qi '^Contact:' "$sec" || err "$sec has no Contact line"
  expires=$(grep -i '^Expires:' "$sec" | head -1 | sed -E 's/^[Ee]xpires:[[:space:]]*//' | tr -d '\r')
  if [ -z "$expires" ]; then
    err "$sec has no Expires line"
  else
    # GNU date first, then BSD (macOS) date.
    exp_s=$(date -u -d "$expires" +%s 2>/dev/null \
      || date -u -j -f '%Y-%m-%dT%H:%M:%S' "$(echo "$expires" | sed -E 's/(\.[0-9]+)?Z$//')" +%s 2>/dev/null \
      || echo "")
    if [ -z "$exp_s" ]; then
      err "$sec Expires is not a date: $expires"
    else
      days=$(( (exp_s - $(date -u +%s)) / 86400 ))
      if [ "$days" -lt 0 ]; then
        err "$sec expired on $expires"
      elif [ "$days" -lt 30 ]; then
        err "$sec expires in $days days ($expires). Push the date out."
      fi
    fi
  fi
else
  err "$sec is missing"
fi

# 4. _headers sets a Content-Security-Policy.
grep -q 'Content-Security-Policy' _headers 2>/dev/null || err "_headers has no Content-Security-Policy"
if grep -E 'Content-Security-Policy' _headers 2>/dev/null | grep -oE "script-src[^;]*" | grep -qE "unsafe-inline|unsafe-eval"; then
  err "_headers script-src allows unsafe-inline or unsafe-eval"
fi

# 5. No file over 25 MiB (Cloudflare Pages limit).
limit=$((25 * 1024 * 1024))
while IFS= read -r f; do
  size=$(wc -c < "$f" | tr -d ' ')
  [ "$size" -le "$limit" ] || err "$f is $size bytes, over the 25 MiB Pages limit"
done < <(find . -type f -not -path './.git/*')

if [ "$fail" -ne 0 ]; then
  echo "Site checks failed." >&2
  exit 1
fi
echo "Site checks passed."
