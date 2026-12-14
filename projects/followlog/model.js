export const lists = ['followers', 'following'];
export const handle = value => {
  const name = String(value ?? '').trim().replace(/^@/, '').toLowerCase();
  if (!/^[a-z0-9._]{1,30}$/.test(name)) throw new Error('Enter a valid Instagram username.');
  return name;
};

function normalize(entries, at) {
  if (!Array.isArray(entries)) throw new Error('Expected a complete list of usernames.');
  try {
    return Object.fromEntries(entries.map(entry => {
      const name = handle(typeof entry === 'string' ? entry : entry.name);
      const since = typeof entry === 'object' ? entry.since ?? null : null;
      if (since !== null && (!Number.isFinite(since) || since <= 0 || since > at)) throw new Error();
      return [name, since];
    }));
  } catch {
    throw new Error('A list contains an invalid username or relationship timestamp.');
  }
}

export function addSnapshot(history, input) {
  const { at } = input;
  if (!Number.isFinite(at) || at <= 0 || at > Date.now()) throw new Error('Choose a valid observation date in the past.');
  if (history.some(s => s.at === at)) throw new Error('A snapshot already exists at that time.');
  const snapshot = { at };
  for (const type of lists) {
    const names = input[type];
    const total = input[type + 'Count'];
    if (names != null) snapshot[type] = normalize(names, at);
    if (total != null) {
      if (!Number.isSafeInteger(total) || total < 0) throw new Error('Enter a whole count of zero or more.');
      if (names != null && Object.keys(snapshot[type]).length !== total) {
        throw new Error('The count and complete list size must match. For partial lists, save only the count.');
      }
      snapshot[type + 'Count'] = total;
    } else if (names != null) {
      snapshot[type + 'Count'] = Object.keys(snapshot[type]).length;
    }
  }
  if (Object.keys(snapshot).length === 1) throw new Error('Add a count or a complete list.');
  return [...history, snapshot].sort((a, b) => a.at - b.at);
}

export function relationships(history, type) {
  const events = [];
  const current = new Map();
  let previous;
  for (const snapshot of history) {
    const names = snapshot[type];
    if (!names) continue;
    for (const [name, since] of Object.entries(names)) {
      if (current.has(name)) {
        if (since != null) current.get(name).since = since;
        continue;
      }
      current.set(name, { name, since, firstSeen: snapshot.at });
      if (previous) events.push({ name, action: 'added', from: previous.at, to: snapshot.at, since });
    }
    for (const name of current.keys()) {
      if (Object.hasOwn(names, name)) continue;
      events.push({ name, action: 'removed', from: previous.at, to: snapshot.at });
      current.delete(name);
    }
    previous = snapshot;
  }
  return { current: [...current.values()].sort((a, b) => a.name.localeCompare(b.name)), events, lastListAt: previous?.at };
}

export function parseExport(text, type) {
  const document = JSON.parse(text);
  const rows = Array.isArray(document) ? document : document[type === 'following' ? 'relationships_following' : 'relationships_followers'];
  if (!Array.isArray(rows)) throw new Error('Choose an Instagram ' + type + ' JSON export.');
  return rows.map(row => {
    const data = row.string_list_data?.[0];
    if (!data) throw new Error('An export entry is missing relationship data.');
    const fromUrl = data.href?.match(/^https?:\/\/(?:www\.)?instagram\.com\/(?:_u\/)?([a-z0-9._]+)\/?(?:[?#].*)?$/i)?.[1];
    return { name: handle(data.value || row.title || fromUrl), since: data.timestamp ? Number(data.timestamp) * 1000 : null };
  });
}

export function chartSeries(history, type) {
  return history.flatMap(snapshot => snapshot[type + 'Count'] == null ? [] : [{ at: snapshot.at, count: snapshot[type + 'Count'] }]);
}
