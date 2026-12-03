# localStorage and sessionStorage Limits

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/localstorage-and-sessionstorage-limits

Nearly every frontend developer writes `localStorage.setItem` in the first week of a first job. One line saves a value and it works on your laptop. Then it meets cheap phones and a year of releases. A date comes back as text. A big read delays the first paint. One morning a write throws and the app stays white. **localStorage and sessionStorage** are the two small key and value stores the browser gives every page. They are easy to start with and their walls show up later.

![Five walls of Web Storage with the symptom and the fix for each one](../images/localstorage-and-sessionstorage-limits/overview.png)

*Five walls and what to do about each one.*

This lesson shows where each wall stands and how scope differs between the two stores. Then it builds a small wrapper and names the signs that you have outgrown them. A cotton ginning company in Akola shows how a year of small habits filled a store and a Node demo replays that year.

---

## 1. Understanding Web Storage

These terms come up in every section below.

- **Quota:** The most one origin may keep in a store.
- **UTF-16:** How JavaScript holds strings. Most characters take one code unit of 2 bytes.
- **Synchronous call:** A call that stops the main thread until it returns.
- **TTL:** Time to live. How long a saved value counts as fresh.
- **LRU:** Least recently used. A rule that removes whatever nobody touched for the longest.

The lesson **Cookies vs localStorage vs IndexedDB vs Cache API** compared every store. This one stays with these two.

> 💡 **Think of It Like This**
> 
> Think about the glove box of a family car. Everyone who drives the car shares it. It is small and only paper fits.
> 
> Over a year it fills with old toll receipts and expired PUC certificates. One day the new insurance paper will not go in. A sensible owner throws out expired papers first and then the oldest receipts. The RC book always stays. To search the box you pull over and the whole car waits.
> 
> The route note on the dashboard belongs to one trip and goes in the bin at home. If a second car joins you hand over a copy and each note then changes alone.
> 
> **The glove box is localStorage and each paper is a string. Paper that will not fit is QuotaExceededError. Receipts are caches and the RC book is data you keep. A PUC date is a TTL you check yourself. Pulling over is a sync call. The route note is sessionStorage and the copy is a duplicated tab.**

---

## 2. Strings In and Strings Out

Every key and value in these stores is a string. Anything else gets converted on the way in.

```js
localStorage.setItem("count", 5);
localStorage.getItem("count") + 1;

localStorage.setItem("sound", false);
if (localStorage.getItem("sound")) playChime();

localStorage.setItem("user", { name: "Shubhangi" });
localStorage.getItem("user");
```

The first read gives `"51"`. The chime plays because `"false"` is a truthy string. Then the user reads back as `[object Object]`. So people reach for JSON and values change shape in quieter ways.

| Value Before | After the JSON Round Trip | What Breaks |
|---|---|---|
| Date | An ISO string | `getTime` throws and comparisons say false |
| Map or Set | An empty object | All the data is gone |
| undefined in an object | The key disappears | Checks for that key fail |
| NaN or Infinity | null | Maths goes wrong |
| BigInt or a circular object | JSON.stringify throws | The save fails |
| undefined passed to setItem | The text undefined | JSON.parse throws on the next read |

The Date row is the dangerous one. A check like `saved.pickup < new Date()` fails every time and throws nothing. A missing key gives `null` so reads need a fallback too.

---

## 3. Sync Calls and the First Paint

Both stores are synchronous. The main thread stops at each call and cannot paint or answer a tap until it returns.

A small read from a warm store costs almost nothing. The first touch is different because browsers usually pull everything for that origin into memory. So reading one tiny theme key can pay for every megabyte beside it. `JSON.parse` on a large value then blocks the thread again.

![A large store delays the first paint while a small store paints right after a few KB load](../images/localstorage-and-sessionstorage-limits/first-paint.png)

*One tiny read can pay for the whole store.*

Writes cost the same because each save builds the full string on the main thread. Read only what the first screen needs and load the rest later.

---

## 4. The Size Limit and UTF-16

The number everyone quotes is about 5 MB per origin. Each store gets its own allowance and keys count along with values.

The catch is the unit. JavaScript strings are UTF-16 so a code unit takes 2 bytes. No standard fixes the limit and browsers differ. Tests show Chrome and Firefox stopping near 5.2 million code units and Safari near half of that. So plan for 2.5 million characters.

| Text | Code Units | UTF-16 Bytes | UTF-8 Bytes |
|---|---|---|---|
| The word gin | 3 | 6 | 3 |
| The Marathi word for cotton | 5 | 10 | 15 |
| One emoji | 2 | 4 | 4 |

Marathi costs the same as English here and an emoji takes two units. A 3 MB JSON response in plain English is 3 million characters. It fits in Chrome and fails where the limit is half that. Measure instead of guessing.

```js
function storeChars(store) {
  let total = 0;
  for (let i = 0; i < store.length; i++) {
    const key = store.key(i);
    total += key.length + store.getItem(key).length;
  }
  return total;
}
```

---

## 5. When the Store Is Full

A write past the limit throws and the old value under that key stays. Older Firefox versions used a different error name so check both.

```js
const isQuotaError = (err) =>
  err?.name === "QuotaExceededError" || err?.name === "NS_ERROR_DOM_QUOTA_REACHED";

function trySave(key, text) {
  try {
    localStorage.setItem(key, text);
    return true;
  } catch (err) {
    if (!isQuotaError(err)) reportStorageError(err);
    return false;
  }
}
```

Catching the error is half the job. The plan starts with knowing which keys you can lose.

- **Cache Keys**: Copies you can fetch again such as translations and rates. They carry a TTL and may go at any time.
- **Keep Keys**: Data only this browser has such as an unsent draft. Never evict these silently.

![Remove expired keys and then the least recently used cache and try again. With no caches left hold the value in memory](../images/localstorage-and-sessionstorage-limits/full.png)

*Drop what you can fetch again. Never drop what you cannot.*

An **LRU index** makes this cheap. It is one small key that maps each name to its kind and expiry and last used time. Without it you parse every value at the worst moment. Update the time in memory on each read and save the index only on writes. Otherwise every read becomes a write.

**Storage Quotas and Eviction** later covers space across all browser storage.

---

## 6. When Access Itself Throws

Some failures come before any write. Just touching `window.localStorage` can raise an error.

| Situation | What Happens | Your Plan |
|---|---|---|
| User blocks site data or a sandboxed iframe | Reading the property throws SecurityError | Memory only for this visit |
| Private window | Starts empty and forgets on close | Never assume a returning user |
| Server rendering | There is no window object | Touch storage only in the browser |

So `if (window.localStorage)` is no protection. Open the store once inside a guard and keep the result. A full store is still readable so a quota error on the probe keeps it.

```js
function openStore() {
  let store = null;
  try {
    store = window.localStorage;
    store.setItem("__probe", "1");
    store.removeItem("__probe");
    return store;
  } catch (err) {
    return isQuotaError(err) ? store : null;
  }
}
```

---

## 7. Who Sees the Data

The two stores share one API and differ in who can see the data.

| Question | localStorage | sessionStorage |
|---|---|---|
| Shared between | Every tab and window of the origin | One tab and its same origin frames |
| Survives a reload | Yes | Yes |
| Survives closing the tab | Yes | No. Restored tabs may bring it back |
| New tab from a typed URL | Same data | Starts empty |
| `window.open` or Duplicate Tab | Same data | Gets a copy |
| Link with `target="_blank"` or noopener | Same data | Starts empty |

![window.open or Duplicate Tab starts a tab with a copy. A typed URL or noopener link starts with nothing](../images/localstorage-and-sessionstorage-limits/tabs.png)

*A copy is taken once. After that the tabs drift apart.*

The copy catches people out. A draft id in sessionStorage can land in two tabs that both think they own it. Two tabs can also overwrite one localStorage key and the storage event from **Cross Tab State Sync** is how they notice.

Scope starts from the origin. Unlike cookies these stores ignore paths and never reach across subdomains.

![Only a different path shares the store. A change of scheme or host or port gives a separate one](../images/localstorage-and-sessionstorage-limits/origins.png)

*Scheme and host and port decide. Path does not.*

So moving from `http` to `https` or from `www` to a bare domain leaves all saved data behind.

---

## 8. A Small Wrapper Around the Store

Every rule so far fits in one small module. **Persisting State Across Reloads** covered what to save and when to write. This is the layer underneath.

```typescript
type KeyDef<T> = {
  name: string;
  version: number;
  ttl: number | null;
  kind: "cache" | "keep";
  fallback: T;
  decode?: (raw: any) => T;
  migrate?: Record<number, (old: any) => unknown>;
};

const nextPickup: KeyDef<Date | null> = {
  name: "nextPickup",
  version: 2,
  ttl: null,
  kind: "keep",
  fallback: null,
  decode: (raw) => new Date(raw),
  migrate: { 1: (old) => old.date },
};

store.set(nextPickup, new Date("2026-11-20"));
const when = store.get(nextPickup);
```

- **Key prefix.** Every key starts with `ag:`. Other scripts share this store so logout removes only your prefix and never calls `localStorage.clear()`.
- **Typed keys.** A decode step means a Date comes back as a Date.
- **Schema version.** Raise it when the shape changes. On load the wrapper runs migrations and saves the result.
- **TTL beside the value.** Nothing expires by itself. Save an expiry time and check it on read. Sweep after paint because unread keys never leave.
- **Safe parsing.** One bad value should cost one key. On a parse failure remove it and return the fallback.
- **A size budget.** Refuse any value above a fixed size such as 100 KB.

Tokens and personal data never go here because any script on the page can read every key. **Storing Tokens on the Client** in the security module covers the options.

> **Golden Rule**
> 
> One module owns storage. It knows each key and shape and lifetime and failure plan. Feature code never touches the store.

---

## 9. When to Move Off These Stores

Good residents are short and flat such as a theme or a dismissed tip. Watch for these signs.

| Sign | Why It Hurts | Move To |
|---|---|---|
| Values above a few hundred KB | Blocks the thread and eats the quota | IndexedDB |
| You filter or sort saved records | Each query parses everything | IndexedDB with indexes |
| A worker needs the data | Neither store exists in workers or service workers | IndexedDB or the Cache API |
| Many writes each second | Every write blocks the thread | Memory with a save after a pause |
| Files and images | Base64 is a third bigger | IndexedDB blobs or the Cache API |

---

## 10. A Real Story: The Buyer App That Failed Its Oldest Users

Akola in Maharashtra is one of India's big cotton markets. A ginning company there has 30 field buyers who visit villages with cheap Android phones and a web app in Marathi and English.

Two habits were filling the store. Each weekly release saved a translation bundle of 65,000 characters under a new key and nothing removed the old ones. The full farmer list sat in one key of 2 million characters and every start parsed it before painting.

Founder Gajanan Ingle first heard from Prashant Bhuyar who had joined on day one. Eleven months in his app opened to a white screen. New hires were fine so the team blamed his phone. That same week someone noticed overdue pickup alerts had not fired for months. The saved date was a string.

Frontend developer Shubhangi Tayade ran the size check on Prashant's phone and saw 5.2 million characters. A save during start was throwing an error nobody caught. The longest serving buyers had reached the wall first.

> 💡 **Step by Step**
> 
> - One wrapper became the only file allowed to touch storage and a lint rule blocked direct calls.
> - Translations moved to one key for each language and old build keys were swept.
> - The farmer list moved to IndexedDB and the start read fell to a few KB.
> - Every key got a kind. Caches could be evicted and unsent lots could not.
> - A decode step rebuilt the pickup date and the alerts came back.
> - Failed saves stayed in memory and reached the error dashboard.

![Four problems and their fixes. Bundles and the farmer list and the uncaught error and the alerts](../images/localstorage-and-sessionstorage-limits/story.png)

*Same phones. A much smaller store and a plan for failure.*

The white screen never came back. The cheapest phones started about 600 ms sooner and Prashant's store fell below 20,000 characters.

---

## 11. Build a Safe Store in JavaScript

This demo builds a fake Storage with a quota in UTF-16 bytes and a fake clock. Then it replays the Akola year in a store 1,000 times smaller. You need Node.js 18 or newer and no packages.

```js
const START = Date.UTC(2026, 10, 6, 4, 30, 0);
const HOUR = 3600000;
const DAY = 24 * HOUR;

const utf16Bytes = (text) => text.length * 2;
const utf8Bytes = (text) => new TextEncoder().encode(text).length;
const isQuotaError = (err) => err?.name === "QuotaExceededError" || err?.name === "NS_ERROR_DOM_QUOTA_REACHED";

class FakeQuotaError extends Error {
  constructor(key, quota) {
    super(`${key} does not fit in ${quota} bytes`);
    this.name = "QuotaExceededError";
  }
}

class FakeStorage {
  #items = new Map();
  constructor(quota) {
    this.quota = quota;
  }
  get length() {
    return this.#items.size;
  }
  key(index) {
    return [...this.#items.keys()][index] ?? null;
  }
  getItem(key) {
    return this.#items.get(String(key)) ?? null;
  }
  setItem(key, value) {
    const name = String(key);
    const text = String(value);
    const current = this.#items.get(name);
    const freed = current === undefined ? 0 : utf16Bytes(name) + utf16Bytes(current);
    if (this.used() - freed + utf16Bytes(name) + utf16Bytes(text) > this.quota) throw new FakeQuotaError(name, this.quota);
    this.#items.set(name, text);
  }
  removeItem(key) {
    this.#items.delete(String(key));
  }
  used() {
    let total = 0;
    for (const [name, text] of this.#items) total += utf16Bytes(name) + utf16Bytes(text);
    return total;
  }
}

function createClock(start) {
  let now = start;
  return { now: () => now, tick: (ms) => (now += ms) };
}

function createSafeStore({ open, prefix, clock, maxValueBytes = Infinity, report = () => {} }) {
  const memory = new Map();
  const full = (name) => `${prefix}:${name}`;
  const indexKey = full("__index");
  let area = null;
  try {
    area = open();
  } catch (err) {
    report(`storage blocked by ${err.name}, using memory`);
  }

  let index = {};
  try {
    index = JSON.parse(area?.getItem(indexKey) ?? "{}") ?? {};
  } catch {
    report("index is corrupt, starting a new one");
  }
  const isExpired = (exp) => exp !== null && exp <= clock.now();

  const drop = (name) => {
    area?.removeItem(full(name));
    memory.delete(name);
    delete index[name];
  };

  const nextVictim = (keep) => {
    const names = Object.keys(index).filter((name) => name !== keep);
    const expired = names.find((name) => isExpired(index[name].exp));
    if (expired) return expired;
    const caches = names.filter((name) => index[name].kind === "cache");
    return caches.sort((a, b) => index[a].used - index[b].used)[0] ?? null;
  };

  const write = (key, text, keep) => {
    for (;;) {
      try {
        area.setItem(key, text);
        return true;
      } catch (err) {
        if (!isQuotaError(err)) return false;
        const victim = nextVictim(keep);
        if (victim === null) return false;
        report(`full, evicted ${victim}`);
        drop(victim);
      }
    }
  };

  const set = (def, value) => {
    const exp = def.ttl === null ? null : clock.now() + def.ttl;
    const text = JSON.stringify({ v: def.version, exp, data: value });
    if (utf16Bytes(text) > maxValueBytes) {
      memory.set(def.name, value);
      return "too big for storage, memory only";
    }
    if (area && write(full(def.name), text, def.name)) {
      memory.delete(def.name);
      index[def.name] = { kind: def.kind, exp, used: clock.now() };
      write(indexKey, JSON.stringify(index), def.name);
      return "saved";
    }
    memory.set(def.name, value);
    return "memory only";
  };

  const get = (def) => {
    if (memory.has(def.name)) return memory.get(def.name);
    const raw = area?.getItem(full(def.name)) ?? null;
    if (raw === null) return def.fallback;
    try {
      const entry = JSON.parse(raw);
      if (typeof entry?.v !== "number" || entry.v > def.version) throw new Error("unknown shape");
      if (isExpired(entry.exp)) {
        report(`${def.name} expired, removed`);
        drop(def.name);
        return def.fallback;
      }
      let data = entry.data;
      for (let v = entry.v; v < def.version; v++) data = def.migrate[v](data);
      if (entry.v < def.version) {
        report(`${def.name} migrated from v${entry.v} to v${def.version}`);
        set(def, data);
      }
      if (index[def.name]) index[def.name].used = clock.now();
      return def.decode ? def.decode(data) : data;
    } catch {
      report(`${def.name} is corrupt, removed`);
      drop(def.name);
      return def.fallback;
    }
  };

  const sweep = () => {
    const stale = Object.keys(index).filter((name) => isExpired(index[name].exp));
    stale.forEach(drop);
    if (stale.length && area) write(indexKey, JSON.stringify(index), null);
    return stale.length;
  };

  const clear = () => {
    const mine = [];
    for (let i = 0; i < (area?.length ?? 0); i++) {
      if (area.key(i).startsWith(`${prefix}:`)) mine.push(area.key(i));
    }
    mine.forEach((key) => area.removeItem(key));
    memory.clear();
    Object.keys(index).forEach((name) => delete index[name]);
  };

  return { set, get, sweep, clear };
}

const say = (text) => console.log(`  ${text}`);
const count = (n) => n.toLocaleString("en-US");
const cacheKey = (name, ttl) => ({ name, version: 1, ttl, kind: "cache", fallback: null });
const keepKey = (name) => ({ name, version: 1, ttl: null, kind: "keep", fallback: null });

function roundTrip() {
  console.log("Part 1: strings in and strings out");
  const lot = { pickup: new Date(START), bales: new Map([["grade A", 40]]), note: undefined, moisture: NaN, weights: [170, undefined] };
  const back = JSON.parse(JSON.stringify(lot));
  say(`Date comes back as a ${typeof back.pickup}: ${back.pickup}`);
  say(`Map comes back as ${JSON.stringify(back.bales)}`);
  say(`undefined field still there: ${"note" in back}`);
  say(`NaN comes back as ${back.moisture}`);
  say(`array comes back as ${JSON.stringify(back.weights)}`);

  const overdue = (when) => when < new Date(START + DAY);
  say(`overdue with a real Date: ${overdue(lot.pickup)}`);
  say(`overdue with the string:  ${overdue(back.pickup)}`);

  const area = new FakeStorage(1000);
  area.setItem("count", 5);
  area.setItem("sound", false);
  area.setItem("user", { name: "Shubhangi" });
  area.setItem("last", undefined);
  say(`count + 1 gives ${area.getItem("count") + 1}`);
  say(`sound saved as false is truthy: ${Boolean(area.getItem("sound"))}`);
  say(`user reads back as ${area.getItem("user")}`);
  try {
    JSON.parse(area.getItem("last"));
  } catch (err) {
    say(`parsing last throws ${err.name}`);
  }
}

function quota() {
  console.log("\nPart 2: the quota counts UTF-16 bytes");
  const samples = [["English word", "gin"], ["Marathi word", "कापूस"], ["one emoji", "\u{1F33E}"]];
  for (const [label, text] of samples) {
    say(`${label.padEnd(13)} ${text.length} code units  ${String(utf16Bytes(text)).padStart(2)} UTF-16 bytes  ${String(utf8Bytes(text)).padStart(2)} UTF-8 bytes`);
  }
  const list = "x".repeat(3000000);
  say(`3 MB of English JSON: ${count(utf8Bytes(list))} bytes as UTF-8 and ${count(utf16Bytes(list))} as UTF-16`);

  const area = new FakeStorage(200);
  area.setItem("a", "x".repeat(60));
  say(`one key of 60 characters uses ${area.used()} of ${area.quota} bytes`);
  try {
    area.setItem("a", "y".repeat(120));
  } catch (err) {
    say(`a bigger write throws ${err.name}`);
  }
  say(`old value still starts with ${area.getItem("a").slice(0, 3)}`);
}

function wrapper() {
  console.log("\nPart 3: prefix and TTL and version and corrupt values");
  const clock = createClock(START);
  const area = new FakeStorage(2000);
  const store = createSafeStore({ open: () => area, prefix: "ag", clock, report: say });
  area.setItem("chat_widget", "open");

  const theme = { ...keepKey("theme"), fallback: "light" };
  store.set(theme, "dark");
  say(`ag:theme holds ${area.getItem("ag:theme")}`);

  const rates = cacheKey("rates", 6 * HOUR);
  store.set(rates, { medium: 7450 });
  clock.tick(5 * HOUR);
  say(`rates after 5 hours: ${JSON.stringify(store.get(rates))}`);
  clock.tick(2 * HOUR);
  say(`rates after 7 hours: ${store.get(rates)}`);

  const nextPickup = { ...keepKey("nextPickup"), version: 2, decode: (raw) => new Date(raw), migrate: { 1: (old) => old.date } };
  area.setItem("ag:nextPickup", JSON.stringify({ v: 1, exp: null, data: { date: "2026-11-20T04:30:00.000Z" } }));
  say(`nextPickup is a real Date: ${store.get(nextPickup) instanceof Date}`);
  say(`ag:nextPickup holds ${area.getItem("ag:nextPickup")}`);

  area.setItem("ag:draft", '{"v":1,"exp":nu');
  say(`draft after a broken value: ${store.get(keepKey("draft"))}`);

  store.clear();
  say(`after clear only this key is left: ${area.key(0)}`);
}

function eviction() {
  console.log("\nPart 4: eviction makes room");
  const clock = createClock(START);
  const area = new FakeStorage(2000);
  const store = createSafeStore({ open: () => area, prefix: "ag", clock, maxValueBytes: 700, report: say });
  const english = cacheKey("tx:en", 30 * DAY);
  const marathi = cacheKey("tx:mr", 30 * DAY);
  const farmers = cacheKey("farmers", DAY);
  const draft = keepKey("draft");

  store.set(english, "e".repeat(120));
  clock.tick(HOUR);
  store.set(marathi, "m".repeat(120));
  clock.tick(HOUR);
  store.set(farmers, "f".repeat(120));
  clock.tick(HOUR);
  store.set(draft, "Lot 12 moisture looks high");
  say(`three caches and one draft use ${area.used()} of ${area.quota} bytes`);

  clock.tick(2 * DAY);
  store.get(english);
  say("two days later farmers has expired and tx:en was just read");

  const tryKeep = (name, size) => say(`save ${name} of ${size} characters: ${store.set(keepKey(name), name[0].repeat(size))}`);
  tryKeep("lot41", 250);
  tryKeep("lot42", 150);
  tryKeep("scan", 900);
  tryKeep("lot43", 300);
  say(`lot43 still readable this visit: ${store.get(keepKey("lot43")).length} characters`);
  say(`draft survived: ${store.get(draft)}`);
  say(`used ${area.used()} of ${area.quota} bytes`);
}

function blocked() {
  console.log("\nPart 5: blocked storage");
  const clock = createClock(START);
  const open = () => {
    throw Object.assign(new Error("access denied"), { name: "SecurityError" });
  };
  const store = createSafeStore({ open, prefix: "ag", clock, report: say });
  const theme = { ...keepKey("theme"), fallback: "light" };
  say(`save theme: ${store.set(theme, "dark")}`);
  say(`read theme this visit: ${store.get(theme)}`);
  const afterReload = createSafeStore({ open, prefix: "ag", clock });
  say(`read theme after a reload: ${afterReload.get(theme)}`);
}

function releases() {
  console.log("\nPart 6: 52 weekly releases in a store 1,000 times smaller");
  const farmerList = "f".repeat(2000);
  const bundle = "t".repeat(60);
  const quotaBytes = 5200 * 2;

  const naive = new FakeStorage(quotaBytes);
  naive.setItem("farmers", farmerList);
  let brokeAt = null;
  for (let week = 1; week <= 52 && brokeAt === null; week++) {
    try {
      naive.setItem(`tx_mr_${week}`, bundle);
    } catch {
      brokeAt = week;
    }
  }
  say(`naive app: uncaught error in week ${brokeAt} and a white screen`);

  const clock = createClock(START);
  const area = new FakeStorage(quotaBytes);
  const store = createSafeStore({ open: () => area, prefix: "ag", clock, maxValueBytes: 1000 });
  const draft = keepKey("draft");
  store.set(draft, "Lot 7 needs a second weighing");
  say(`farmer list: ${store.set(cacheKey("farmers", 7 * DAY), farmerList)}`);
  let saved = 0;
  let swept = 0;
  for (let week = 1; week <= 52; week++) {
    swept += store.sweep();
    if (store.set(cacheKey(`tx:mr:${week}`, 21 * DAY), bundle) === "saved") saved++;
    clock.tick(7 * DAY);
  }
  say(`wrapper: ${saved} of 52 bundles saved and ${swept} expired bundles swept`);
  say(`draft survived: ${store.get(draft)}`);
  say(`used ${count(area.used())} of ${count(area.quota)} bytes`);
}

roundTrip();
quota();
wrapper();
eviction();
blocked();
releases();
```

Save it as safe_store.mjs and run `node safe_store.mjs` in a terminal.

```plaintext
Part 1: strings in and strings out
  Date comes back as a string: 2026-11-06T04:30:00.000Z
  Map comes back as {}
  undefined field still there: false
  NaN comes back as null
  array comes back as [170,null]
  overdue with a real Date: true
  overdue with the string:  false
  count + 1 gives 51
  sound saved as false is truthy: true
  user reads back as [object Object]
  parsing last throws SyntaxError

Part 2: the quota counts UTF-16 bytes
  English word  3 code units   6 UTF-16 bytes   3 UTF-8 bytes
  Marathi word  5 code units  10 UTF-16 bytes  15 UTF-8 bytes
  one emoji     2 code units   4 UTF-16 bytes   4 UTF-8 bytes
  3 MB of English JSON: 3,000,000 bytes as UTF-8 and 6,000,000 as UTF-16
  one key of 60 characters uses 122 of 200 bytes
  a bigger write throws QuotaExceededError
  old value still starts with xxx

Part 3: prefix and TTL and version and corrupt values
  ag:theme holds {"v":1,"exp":null,"data":"dark"}
  rates after 5 hours: {"medium":7450}
  rates expired, removed
  rates after 7 hours: null
  nextPickup migrated from v1 to v2
  nextPickup is a real Date: true
  ag:nextPickup holds {"v":2,"exp":null,"data":"2026-11-20T04:30:00.000Z"}
  draft is corrupt, removed
  draft after a broken value: null
  after clear only this key is left: chat_widget

Part 4: eviction makes room
  three caches and one draft use 1652 of 2000 bytes
  two days later farmers has expired and tx:en was just read
  full, evicted farmers
  save lot41 of 250 characters: saved
  full, evicted tx:mr
  save lot42 of 150 characters: saved
  save scan of 900 characters: too big for storage, memory only
  full, evicted tx:en
  save lot43 of 300 characters: memory only
  lot43 still readable this visit: 300 characters
  draft survived: Lot 12 moisture looks high
  used 1558 of 2000 bytes

Part 5: blocked storage
  storage blocked by SecurityError, using memory
  save theme: memory only
  read theme this visit: dark
  read theme after a reload: light

Part 6: 52 weekly releases in a store 1,000 times smaller
  naive app: uncaught error in week 48 and a white screen
  farmer list: too big for storage, memory only
  wrapper: 52 of 52 bundles saved and 49 expired bundles swept
  draft survived: Lot 7 needs a second weighing
  used 1,326 of 10,400 bytes
```

Here is what each part of the code does.

1. **FakeStorage.** Counts keys and values at 2 bytes a code unit and throws past the quota.
2. **nextVictim and write.** Pick expired keys and then the oldest cache and retry.
3. **The set and get methods.** Refuse oversized values and parse inside a guard and run migrations.
4. **sweep and clear.** Remove expired keys and only the keys with this prefix.

In Part 3 `chat_widget` survives `clear` because it has no prefix. Part 4 evicts the expired farmer list and then `tx:mr` because `tx:en` was read more recently. In Part 6 the naive app dies in week 48 while the wrapper saves all 52 bundles and uses 1,326 of 10,400 bytes.

Try deleting the `store.get(english)` line in Part 4 and watch `tx:en` leave before `tx:mr`.

---

## 12. Common Mistakes

Each of these works fine on a developer laptop.

- Saving a Date or a Map and expecting it back unchanged.
- Calling `setItem` with no guard during app start.
- Parsing a huge value before the first paint.
- Adding a key for each release and never removing the old ones.
- Calling `localStorage.clear()` on an origin other scripts share.
- Assuming a value in sessionStorage exists in one tab only.

---

## 13. Interview Questions

These questions check whether you know where the walls are.

| Question | Short Answer |
|---|---|
| How much can localStorage hold? | About 5 MB per origin. Browsers differ so budget in characters. |
| What happens on a write past the limit? | setItem throws QuotaExceededError and the old value stays. |
| Why can a tiny read be slow at start? | The first touch can load everything on the main thread. |
| What do you drop when the store is full? | Expired keys and then the oldest caches. Never drafts. |
| Does a new tab see sessionStorage? | Only as a copy from window.open or Duplicate Tab. |
| Do http and https share a store? | No. Scheme and host and port all count. |
| Can a service worker read localStorage? | No. Use IndexedDB or the Cache API. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Keys and values are strings and JSON changes dates and maps and undefined.
- Every call blocks the main thread and the first touch can load the whole store.
- Plan for 2.5 million characters in each store. Keys count too.
- Catch the quota error and drop expired keys and then the oldest caches.
- Access can throw so open the store inside a guard.
- localStorage is shared per origin. sessionStorage stays in one tab unless copied.
- One wrapper owns the prefix and types and versions and TTLs.
- Tokens never go here and workers cannot reach these stores.

The next lesson **IndexedDB Design and Transactions** opens the store built for everything these two cannot hold.
