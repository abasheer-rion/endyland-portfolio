// News markup, shared by the News page, the home page's Latest strip and scripts/add-news.mjs (which writes the
// same markup into the HTML so the pages work without JS). Plain functions, no DOM: they return HTML strings.

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

export function esc(s) {
  return String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

// "Nov 2026" when the day is approximate, "11 Nov 2026" when it is known.
export function fmtDate(item) {
  const [y, m, d] = String(item.date).split('-').map(Number);
  const mon = MONTHS[(m || 1) - 1];
  return item.approx ? `${mon} ${y}` : `${d} ${mon} ${y}`;
}

// Machine date: month only when the day is approximate.
export function isoDate(item) {
  return item.approx ? String(item.date).slice(0, 7) : String(item.date);
}

// Items sorted newest first, ignoring anything without an id, date and title.
export function sortItems(items) {
  return (Array.isArray(items) ? items : [])
    .filter((it) => it && it.id && it.date && it.title)
    .slice()
    .sort((a, b) => String(b.date).localeCompare(String(a.date)));
}

function img(it, cls, lazy) {
  if (!it.image) return '';
  const fit = it.fit === 'contain' ? ' is-contain' : '';
  return `<img class="${cls}${fit}" src="${esc(it.image)}" width="${Number(it.width) || 800}" height="${Number(it.height) || 600}"`
    + `${lazy ? ' loading="lazy"' : ''} decoding="async" alt="${esc(it.alt)}">`;
}

// One entry on the News page.
export function entryHTML(it, index = 0) {
  const links = [];
  if (it.related) links.push(`<a href="${esc(it.related)}">Read about ${esc(it.related_label || 'the project')}</a>`);
  if (it.more && it.more.url) links.push(`<a href="${esc(it.more.url)}" rel="noopener">${esc(it.more.label || 'More')}</a>`);
  if (it.url) links.push(`<a href="${esc(it.url)}" rel="noopener">On LinkedIn</a>`);
  return `<li class="nw" id="${esc(it.id)}">
      <time class="nw-date" datetime="${esc(isoDate(it))}">${fmtDate(it)}</time>
      <article class="nw-body" aria-labelledby="${esc(it.id)}-h">
        <div class="nw-media">${img(it, 'nw-img', index > 1)}</div>
        <div class="nw-text">
          <h2 id="${esc(it.id)}-h">${esc(it.title)}</h2>
          <p>${esc(it.summary)}</p>
          <p class="nw-links">${links.join(' ')}</p>
        </div>
      </article>
    </li>`;
}

export function listHTML(items) {
  return sortItems(items).map((it, i) => entryHTML(it, i)).join('\n    ');
}

// One row in the home page's Latest strip.
export function latestRowHTML(it) {
  return `<li class="lt">
          <a href="/news/#${esc(it.id)}">
            ${img(it, 'lt-img', true)}
            <span class="lt-body">
              <time class="lt-date" datetime="${esc(isoDate(it))}">${fmtDate(it)}</time>
              <span class="lt-title">${esc(it.title)}</span>
            </span>
          </a>
        </li>`;
}

export function latestHTML(items, n = 3) {
  return sortItems(items).slice(0, n).map(latestRowHTML).join('\n        ');
}

// JSON-LD for the News page: the page, its list of posts and the breadcrumb.
export function jsonLd(items) {
  const list = sortItems(items).map((it, i) => ({
    '@type': 'ListItem',
    position: i + 1,
    item: {
      '@type': 'NewsArticle',
      '@id': `https://endyland.com/news/#${it.id}`,
      url: `https://endyland.com/news/#${it.id}`,
      headline: it.title,
      description: it.summary,
      datePublished: isoDate(it),
      ...(it.image ? { image: `https://endyland.com${it.image}` } : {}),
      author: { '@id': 'https://endyland.com/#person' },
      ...(it.url ? { sameAs: it.url } : {}),
    },
  }));
  const data = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'CollectionPage',
        '@id': 'https://endyland.com/news/#webpage',
        url: 'https://endyland.com/news/',
        name: 'News - Ayan Basheer',
        description: 'News from Ayan Basheer: hackathon awards, Argus, accelerators and startup programs, taken from his LinkedIn posts. Newest first.',
        inLanguage: 'en',
        isPartOf: { '@id': 'https://endyland.com/#website' },
        about: { '@id': 'https://endyland.com/#person' },
        mainEntity: { '@type': 'ItemList', name: 'News', itemListOrder: 'https://schema.org/ItemListOrderDescending', itemListElement: list },
      },
      {
        '@type': 'BreadcrumbList',
        itemListElement: [
          { '@type': 'ListItem', position: 1, name: 'Home', item: 'https://endyland.com/' },
          { '@type': 'ListItem', position: 2, name: 'News', item: 'https://endyland.com/news/' },
        ],
      },
    ],
  };
  return JSON.stringify(data).replace(/</g, '\\u003c');
}

// A short fingerprint of the items, written into the page so the script only redraws when the JSON changed.
export function signature(items) {
  const s = JSON.stringify(sortItems(items));
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); }
  return (h >>> 0).toString(36);
}
