import { addSnapshot, chartSeries, handle, lists, parseExport, relationships } from './model.js';

const $ = id => document.getElementById(id);
const storageKey = 'followlog-v1';
const labels = { followers: 'Followers', following: 'Following' };
const date = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' });
const shortDate = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' });
const number = new Intl.NumberFormat();
let accounts = Object.create(null);

function readBackup(value) {
  if (value?.version !== 1 || !value.accounts || Array.isArray(value.accounts) || typeof value.accounts !== 'object') {
    throw new Error('Choose a Followlog backup file.');
  }
  const result = Object.create(null);
  for (const [name, history] of Object.entries(value.accounts)) {
    if (handle(name) !== name || !Array.isArray(history) || !history.length) throw new Error('Invalid backup account.');
    result[name] = history.reduce((records, snapshot) => {
      const input = { ...snapshot };
      for (const type of lists) {
        if (snapshot[type] != null) input[type] = Object.entries(snapshot[type]).map(([name, since]) => ({ name, since }));
      }
      return addSnapshot(records, input);
    }, []);
  }
  return result;
}

function load() {
  const saved = localStorage.getItem(storageKey);
  return saved ? readBackup(JSON.parse(saved)) : Object.create(null);
}

function save(updated) {
  localStorage.setItem(storageKey, JSON.stringify({ version: 1, accounts: updated }));
  accounts = updated;
}

function element(tag, content, className) {
  const node = document.createElement(tag);
  if (content != null) node.textContent = content;
  if (className) node.className = className;
  return node;
}

function table(container, titles, rows, emptyText) {
  container.replaceChildren();
  if (!rows.length) {
    container.append(element('p', emptyText, 'muted'));
    return;
  }
  const wrapper = element('div', null, 'table-scroll');
  const grid = element('table');
  const header = grid.createTHead().insertRow();
  for (const title of titles) {
    const cell = element('th', title);
    cell.scope = 'col';
    header.append(cell);
  }
  const body = grid.createTBody();
  for (const row of rows) {
    const line = body.insertRow();
    for (const value of row) {
      const cell = line.insertCell();
      if (value instanceof Node) cell.append(value);
      else cell.textContent = value;
    }
  }
  wrapper.append(grid);
  container.append(wrapper);
}

function chart(points, label) {
  const ns = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('viewBox', '0 0 300 86');
  svg.setAttribute('preserveAspectRatio', 'none');
  svg.setAttribute('class', 'chart');
  svg.setAttribute('role', 'img');
  svg.setAttribute('aria-label', label + ' count history');
  const counts = points.map(point => point.count);
  const low = counts.reduce((bound, count) => Math.min(bound, count), Infinity);
  const high = counts.reduce((bound, count) => Math.max(bound, count), -Infinity);
  const timeSpan = points.at(-1).at - points[0].at;
  const coords = points.map(point => [
    timeSpan ? 6 + 288 * (point.at - points[0].at) / timeSpan : 150,
    low === high ? 42 : 76 - 66 * (point.count - low) / (high - low)
  ]);
  for (const y of [10, 43, 76]) {
    const line = document.createElementNS(ns, 'line');
    for (const [key, value] of Object.entries({ x1: 6, x2: 294, y1: y, y2: y })) line.setAttribute(key, value);
    svg.append(line);
  }
  const path = document.createElementNS(ns, 'polyline');
  path.setAttribute('points', coords.map(point => point.join(',')).join(' '));
  svg.append(path);
  if (coords.length <= 70) {
    for (const [index, [x, y]] of coords.entries()) {
      const dot = document.createElementNS(ns, 'circle');
      dot.setAttribute('cx', x);
      dot.setAttribute('cy', y);
      dot.setAttribute('r', 2.7);
      const title = document.createElementNS(ns, 'title');
      title.textContent = date.format(points[index].at) + ' · ' + number.format(points[index].count);
      dot.append(title);
      svg.append(dot);
    }
  }
  const legend = element('div', null, 'chart-dates');
  legend.append(element('span', shortDate.format(points[0].at)));
  if (timeSpan) legend.append(element('span', shortDate.format(points.at(-1).at)));
  return [svg, legend];
}

function renderDetail() {
  const history = accounts[$('accounts').value] || [];
  const type = $('direction').value;
  const { events, current, lastListAt } = relationships(history, type);
  const query = $('search').value.trim().toLowerCase().replace(/^@/, '');
  $('coverage').textContent = lastListAt
    ? 'Last complete list: ' + date.format(lastListAt) + '. Changes are detected between complete snapshots.'
    : 'Add a complete list to track individual usernames.';
  table($('events'), ['Username', 'Change', 'Observed between'], events.slice().reverse().map(event => [
    '@' + event.name,
    element('span', event.action === 'added' ? 'Appeared' : 'Disappeared', event.action),
    date.format(event.from) + ' to ' + date.format(event.to)
  ]), 'No changes recorded between complete snapshots.');
  table($('members'), ['Username', 'Since', 'First seen in Followlog'], current.filter(person => person.name.includes(query)).map(person => [
    '@' + person.name,
    person.since ? shortDate.format(person.since) : 'At least since ' + shortDate.format(person.firstSeen),
    date.format(person.firstSeen)
  ]), query ? 'No usernames match your search.' : 'No usernames in the latest complete list.');
}

function render(selected) {
  const names = Object.keys(accounts).sort();
  $('accounts').replaceChildren(...(names.length ? names : ['']).map(name => new Option(name ? '@' + name : 'No accounts yet', name)));
  if (names.includes(selected)) $('accounts').value = selected;
  $('accounts').disabled = !names.length;
  $('backup').disabled = !names.length;
  $('empty').hidden = !!names.length;
  $('dashboard').hidden = !names.length;
  if (!names.length) return;
  const history = accounts[$('accounts').value];
  $('totals').replaceChildren(...lists.map(type => {
    const metric = element('div', null, 'metric');
    const points = chartSeries(history, type);
    const latest = points.at(-1);
    const prior = points.at(-2);
    metric.append(element('span', labels[type]), element('strong', latest ? number.format(latest.count) : 'Unavailable'));
    if (prior) {
      const delta = latest.count - prior.count;
      const formatted = new Intl.NumberFormat(undefined, { signDisplay: 'exceptZero' }).format(delta);
      metric.append(element('div', formatted + ' since previous count', 'muted'));
    }
    if (latest) metric.append(...chart(points, labels[type]));
    return metric;
  }));
  renderDetail();
}

const formResetCounters = [];
for (const type of lists) {
  const field = element('fieldset');
  const label = labels[type];
  field.innerHTML = '<legend>' + label + '</legend>'
    + '<label>Total <input name="' + type + 'Count" type="number" min="0" step="1" placeholder="Optional"></label>'
    + '<label>Paste usernames <textarea name="' + type + 'Text" rows="2" placeholder="One per line or comma separated"></textarea></label>'
    + '<label>Instagram JSON files <input name="' + type + 'Files" type="file" accept=".json,application/json" multiple></label>'
    + '<label><input name="' + type + 'Complete" type="checkbox"> I included the full list, even if it is empty</label>';
  const textarea = field.querySelector('textarea');
  const count = element('output', '0 unique usernames pasted', 'muted');
  textarea.after(count);
  textarea.addEventListener('input', () => {
    const usernames = textarea.value.trim().split(/[\s,]+/).filter(Boolean);
    try {
      const total = new Set(usernames.map(handle)).size;
      count.textContent = number.format(total) + (total === 1 ? ' unique username pasted' : ' unique usernames pasted');
    } catch {
      count.textContent = 'Paste usernames only, separated by a new line or comma.';
    }
  });
  formResetCounters.push(() => { count.textContent = '0 unique usernames pasted'; });
  $('inputs').append(field);
}
const form = $('snapshot');
const editor = $('editor');
const profile = $('ig-profile');
const accountField = form.elements.account;
function updateProfileLink() {
  if (!profile) return;
  try {
    profile.href = 'https://www.instagram.com/' + handle(accountField.value) + '/';
    profile.hidden = false;
  } catch {
    profile.removeAttribute('href');
    profile.hidden = true;
  }
}
accountField.addEventListener('input', updateProfileLink);
$('open').onclick = () => {
  form.reset();
  for (const reset of formResetCounters) reset();
  form.elements.account.value = $('accounts').value;
  const now = new Date();
  form.elements.at.value = new Date(now.getTime() - now.getTimezoneOffset() * 60000).toISOString().slice(0, 16);
  $('form-error').textContent = '';
  updateProfileLink();
  editor.showModal();
};
$('close').onclick = () => editor.close();
form.onsubmit = async event => {
  event.preventDefault();
  const submit = form.querySelector('[type=submit]');
  submit.disabled = true;
  $('form-error').textContent = '';
  try {
    const name = handle(form.elements.account.value);
    const snapshot = { at: new Date(form.elements.at.value).getTime() };
    for (const type of lists) {
      const count = form.elements[type + 'Count'].value;
      const pasted = form.elements[type + 'Text'].value.trim();
      const files = [...form.elements[type + 'Files'].files];
      const complete = form.elements[type + 'Complete'].checked;
      if ((pasted || files.length) && !complete) throw new Error('Confirm that the ' + type + ' list is complete.');
      if (pasted && files.length) throw new Error('Use pasted usernames or JSON files for each list.');
      if (count !== '') snapshot[type + 'Count'] = Number(count);
      if (complete) {
        const contents = await Promise.all(files.map(async file => parseExport(await file.text(), type)));
        snapshot[type] = files.length ? contents.flat() : pasted.split(/[\s,]+/).filter(Boolean);
      }
    }
    const current = load();
    const history = addSnapshot(current[name] || [], snapshot);
    save({ ...current, [name]: history });
    editor.close();
    $('notice').textContent = 'Saved snapshot for @' + name + '.';
    render(name);
  } catch (error) {
    $('form-error').textContent = error.message;
  } finally {
    submit.disabled = false;
  }
};
$('accounts').onchange = () => render($('accounts').value);
$('direction').onchange = renderDetail;
$('search').oninput = renderDetail;
$('backup').onclick = () => {
  const url = URL.createObjectURL(new Blob([JSON.stringify({ version: 1, accounts })], { type: 'application/json' }));
  const link = element('a');
  link.href = url;
  link.download = 'followlog-backup.json';
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
};
$('restore').onchange = async event => {
  const file = event.target.files[0];
  if (!file) return;
  try {
    const imported = readBackup(JSON.parse(await file.text()));
    const combined = load();
    let added = 0;
    for (const [name, snapshots] of Object.entries(imported)) {
      const history = combined[name] || [];
      const existing = new Map(history.map(snapshot => [snapshot.at, snapshot]));
      for (const snapshot of snapshots) {
        const match = existing.get(snapshot.at);
        if (!match) {
          existing.set(snapshot.at, snapshot);
          added++;
        } else if (JSON.stringify(match) !== JSON.stringify(snapshot)) {
          throw new Error('Backup conflicts with a saved snapshot for @' + name + '. No snapshots were changed.');
        }
      }
      combined[name] = [...existing.values()].sort((a, b) => a.at - b.at);
    }
    save(combined);
    render($('accounts').value);
    $('notice').textContent = added ? 'Restored ' + added + ' snapshot(s).' : 'All snapshots from this backup are already saved.';
  } catch (error) {
    $('notice').textContent = error.message;
  } finally {
    event.target.value = '';
  }
};
window.addEventListener('storage', event => {
  if (event.key !== storageKey) return;
  accounts = load();
  render($('accounts').value);
});
try {
  accounts = load();
} catch {
  $('notice').textContent = 'Followlog could not read your browser storage.';
}
render();

if (new URLSearchParams(location.search).get('capture') === '1') $('open').click();
