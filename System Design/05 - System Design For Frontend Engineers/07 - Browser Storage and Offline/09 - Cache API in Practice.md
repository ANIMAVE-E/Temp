# Cache API in Practice

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/cache-api-in-practice

Every offline feature ends up at the same small store. You put a response in and ask for it back later. That store is the **Cache API**. It looks like a plain map from URL to file and that picture causes most of its bugs. Matching uses more than the URL. A 500 is kept as gladly as a good page. Entries never expire by themselves.

![The caches object holds named caches and each cache stores request and response pairs](../images/cache-api-in-practice/overview.png)

*Every entry is a request paired with its response.*

This lesson covers the calls and how they differ from the HTTP cache. It shows how matching works and which responses are safe to store. Then you add expiry and trimming and a Save for offline button on the page. A birding tour company in Tezpur shows what each gap costs and a Node model replays the rules.

---

## 1. Understanding the Cache API

Five terms carry this lesson.

- **CacheStorage:** The global `caches` object. It holds every named cache for one origin.
- **HTTP cache:** The browser's automatic store. Response headers drive it and no script can read it.
- **Vary:** A response header naming the request headers that change the answer.
- **Partial response:** A 206 carrying only a byte range of a file.
- **Opaque response:** A `no-cors` reply from another origin with status 0 and nothing readable.

> 💡 **Think of It Like This**
> 
> Think about the cloakroom at a big railway station. You hand over a bag and the clerk writes a claim slip. Bags sit on labelled racks. To get a bag back the slip must match exactly. One extra mark and he says he has nothing.
> 
> He never opens a bag and never throws one out. A locked trunk could be empty and he would not know. Each bag leaves only once so two people who need its papers must copy them first. Next door the parcel office clears each parcel by the date on its label.
> 
> **The cloakroom is `caches` and each rack is a named cache. The slip is the Request and the bag is the Response. A locked trunk is an opaque response and the copy is `clone()`. The parcel office is the HTTP cache.**

---

## 2. The Calls You Will Use

The API works on pages and in service workers alike. It needs HTTPS or localhost. Every call returns a promise so nothing blocks the main thread.

| Call | What It Does |
|---|---|
| `caches.open(name)` | Opens a cache and creates it if missing |
| `cache.put(request, response)` | Stores a pair you already hold and replaces any match |
| `cache.add(url)` | Fetches one URL and stores the response |
| `cache.addAll(urls)` | Fetches a list and stores all or none |
| `cache.match(request, options)` | Resolves to the first match or undefined |
| `caches.match(request, options)` | Searches every cache in creation order |
| `cache.delete(request, options)` | Removes matches and resolves to true or false |
| `cache.keys()` | Lists stored requests in insertion order |
| `caches.keys()` | Lists cache names |
| `caches.delete(name)` | Removes a whole cache |

```js
const images = await caches.open("images-v2");
await images.add("/photos/hornbill.webp");

const api = await caches.open("api-v1");
const response = await fetch("/api/sightings");
await api.put("/api/sightings", response);

const photo = await images.match("/photos/hornbill.webp");
const sightings = await caches.match("/api/sightings");

const requests = await images.keys();
const names = await caches.keys();
await api.delete("/api/sightings");
```

`add` and `addAll` reject any status outside 200 to 299 while `put` stores whatever you hand it. `addAll` is also one batch so a single failure stores nothing.

![addAll fetches three URLs. If every status is in the 200 range all are stored. If not it rejects and stores nothing](../images/cache-api-in-practice/addall.png)

*One bad file drops the whole batch.*

That is deliberate because files that need each other are useless half stored. For a long list of independent items the same rule hurts. Loop over `add` there and count the failures.

---

## 3. The Cache API and the HTTP Cache

These two share a name and not much more.

| Question | Cache API | HTTP Cache |
|---|---|---|
| Who controls it | Your code decides every read and write | The browser follows response headers |
| When it is used | Only when your code calls `match` | On every normal request |
| Does it expire | No. Entries stay until deleted or evicted | Yes. `max-age` or `Expires` sets a lifetime |
| `Cache-Control` | Ignored. Even `no-store` can be saved | Decides what is kept and for how long |
| `ETag` | Ignored and kept as plain text | Lets the browser revalidate with the server |
| `Vary` | Changes matching | Changes matching too |
| Can scripts read it | Yes | No. `fetch` can only steer it with its `cache` option |

They meet in one place. A `fetch` after a miss can be answered by the HTTP cache so an old file can slip into your store. **Cookies vs localStorage vs IndexedDB vs Cache API** compared the stores by job.

---

## 4. How Matching Works

A lookup is more than a string compare. Each entry faces these tests and the first to pass them all is returned.

![Method and URL and Vary headers are tested in turn and an option relaxes each test](../images/cache-api-in-practice/match.png)

*Three tests and one option to relax each.*

The fragment after a hash sign never counts.

| Option | What It Changes | Safe When |
|---|---|---|
| `ignoreSearch` | Drops the query string from both sides | The query never changes the content |
| `ignoreMethod` | Lets a non GET request match a GET entry | Rarely. A HEAD check is one case |
| `ignoreVary` | Skips the Vary comparison | Any stored variant suits this user |

Vary is the quiet one. Suppose an image CDN sends `Vary: Accept` to pick a format. Your page saves a photo with `cache.add` and later an `img` tag asks with a different `Accept` value. The URL is identical and the lookup still misses. Pass `ignoreVary: true` on that route. A response with `Vary: *` cannot be stored at all.

The query string does the most damage because every different query is a different entry.

```js
await cache.put("/species/duck?utm_source=whatsapp", first);
await cache.put("/species/duck?utm_source=sms", second);
await cache.put("/species/duck?fbclid=a1", third);

const keys = await cache.keys();
const found = await cache.match("/species/duck");
console.log(keys.length, found);
```

That prints 3 and undefined. Three copies of one page sit on the phone and the clean URL still misses. `ignoreSearch` on the read hides the miss and leaves the copies behind. Clean the key on every write and every read.

```js
const NOISE = ["utm_source", "utm_medium", "fbclid", "gclid"];

function cacheKey(input) {
  const url = new URL(input, location.origin);
  NOISE.forEach((name) => url.searchParams.delete(name));
  url.hash = "";
  return url.href;
}

await cache.put(cacheKey(request.url), response);
const saved = await cache.match(cacheKey(request.url));
```

Keep parameters that change the content such as `?page=2`. For a version parameter such as `?v=2` the old file is dead weight. Call `cache.delete(url, { ignoreSearch: true })` before storing the new one.

---

## 5. Which Responses Are Safe to Store

A Response is a stream with rules and most bugs come from forgetting one.

Rule one is that a body can be read only once. `put` reads it to the end so this code breaks the page.

```js
const response = await fetch(request);
await cache.put(request, response);
return response;
```

![Without clone the page gets a TypeError. With clone each side reads its own body](../images/cache-api-in-practice/clone.png)

*Two readers need two bodies.*

Pass `response.clone()` to `put` and do it before anything reads the body because cloning a used response fails too.

Rule two is that `put` does not judge.

| Response | What You See | With put | With addAll |
|---|---|---|---|
| 200 | `ok` is true | Stored | Stored |
| 404 or 500 | `ok` is false | Stored and that is the trap | Rejected |
| Opaque | Status 0 and no headers or body | Stored with no way to check it | Rejected |
| 206 partial | A slice of the file | TypeError | Rejected |

**Service Worker Routing and Precaching** gave the guard and `response.ok` covers opaque replies too. An opaque reply could hide a 404 and **Storage Quotas and Eviction** showed what its padding costs. Prefer your own origin or a CORS fetch.

Rule three is for media. An `audio` or `video` tag sends a `Range` header and the server answers 206 so storing replies as they pass can never work. Download the whole file first with `cache.add`. Then build each 206 in the worker because Safari will not play media without one.

```js
async function serveMedia(request) {
  const saved = await caches.match(request.url);
  if (!saved) return fetch(request);
  const range = /bytes=(\d+)-(\d*)/.exec(request.headers.get("range") ?? "");
  if (!range) return saved;
  const blob = await saved.blob();
  const start = Number(range[1]);
  const end = range[2] ? Math.min(Number(range[2]), blob.size - 1) : blob.size - 1;
  return new Response(blob.slice(start, end + 1), {
    status: 206,
    headers: {
      "Content-Type": saved.headers.get("content-type"),
      "Content-Range": `bytes ${start}-${end}/${blob.size}`,
      "Content-Length": String(end - start + 1),
    },
  });
}
```

Workbox has a range requests plugin that covers more edge cases.

> **Golden Rule**
> 
> Never hand `put` a response you have not checked. It keeps your mistake for as long as you let it.

---

## 6. Managing What Is Stored

There is no expiry and no entry limit. An entry stays until your code deletes it or the browser evicts the whole site. So the policy is yours.

- **Name by purpose and version.** With `images-v2` and `api-v1` a format change bumps one cache and the rest stay warm.
- **Add an age limit.** Save a time with each entry and check it on every read.
- **Cap each cache.** Remove the oldest entries past a fixed count.

The server's `Date` header is hidden from scripts on most cross origin replies. So record the time yourself in one of two places.

- **A Header on the Entry**: Copy the response and add a header such as x-saved-at. One store and one write. It cannot work on opaque responses.
- **A Row in IndexedDB**: Keep the URL and time and size and last use. Trims need no body reads but the two stores can drift.

`cache.keys()` returns insertion order so the front of the list is the oldest and trimming deletes from the front.

![Five entries in keys() order and the first two are deleted](../images/cache-api-in-practice/trim.png)

*The front of the list goes first.*

That alone is oldest first. A `put` on an existing key removes the old entry and appends the new one. So writing an entry back after each read moves it to the end and the trim becomes true LRU.

```js
function makeStore(name, { maxEntries, maxAgeMs }) {
  const open = () => caches.open(name);
  return {
    async put(url, response) {
      if (!response.ok) return false;
      const headers = new Headers(response.headers);
      headers.set("x-saved-at", String(Date.now()));
      const cache = await open();
      await cache.put(url, new Response(await response.clone().blob(), { status: response.status, headers }));
      await this.trim();
      return true;
    },
    async get(url) {
      const cache = await open();
      const saved = await cache.match(url);
      if (!saved) return undefined;
      const age = Date.now() - Number(saved.headers.get("x-saved-at"));
      if (age > maxAgeMs) {
        await cache.delete(url);
        return undefined;
      }
      await cache.put(url, saved.clone());
      return saved;
    },
    async trim() {
      const cache = await open();
      const keys = await cache.keys();
      const extra = keys.slice(0, Math.max(0, keys.length - maxEntries));
      await Promise.all(extra.map((key) => cache.delete(key)));
      return extra.length;
    },
  };
}

const sightings = makeStore("api-v1", { maxEntries: 50, maxAgeMs: 86400000 });
```

Writing back costs a disk write on every read. For a busy cache keep the last use time in IndexedDB instead. Old names go during activate and the user's saved items must stay.

```js
const LIVE = new Set(["images-v2", "api-v1"]);

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    const old = names.filter((name) => /^(images|api)-v/.test(name) && !LIVE.has(name));
    await Promise.all(old.map((name) => caches.delete(name)));
  })());
});
```

---

## 7. Using It From the Page

`caches` works in a normal page so a Save for offline button needs no message to the worker. The worker finds those files if it calls `caches.match`. A worker that opens one named cache will miss them.

```js
const SAVED = "saved-v1";
const filesOf = (bird) => [`/species/${bird.slug}`, bird.photo, bird.call];

async function lookUp(bird) {
  const cache = await caches.open(SAVED);
  return Promise.all(filesOf(bird).map((url) => cache.match(url)));
}

async function saveBird(bird) {
  const cache = await caches.open(SAVED);
  await cache.addAll(filesOf(bird));
}

async function removeBird(bird) {
  const cache = await caches.open(SAVED);
  await Promise.all(filesOf(bird).map((url) => cache.delete(url)));
}

async function sizeOf(hits) {
  const sizes = await Promise.all(hits.map(async (hit) =>
    Number(hit.headers.get("content-length")) || (await hit.blob()).size));
  return sizes.reduce((total, size) => total + size, 0);
}

async function drawRow(bird, row) {
  const hits = await lookUp(bird);
  const saved = hits.every(Boolean);
  const kb = saved ? Math.ceil((await sizeOf(hits)) / 1024) : 0;
  row.status.textContent = saved ? `Saved about ${kb} KB` : "Not saved";
  row.button.textContent = saved ? "Remove" : "Save for offline";
  row.button.onclick = async () => {
    row.button.disabled = true;
    await (saved ? removeBird(bird) : saveBird(bird)).catch(() => showRetry(row));
    row.button.disabled = false;
    await drawRow(bird, row);
  };
}
```

- **Status means every file.** A bird counts as saved only when its page and photo and call are all there.
- **Size is an estimate.** `Content-Length` may be the compressed size and reading a blob loads the file into memory. Record sizes in your own index at save time.
- **Saved is not forever.** Eviction takes these files too so draw each row from the cache.

Pre warming uses the same access. When a user opens a park page you can fill a small cache with the birds they will likely open next. A failure here does not matter so each file goes alone.

```js
function prewarm(urls) {
  const { saveData, effectiveType } = navigator.connection ?? {};
  if (saveData || effectiveType === "2g") return;
  const idle = window.requestIdleCallback ?? ((run) => setTimeout(run, 2000));
  idle(async () => {
    const cache = await caches.open("warm-v1");
    for (const url of urls) {
      if (!(await cache.match(url))) await cache.add(url).catch(() => {});
    }
  });
}
```

Respect data saver and trim this cache hard because the user never asked for these files.

---

## 8. A Real Story: The Bird Calls That Stayed Silent

Tezpur sits on the north bank of the Brahmaputra in Assam. About 35 km north lies Nameri National Park where mobile signal fades at the forest edge.

A birding tour company in Tezpur takes small groups through Nameri each winter. Founder Mousumi Mahanta wanted guests to carry a field guide. Frontend developer Trishna Kalita built a web app with a page and a photo and a call clip for 300 species and a Save park pack button.

Head guide Bhaskar Deka tried it at the lodge and got Could not save. One `addAll` held all 900 URLs and one renamed photo returned 404. Trishna swapped it for a loop of `fetch` and `put` with no checks and the pack finished.

Guests who came through a WhatsApp link had pages stored under `?utm_source=whatsapp` so the list said Not saved. Partner photos fetched with `no-cors` included expired links that showed as blank boxes. Worst of all the calls stayed silent. Each `audio` tag got a 206 and `put` threw and an empty catch hid it. Bhaskar stood under a calling great hornbill while a guest pressed a dead play button. By March guide phones held 1.4 GB of old sighting photos.

> 💡 **Step by Step**
> 
> - Each species became its own `addAll` batch so one bad photo cost one bird and a Retry list named it.
> - Every read and write passed through `cacheKey`.
> - Photos moved to the company's own origin and `response.ok` guarded each write.
> - Call clips were saved whole and the worker cut each 206 from the file.
> - Sighting photos got a 7 day limit and a trim at 200 entries.

![Five problems and the fix for each](../images/cache-api-in-practice/story.png)

*Five gaps closed before the next season.*

The next winter a guest played the white winged wood duck's call on the Jia Bhoroli bank with no signal at all.

---

## 9. Model the Cache in JavaScript

Node 18 has Request and Response but no Cache API. So this demo writes a tiny in memory Cache class that follows the same matching rules on a fake clock. It models the rules and is not the real browser API. It needs Node.js 18 or newer and no packages.

```js
const ORIGIN = "https://birds.example";
const DAY = 24 * 60 * 60 * 1000;
const clock = { now: 0 };

const part = (title) => console.log(`\n${title}`);
const say = (text) => console.log(`  ${text}`);
const toRequest = (input) => (input instanceof Request ? input : new Request(new URL(input, ORIGIN).href));
const pathOf = (request) => request.url.replace(ORIGIN, "");

const FILES = new Map([
  ["/species/hornbill", "hornbill page"],
  ["/species/duck", "duck page"],
  ["/species/ibisbill", "ibisbill page"],
  ["/species/kingfisher", "kingfisher page"],
  ["/species/barbet", "barbet page"],
  ["/photos/hornbill.webp", "hornbill photo"],
  ["/calls/hornbill.mp3", "hornbill call"],
]);

async function network(input) {
  const { pathname } = new URL(toRequest(input).url);
  if (!FILES.has(pathname)) return new Response("not found", { status: 404 });
  const headers = pathname.startsWith("/photos/") ? { vary: "Accept" } : {};
  return new Response(FILES.get(pathname), { headers });
}

function opaqueResponse() {
  const response = new Response(null);
  Object.defineProperties(response, {
    status: { value: 0 },
    ok: { value: false },
    type: { value: "opaque" },
  });
  return response;
}

const varyOf = (headers) =>
  (headers.get("vary") ?? "").split(",").map((field) => field.trim()).filter(Boolean);

function urlKey(request, ignoreSearch) {
  const url = new URL(request.url);
  url.hash = "";
  if (ignoreSearch) url.search = "";
  return url.href;
}

function matches(query, entry, options = {}) {
  if (!options.ignoreMethod && query.method !== "GET") return false;
  if (urlKey(query, options.ignoreSearch) !== urlKey(entry.request, options.ignoreSearch)) return false;
  if (options.ignoreVary) return true;
  return varyOf(entry.headers).every((field) => query.headers.get(field) === entry.request.headers.get(field));
}

class Cache {
  entries = [];

  async put(input, response) {
    const request = toRequest(input);
    if (request.method !== "GET") throw new TypeError("only GET can be stored");
    if (response.status === 206) throw new TypeError("a partial response cannot be stored");
    if (varyOf(response.headers).includes("*")) throw new TypeError("Vary star cannot be stored");
    if (response.bodyUsed) throw new TypeError("this body was already read");
    const body = await response.arrayBuffer();
    const entry = { request, body, status: response.status, headers: response.headers, type: response.type };
    this.entries = this.entries.filter((old) => !matches(request, old));
    this.entries.push(entry);
  }

  async addAll(inputs) {
    const requests = inputs.map(toRequest);
    const responses = await Promise.all(requests.map(network));
    const bad = responses.findIndex((response) => !response.ok || response.status === 206);
    if (bad !== -1) throw new TypeError(`${pathOf(requests[bad])} returned ${responses[bad].status}`);
    for (const [i, response] of responses.entries()) await this.put(requests[i], response);
  }

  async add(input) {
    await this.addAll([input]);
  }

  async match(input, options) {
    const query = toRequest(input);
    const entry = this.entries.find((item) => matches(query, item, options));
    if (!entry) return undefined;
    if (entry.type === "opaque") return opaqueResponse();
    return new Response(entry.body, { status: entry.status, headers: entry.headers });
  }

  async delete(input, options) {
    const query = toRequest(input);
    const before = this.entries.length;
    this.entries = this.entries.filter((item) => !matches(query, item, options));
    return this.entries.length < before;
  }

  async keys() {
    return this.entries.map((entry) => entry.request);
  }
}

class CacheStorage {
  named = new Map();

  async open(name) {
    if (!this.named.has(name)) this.named.set(name, new Cache());
    return this.named.get(name);
  }

  async match(input, options) {
    for (const cache of this.named.values()) {
      const found = await cache.match(input, options);
      if (found) return found;
    }
    return undefined;
  }

  async keys() {
    return [...this.named.keys()];
  }

  async delete(name) {
    return this.named.delete(name);
  }
}

const caches = new CacheStorage();

function cacheKey(input) {
  const url = new URL(input, ORIGIN);
  ["utm_source", "utm_medium", "fbclid", "gclid"].forEach((name) => url.searchParams.delete(name));
  url.hash = "";
  return url.href;
}

async function safePut(cache, url, response) {
  if (!response.ok) return `refused (status ${response.status})`;
  await cache.put(url, response);
  return "stored";
}

function makeStore(name, { maxEntries, maxAgeMs }) {
  const open = () => caches.open(name);
  return {
    async put(url, response) {
      if (!response.ok) return false;
      const headers = new Headers(response.headers);
      headers.set("x-saved-at", String(clock.now));
      const cache = await open();
      await cache.put(url, new Response(await response.clone().blob(), { status: response.status, headers }));
      await this.trim();
      return true;
    },
    async get(url) {
      const cache = await open();
      const saved = await cache.match(url);
      if (!saved) return undefined;
      const age = clock.now - Number(saved.headers.get("x-saved-at"));
      if (age > maxAgeMs) {
        await cache.delete(url);
        return undefined;
      }
      await cache.put(url, saved.clone());
      return saved;
    },
    async trim() {
      const cache = await open();
      const keys = await cache.keys();
      const extra = keys.slice(0, Math.max(0, keys.length - maxEntries));
      await Promise.all(extra.map((key) => cache.delete(key)));
      return extra.length;
    },
  };
}

const listKeys = async (cache) => (await cache.keys()).map(pathOf).join("  ");
const hitOrMiss = (found) => (found ? "hit" : "miss");

part("Part 1: A body can be read once");
{
  const cache = await caches.open("part-1");
  const first = await network("/species/hornbill");
  await cache.put("/species/hornbill", first);
  try {
    await first.text();
  } catch (err) {
    say(`put and then read the same response: ${err.name}`);
  }
  const second = await network("/species/hornbill");
  await cache.put("/species/hornbill", second.clone());
  say(`with clone the page reads: ${await second.text()}`);
  const saved = await cache.match("/species/hornbill");
  say(`with clone the cache reads: ${await saved.text()}`);
}

part("Part 2: Matching looks at URL and method and Vary");
{
  const cache = await caches.open("part-2");
  const page = "/species/hornbill";
  const photo = `${ORIGIN}/photos/hornbill.webp`;
  await cache.add(page);
  await cache.put(new Request(photo, { headers: { accept: "*/*" } }), await network(photo));
  const post = new Request(`${ORIGIN}${page}`, { method: "POST" });
  const asImage = new Request(photo, { headers: { accept: "image/avif,image/webp" } });
  const rows = [
    ["same URL", page],
    ["same URL with a fragment", `${page}#calls`],
    ["tracking parameter", `${page}?utm_source=whatsapp`],
    ["tracking parameter and ignoreSearch", `${page}?utm_source=whatsapp`, { ignoreSearch: true }],
    ["POST", post],
    ["POST and ignoreMethod", post, { ignoreMethod: true }],
    ["photo as an image tag asks for it", asImage],
    ["photo and ignoreVary", asImage, { ignoreVary: true }],
  ];
  for (const [label, input, options] of rows) {
    say(`${label.padEnd(38)} ${hitOrMiss(await cache.match(input, options))}`);
  }
}

part("Part 3: A query string makes a new entry");
{
  const links = ["/species/duck?utm_source=whatsapp", "/species/duck?utm_source=sms", "/species/duck?fbclid=a1"];
  const raw = await caches.open("part-3-raw");
  for (const link of links) await raw.put(link, await network(link));
  say(`raw URLs: ${(await raw.keys()).length} entries`);
  say(`lookup of /species/duck: ${hitOrMiss(await raw.match("/species/duck"))}`);
  const clean = await caches.open("part-3-clean");
  for (const link of links) await clean.put(cacheKey(link), await network(link));
  say(`clean keys: ${(await clean.keys()).length} entry`);
  say(`lookup of /species/duck: ${hitOrMiss(await clean.match("/species/duck"))}`);
  const files = await caches.open("part-3-files");
  const photo = "/photos/hornbill.webp";
  await files.put(`${photo}?v=1`, await network(photo));
  await files.put(`${photo}?v=2`, await network(photo));
  say(`two versions of one photo: ${(await files.keys()).length} entries`);
  await files.delete(photo, { ignoreSearch: true });
  await files.put(`${photo}?v=3`, await network(photo));
  say(`delete with ignoreSearch and then put: ${await listKeys(files)}`);
}

part("Part 4: addAll stores all or nothing");
{
  const cache = await caches.open("part-4");
  const broken = ["/species/hornbill", "/photos/renamed.webp", "/calls/hornbill.mp3"];
  await cache.addAll(broken).catch((err) => say(`rejected: ${err.message}`));
  say(`entries after the failure: ${(await cache.keys()).length}`);
  await cache.addAll(["/species/hornbill", "/photos/hornbill.webp", "/calls/hornbill.mp3"]);
  say(`entries after a good list: ${(await cache.keys()).length}`);
}

part("Part 5: put stores almost anything so guard it");
{
  const cache = await caches.open("part-5");
  await cache.put("/api/plain", new Response("server error", { status: 500 }));
  say(`plain put of a 500: stored with status ${(await cache.match("/api/plain")).status}`);
  await cache.put("/photos/partner.webp", opaqueResponse());
  say(`plain put of an opaque response: stored with status ${(await cache.match("/photos/partner.webp")).status}`);
  say(`guard on a 200: ${await safePut(cache, "/species/duck", await network("/species/duck"))}`);
  say(`guard on a 500: ${await safePut(cache, "/api/x", new Response("server error", { status: 500 }))}`);
  say(`guard on an opaque response: ${await safePut(cache, "/photos/y.webp", opaqueResponse())}`);
  const partial = new Response("first bytes", { status: 206 });
  await cache.put("/calls/hornbill.mp3", partial).catch((err) => say(`put of a 206: ${err.name}`));
}

part("Part 6: Trim keeps the newest entries");
{
  const store = makeStore("part-6", { maxEntries: 3, maxAgeMs: 7 * DAY });
  const cache = await caches.open("part-6");
  const birds = ["hornbill", "duck", "ibisbill"];
  for (const bird of birds) await store.put(`/species/${bird}`, await network(`/species/${bird}`));
  say(`saved three: ${await listKeys(cache)}`);
  await store.get("/species/hornbill");
  say(`read hornbill: ${await listKeys(cache)}`);
  for (const bird of ["kingfisher", "barbet"]) await store.put(`/species/${bird}`, await network(`/species/${bird}`));
  say(`saved two more: ${await listKeys(cache)}`);
}

part("Part 7: Expiry is your own code");
{
  const store = makeStore("part-7", { maxEntries: 3, maxAgeMs: 7 * DAY });
  const cache = await caches.open("part-7");
  await store.put("/species/barbet", await network("/species/barbet"));
  clock.now += 6 * DAY;
  say(`day 6: ${hitOrMiss(await store.get("/species/barbet"))}`);
  clock.now += 2 * DAY;
  say(`day 8: ${hitOrMiss(await store.get("/species/barbet"))} and ${(await cache.keys()).length} entries left`);
}

part("Part 8: caches.match searches every cache");
{
  const names = await caches.keys();
  say(`${names.length} caches open`);
  const found = await caches.match("/photos/partner.webp");
  say(`found in part-5 with status ${found.status} and type ${found.type}`);
  const old = names.filter((name) => name.startsWith("part-") && name !== "part-7");
  await Promise.all(old.map((name) => caches.delete(name)));
  say(`after cleanup: ${(await caches.keys()).join(" ")}`);
}
```

Save it as cache_model.mjs and run `node cache_model.mjs` in a terminal.

```plaintext

Part 1: A body can be read once
  put and then read the same response: TypeError
  with clone the page reads: hornbill page
  with clone the cache reads: hornbill page

Part 2: Matching looks at URL and method and Vary
  same URL                               hit
  same URL with a fragment               hit
  tracking parameter                     miss
  tracking parameter and ignoreSearch    hit
  POST                                   miss
  POST and ignoreMethod                  hit
  photo as an image tag asks for it      miss
  photo and ignoreVary                   hit

Part 3: A query string makes a new entry
  raw URLs: 3 entries
  lookup of /species/duck: miss
  clean keys: 1 entry
  lookup of /species/duck: hit
  two versions of one photo: 2 entries
  delete with ignoreSearch and then put: /photos/hornbill.webp?v=3

Part 4: addAll stores all or nothing
  rejected: /photos/renamed.webp returned 404
  entries after the failure: 0
  entries after a good list: 3

Part 5: put stores almost anything so guard it
  plain put of a 500: stored with status 500
  plain put of an opaque response: stored with status 0
  guard on a 200: stored
  guard on a 500: refused (status 500)
  guard on an opaque response: refused (status 0)
  put of a 206: TypeError

Part 6: Trim keeps the newest entries
  saved three: /species/hornbill  /species/duck  /species/ibisbill
  read hornbill: /species/duck  /species/ibisbill  /species/hornbill
  saved two more: /species/hornbill  /species/kingfisher  /species/barbet

Part 7: Expiry is your own code
  day 6: hit
  day 8: miss and 0 entries left

Part 8: caches.match searches every cache
  9 caches open
  found in part-5 with status 0 and type opaque
  after cleanup: part-7
```

Here is what each part does.

1. **matches.** The three tests from section 4.
2. **Cache.** `put` refuses a 206 and a used body and appends after removing any match.
3. **opaqueResponse.** Fakes status 0 because Node cannot build a real one.
4. **makeStore.** The helper from section 6 on the fake clock.

In Part 4 the failed list leaves zero entries. Part 5 shows plain `put` keeping a 500 and a status 0 entry while the guard refuses both. Hornbill survives Part 6 because the read moved it to the end.

Try deleting the `cache.put` line inside `get`. Hornbill then goes first.

---

## 10. Common Mistakes

Each of these passes a quick test on a developer laptop.

- Expecting `Cache-Control` to limit how long an entry lives.
- Using `location.href` as the key.
- Setting `ignoreSearch` on a route where `?page=2` changes the content.
- Hiding `put` failures behind an empty catch block.
- Bumping a cache name and never deleting the old one.
- Deleting the user's saved items during a deploy.

> **Golden Rule**
> 
> Treat every cache like a table you designed. Give it a name and an owner and a size limit and an age limit.

---

## 11. Interview Questions

These check whether you can reason about the store.

| Question | Short Answer |
|---|---|
| How does the Cache API differ from the HTTP cache? | Your code controls it and it ignores expiry headers. |
| Why does addAll fail as a whole? | Files that need each other are useless half stored. |
| What is the difference between add and put? | `add` fetches and rejects bad statuses. `put` stores whatever it receives. |
| Why clone before put? | A body can be read once and both the cache and the page need it. |
| Why can the same page miss? | A query string differs or a header named by Vary differs. |
| How do you store audio for offline use? | Save the whole file and answer range requests with a sliced 206. |
| How do you expire entries? | Save a time in a header or IndexedDB and check it on each read. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- The Cache API stores Request and Response pairs on pages and in workers.
- It is separate from the HTTP cache and ignores expiry headers.
- `addAll` stores all or nothing while `put` stores anything.
- Matching uses URL and method and Vary and the query string counts.
- Clone before `put` and store only `ok` responses.
- A 206 cannot be stored so save whole media files and slice them.
- Expiry and trimming are your code and `keys()` gives oldest first.

The next lesson **Caching Strategies** decides when to answer from this store with cache first and network first and stale while revalidate.
