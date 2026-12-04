// News page. The list is already in the HTML (written by scripts/add-news.mjs). This only redraws it when
// /data/news.json has changed since the HTML was written, so the page is never older than the data.
import { listHTML, signature } from './render.js';

const list = document.getElementById('news-list');
if (list) {
  fetch('/data/news.json', { credentials: 'omit' })
    .then((r) => (r.ok ? r.json() : Promise.reject(new Error(String(r.status)))))
    .then((data) => {
      const sig = signature(data.items);
      if (sig === list.dataset.sig) return;
      list.innerHTML = listHTML(data.items);
      list.dataset.sig = sig;
    })
    .catch(() => {});
}
