# Caching Strategies

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/caching-strategies

A service worker can answer any request from its cache or from the network. The hard part is deciding which one. A hashed script never changes so the network adds nothing. A wallet balance changes while you read it so an old copy is a lie. One rule for both gives you an app that opens at once with wrong numbers or one that hangs for a minute on a weak signal. A **caching strategy** fixes the order of cache and network for one kind of request.

![Six request types each matched to one strategy](../images/caching-strategies/overview.png)

*No favourite strategy. Every request type gets its own rule.*

This lesson covers six strategies with a handler for each and one table of what users see. It maps real resources to strategies and shows how to keep old data honest. A cement distributor in Satna shows what a single rule costs and a Node model runs every strategy on three networks.

---

## 1. Understanding Caching Strategies

Three terms carry this lesson.

- **Stale copy:** A stored reply that the server may have replaced.
- **Revalidate:** Fetch again in the background and replace the stored copy.
- **Hashed URL:** A file name built from its content so new content gets a new URL.

> 💡 **Think of It Like This**
> 
> Think about how a mother in a small town runs the kitchen. Every item has its own rule. Her recipe notebook never changes so she asks nobody. Salt comes from the spice box and she buys more only when a tin is empty.
> 
> Lunch uses the vegetables already in the fridge while someone fetches fresh ones for tomorrow. For milk she waits at the door until seven and then opens a packet. She pays school fees only at the counter and never guesses the amount.
> 
> **The notebook is cache only and the spice box is cache first. The fridge vegetables are stale while revalidate. Waiting until seven is network first with a timeout. The fee counter is network only.**

---

## 2. The Six Strategies

**Service Worker Routing and Precaching** showed how a rule picks a handler and **Cache API in Practice** covered `put` and `match` and `clone()`. Handlers that write share one helper.

```js
async function fetchAndStore(request, cache) {
  const response = await fetch(request);
  if (response.ok) await cache.put(request, response.clone());
  return response;
}
```

![Six strategies shown as a first step and a second step](../images/caching-strategies/flows.png)

*Six orders of the same two sources.*

**Cache only.** Read the cache and stop. It suits files saved during install such as the offline page.

```js
async function cacheOnly(event) {
  return (await caches.match(event.request)) ?? Response.error();
}
```

**Network only.** Ask the network and stop. It suits anything that must be live. Not calling `respondWith` at all does the same job.

```js
const networkOnly = (event) => fetch(event.request);
```

**Cache first.** Read the cache and use the network only on a miss. After one visit the file opens at once on any network. The copy never changes by itself so the URL must change with the content.

```js
async function cacheFirst(event, name) {
  const cache = await caches.open(name);
  return (await cache.match(event.request)) ?? fetchAndStore(event.request, cache);
}
```

**Network first.** Ask the network and read the cache only when the request fails. Users get the newest data they can reach. A request that has not failed yet keeps the screen waiting. A 500 counts as a reply and not a failure.

```js
async function networkFirst(event, name) {
  const cache = await caches.open(name);
  try {
    return await fetchAndStore(event.request, cache);
  } catch (error) {
    const saved = await cache.match(event.request);
    if (saved) return saved;
    throw error;
  }
}
```

**Stale while revalidate.** Answer from the cache and refresh the stored copy in the background. The user stays one visit behind. `event.waitUntil` keeps the worker alive after the page has its answer. Without it the browser can stop the worker and lose the refresh.

```js
async function staleWhileRevalidate(event, name) {
  const cache = await caches.open(name);
  const saved = await cache.match(event.request);
  const fresh = fetchAndStore(event.request, cache);
  event.waitUntil(fresh.catch(() => {}));
  return saved ?? fresh;
}
```

**Network first with a timeout.** Race the network against a timer. A quick reply wins and the user gets fresh data. When the timer wins the page gets the stored copy. It handles lie fi where the phone shows full bars and almost no data moves.

```js
async function networkFirstWithTimeout(event, name, limitMs) {
  const cache = await caches.open(name);
  const fresh = fetchAndStore(event.request, cache);
  event.waitUntil(fresh.catch(() => {}));
  const timer = new Promise((resolve) => setTimeout(resolve, limitMs, "late"));
  const first = await Promise.race([fresh.catch(() => "failed"), timer]);
  if (first !== "late" && first !== "failed") return first;
  return (await cache.match(event.request)) ?? fresh;
}
```

The request is not cancelled when the timer ends so a late reply still fills the cache for the next visit. With nothing stored the handler keeps waiting because a slow answer beats none. Two to three seconds suits most pages.

---

## 3. All Six Side by Side

This is the table to remember.

| Strategy | Online | Offline | Slow Network | How Fresh |
|---|---|---|---|---|
| Cache only | Instant | Instant or an error on a miss | Instant | As old as the last install |
| Network only | Normal wait | Error | Long wait | Always current |
| Cache first | Instant after one visit | Works if stored | Instant if stored | Old until the URL changes |
| Network first | Normal wait | Last stored copy | Long wait | Current when reachable |
| Stale while revalidate | Instant | Last stored copy | Instant | One visit behind |
| Network first with a timeout | Normal wait | Last stored copy | Stored copy after the limit | Current unless the timer wins |

Slow networks show the biggest gap.

![What four strategies show at 0 and 3 and 8 seconds](../images/caching-strategies/slow.png)

*An 8 second reply with a 3 second limit felt four ways.*

---

## 4. A Strategy for Each Kind of Request

A real app uses most of these at once. Sort requests by what a late or wrong answer costs.

| Resource | Strategy | Why |
|---|---|---|
| Hashed JS and CSS | Cache first | A new build means a new URL |
| Fonts and images | Cache first with limits. Stale while revalidate if a URL can change | Too many to keep forever |
| HTML page or app shell | Network first with a timeout or a precached shell | Fresh when it can be and never a hang |
| Feed or profile | Stale while revalidate. Network first if users expect the newest | A minute old is fine |
| Prices and stock and balances | Network first with a label or network only | An old number costs money |
| POST and payments | Network only and never cached | A stored reply would fake the work |

Here is part of that as router rules.

```js
const routes = [
  { match: ({ url }) => url.pathname.startsWith("/assets/"), handle: (e) => cacheFirst(e, "assets-v1") },
  { match: ({ request }) => request.mode === "navigate", handle: (e) => networkFirstWithTimeout(e, "pages-v1", 3000) },
  { match: ({ url }) => url.pathname === "/api/feed", handle: (e) => staleWhileRevalidate(e, "feed-v1") },
  { match: ({ url }) => url.pathname === "/api/rates", handle: (e) => networkFirst(e, "rates-v1") },
];
```

Balances and POST requests have no rule so they fall through to the network. A rate on screen is only a preview and the server must check it again on the order.

Workbox ships the same strategies by name with limits as plugins.

```js
import { registerRoute } from "workbox-routing";
import { CacheFirst, NetworkFirst, StaleWhileRevalidate } from "workbox-strategies";
import { ExpirationPlugin } from "workbox-expiration";
import { CacheableResponsePlugin } from "workbox-cacheable-response";
import { BroadcastUpdatePlugin } from "workbox-broadcast-update";

registerRoute(({ request }) => request.mode === "navigate", new NetworkFirst({
  cacheName: "pages-v1",
  networkTimeoutSeconds: 3,
}));
registerRoute(({ request }) => request.destination === "image", new CacheFirst({
  cacheName: "images-v1",
  plugins: [new ExpirationPlugin({ maxEntries: 60, maxAgeSeconds: 2592000 })],
}));
registerRoute(({ url }) => url.pathname === "/api/feed", new StaleWhileRevalidate({
  cacheName: "feed-v1",
  plugins: [new CacheableResponsePlugin({ statuses: [200] }), new BroadcastUpdatePlugin()],
}));
```

---

## 5. Keeping Each Strategy Honest

Old data is fine when the user knows it is old. Four habits keep it that way.

**Tell the page.** After a background refresh the cache is newer than the screen. Use this in place of `fetchAndStore` for that refresh.

```js
const updates = new BroadcastChannel("api-updates");

async function refreshAndTell(request, cache, saved) {
  const fresh = await fetchAndStore(request, cache);
  const changed = saved && fresh.ok && saved.headers.get("etag") !== fresh.headers.get("etag");
  if (changed) updates.postMessage({ url: request.url });
  return fresh;
}
```

The page listens on the same channel.

```js
const updates = new BroadcastChannel("api-updates");

updates.onmessage = ({ data }) => {
  if (data.url.endsWith("/api/feed")) showNewPostsBar();
};
```

- **postMessage**: Sent to one client by its id so only the asking tab hears it.
- **BroadcastChannel**: Every open tab of the origin hears it.

Never swap a list under a reader's thumb. A small New posts bar lets them choose the moment.

**Show a label.** Write through the `makeStore` helper from **Cache API in Practice** and each entry carries `x-saved-at`. A network reply has no stamp so the page can tell the two apart.

```js
const response = await fetch("/api/rates");
const savedAt = Number(response.headers.get("x-saved-at"));
label.textContent = savedAt ? `Last updated ${timeAgo(savedAt)}` : "Live rate";
```

**Set an age limit.** Read through that store too and an expired entry counts as a miss. A feed can be three days old with a label. A rate older than an hour should not appear at all.

**Version each cache.** Stale while revalidate paints stored JSON first. If a release changes the reply shape then new code reads the old shape. Bump `feed-v1` to `feed-v2` with that release and delete the old name during activate.

> **Golden Rule**
> 
> A stale copy with a label is a feature. A stale copy that looks live is a bug.

---

## 6. The Layers Above and Below the Worker

The worker is one layer in a stack and every layer keeps its own copy.

![Query library then service worker then HTTP cache then server](../images/caching-strategies/layers.png)

*A request falls through each layer until one answers.*

**Below the worker sits the HTTP cache.** A `fetch` in the worker still passes through it. If the API sends `max-age=3600` then network first can receive an hour old reply and store it as fresh. Send `no-cache` with an `ETag` on API reads so each fetch checks with the server and a 304 costs few bytes. The worker can also force that check per request.

```plaintext
Hashed files   Cache-Control: public, max-age=31536000, immutable
HTML pages     Cache-Control: no-cache
API reads      Cache-Control: private, no-cache
Balances       Cache-Control: no-store
```

```js
const response = await fetch(request, { cache: "no-cache" });
```

The Cache API ignores these headers so your own `put` can still save a `no-store` reply. Keep those routes out of your rules.

**Above the worker sits the query library.** **Server State Caching and Stale While Revalidate** taught this pattern in the client data layer with TanStack Query and SWR. This lesson works one layer down. That copy lives in memory for one session. The worker copy lives on disk and survives a closed tab or no signal.

Stacked without a plan the delays add up. A library refetch reaches a stale while revalidate worker and gets the old copy. The library marks it as just fetched while the real reply goes only into the cache. So let one layer own freshness. Usually the library decides when to refetch and the worker runs network first with a timeout as the offline net. A revalidating worker should trigger `invalidateQueries` with its message.

---

## 7. How to Choose and How to Test

After the GET check four questions settle most requests.

![A flowchart of questions that ends on one strategy](../images/caching-strategies/choose.png)

*Ask these in order for every request type.*

Then prove the choice. **Handling Slow and Flaky Networks** covered the tools so here are the checks. Visit each route once first to fill the cache.

| Check | How | What Must Be True |
|---|---|---|
| Offline | DevTools Offline preset | Stored routes open with a label. Payments show a clear error |
| Slow | A throttle profile plus a server delay | Timeout routes paint by the limit |
| Lie fi | A route that never answers | The home page still paints by the limit |
| Freshness | Change data and reload twice | The new data appears by the second load |
| Logout | Switch users and open Cache Storage | No personal entries remain |

DevTools throttling has not always slowed the worker's own requests so add a server delay too.

---

## 8. A Real Story: The Rate That Stayed Old

Satna in Madhya Pradesh has several large cement plants. A distributor there sells cement and steel and tiles to about 800 small dealers in towns such as Maihar and Nagod. Dealers order on budget phones from shops with patchy signal.

Founder Sharad Dwivedi wanted the ordering app to open fast. Frontend developer Pragya Chaurasia added a worker with one rule for every GET. Cache first. Pages opened at once.

Then the cement rate rose by ₹15 a bag on a Monday. On Thursday Maihar dealer Lalji Vishwakarma still saw the old rate and ordered 400 bags. His invoice came to ₹6,000 more than his screen. A fix to `/js/config.js` reached no phone at all.

Pragya flipped every rule to network first. Rates were right again. In Lalji's shop the phone showed full bars and moved almost no data so the home page hung for a minute.

She tried stale while revalidate for all API reads. Lalji signed out of a shared phone at the depot and dealer Anupama Sengar then saw his balance for a few seconds. During one deploy a refresh stored a 503 and the feed stayed broken all evening.

All three attempts chose a single rule for the whole app. Sharad asked her to list every request and answer the four questions.

> 💡 **Step by Step**
> 
> - Hashed scripts and styles stayed cache first and `config.js` got a hash.
> - Pages moved to network first with a 3 second limit.
> - Photos stayed cache first with a cap of 60 entries.
> - The feed kept stale while revalidate with a label and a New posts bar.
> - Rates and stock became network first with a one hour age limit and balances became network only.
> - Logout deleted every `user-` cache and only `ok` replies were stored.

![Four rules tried and the narrower rule that replaced each](../images/caching-strategies/story.png)

*Each failure became one narrow rule.*

Home now appeared within three seconds on the worst signal. Rate disputes stopped that season.

---

## 9. Run All Six in JavaScript

Node has no service workers so this demo models the rules with a fake clock and network and cache. The same three requests pass through each strategy on three networks and then the failures replay. It needs Node.js 18 or newer and no packages.

```js
const CACHE_READ_MS = 5;
const REFUSED_MS = 20;
const LIMIT_MS = 3000;

const NETWORKS = [
  { name: "Online", replyMs: 120 },
  { name: "Slow network", replyMs: 8000 },
  { name: "Offline", replyMs: null },
];

const REQUESTS = [
  { label: "script", url: "/assets/app.8aa744.js" },
  { label: "feed", url: "/api/feed" },
  { label: "new order", url: "/api/orders/7731" },
];

const LATEST = {
  "/assets/app.8aa744.js": "build 8aa744",
  "/api/feed": "feed from today",
  "/api/orders/7731": "order 7731",
};

const SAVED = {
  "/assets/app.8aa744.js": "build 8aa744",
  "/api/feed": "feed from yesterday",
};

const good = (body) => ({ status: 200, ok: true, body });
const part = (title) => console.log(`\n${title}`);
const say = (text) => console.log(`  ${text}`);
const row = (cells, widths) => say(cells.map((cell, i) => cell.padEnd(widths[i])).join("").trimEnd());

function makeClock() {
  const queue = [];
  const clock = { now: 0, ticket: 0 };
  clock.sleep = (ms) => new Promise((resolve) => {
    clock.ticket += 1;
    queue.push({ at: clock.now + ms, ticket: clock.ticket, resolve });
  });
  clock.settle = async () => {
    for (let turn = 0; turn < 200; turn += 1) await null;
  };
  clock.run = async () => {
    await clock.settle();
    while (queue.length) {
      queue.sort((a, b) => a.at - b.at || a.ticket - b.ticket);
      const next = queue.shift();
      clock.now = next.at;
      next.resolve();
      await clock.settle();
    }
  };
  return clock;
}

function makeWorld({ replyMs, server, saved = {}, checked = true }) {
  const clock = makeClock();
  const store = new Map(Object.entries(saved).map(([url, body]) => [url, good(body)]));
  const world = {
    clock,
    store,
    replyMs,
    server,
    checked,
    toldAt: null,
    async match(url) {
      await clock.sleep(CACHE_READ_MS);
      return store.get(url);
    },
    async fetch(url) {
      if (world.replyMs === null) {
        await clock.sleep(REFUSED_MS);
        throw new Error("no network");
      }
      await clock.sleep(world.replyMs);
      return world.server(url);
    },
  };
  return world;
}

async function fetchAndStore(world, url) {
  const reply = await world.fetch(url);
  if (reply.ok || !world.checked) world.store.set(url, reply);
  return reply;
}

const STRATEGIES = {
  "cache only": async (world, url) => {
    const saved = await world.match(url);
    if (!saved) throw new Error("not in the cache");
    return saved;
  },
  "network only": (world, url) => world.fetch(url),
  "cache first": async (world, url) => (await world.match(url)) ?? fetchAndStore(world, url),
  "network first": async (world, url) => {
    try {
      return await fetchAndStore(world, url);
    } catch (error) {
      const saved = await world.match(url);
      if (saved) return saved;
      throw error;
    }
  },
  "stale while revalidate": async (world, url) => {
    const saved = await world.match(url);
    const fresh = fetchAndStore(world, url).then((reply) => {
      if (saved && reply.ok && reply.body !== saved.body) world.toldAt = world.clock.now;
      return reply;
    });
    fresh.catch(() => {});
    return saved ?? fresh;
  },
  "network first with timeout": async (world, url) => {
    const fresh = fetchAndStore(world, url);
    fresh.catch(() => {});
    const timer = world.clock.sleep(LIMIT_MS).then(() => "late");
    const first = await Promise.race([fresh.catch(() => "failed"), timer]);
    if (first !== "late" && first !== "failed") return first;
    return (await world.match(url)) ?? fresh;
  },
};

async function visit(world, strategy, url) {
  const started = world.clock.now;
  const finish = (reply) => ({ ms: world.clock.now - started, reply });
  let outcome;
  strategy(world, url).then(
    (reply) => { outcome = finish(reply); },
    () => { outcome = finish(null); },
  );
  await world.clock.run();
  return outcome;
}

function stateOf(world, url, { reply }) {
  if (!reply) return "FAILED";
  return reply.body === world.server(url).body ? "fresh" : "stale";
}

const cell = (world, url, outcome) => `${outcome.ms} ms ${stateOf(world, url, outcome)}`;
const shopWorld = (replyMs) => makeWorld({ replyMs, server: (url) => good(LATEST[url]), saved: SAVED });

async function allStrategies() {
  part("Part 1: time to first paint and what the user gets");
  say("script is saved and matches the server");
  say("feed is saved but the server has a newer one");
  say("new order was never opened so nothing is saved");
  const widths = [29, 16, 16, 16];
  for (const network of NETWORKS) {
    const speed = network.replyMs === null ? "every request is refused" : `replies take ${network.replyMs} ms`;
    part(`${network.name}: ${speed}`);
    row(["strategy", ...REQUESTS.map(({ label }) => label)], widths);
    for (const [name, strategy] of Object.entries(STRATEGIES)) {
      const cells = [];
      for (const { url } of REQUESTS) {
        const world = shopWorld(network.replyMs);
        cells.push(cell(world, url, await visit(world, strategy, url)));
      }
      row([name, ...cells], widths);
    }
  }
}

async function twoVisits() {
  part("Part 2: open the feed twice on the slow network with a minute between");
  const widths = [29, 16, 16, 16];
  row(["strategy", "first visit", "second visit", "page told at"], widths);
  const url = "/api/feed";
  for (const name of ["cache first", "network first", "stale while revalidate", "network first with timeout"]) {
    const world = shopWorld(8000);
    const first = await visit(world, STRATEGIES[name], url);
    const firstCell = cell(world, url, first);
    world.clock.now += 60000;
    const second = await visit(world, STRATEGIES[name], url);
    const told = world.toldAt === null ? "never" : `${world.toldAt} ms`;
    row([name, firstCell, cell(world, url, second), told], widths);
  }
}

async function unhashedUrl() {
  part("Part 3: cache first after a deploy, three visits to each URL");
  const files = { "/js/config.js": "new config", "/js/config.4d1f.js": "new config" };
  const world = makeWorld({
    replyMs: 120,
    server: (url) => good(files[url]),
    saved: { "/js/config.js": "old config" },
  });
  for (const url of Object.keys(files)) {
    const seen = [];
    for (let day = 1; day <= 3; day += 1) {
      seen.push(stateOf(world, url, await visit(world, STRATEGIES["cache first"], url)));
    }
    say(`${url.padEnd(22)}${seen.join(" ")}`);
  }
}

async function afterLogout() {
  part("Part 4: stale while revalidate on a shared phone");
  const url = "/api/balance";
  for (const clears of [false, true]) {
    let user = "Lalji";
    const world = makeWorld({ replyMs: 120, server: () => good(`balance of ${user}`) });
    await visit(world, STRATEGIES["stale while revalidate"], url);
    if (clears) world.store.clear();
    user = "Anupama";
    const { ms, reply } = await visit(world, STRATEGIES["stale while revalidate"], url);
    say(`${clears ? "logout clears the cache" : "logout keeps the cache"}: Anupama sees ${reply.body} at ${ms} ms`);
  }
}

async function lieFi() {
  part("Part 5: full bars and a reply that takes 60000 ms");
  for (const name of ["network first", "network first with timeout"]) {
    const world = makeWorld({ replyMs: 60000, server: (url) => good(LATEST[url]), saved: SAVED });
    say(`${name.padEnd(29)}${cell(world, "/api/feed", await visit(world, STRATEGIES[name], "/api/feed"))}`);
  }
}

async function failedReply() {
  part("Part 6: a 503 during a deploy and then the signal drops");
  const url = "/api/feed";
  for (const checked of [false, true]) {
    const world = makeWorld({
      replyMs: 120,
      server: () => ({ status: 503, ok: false, body: "an error page" }),
      saved: { [url]: "feed from yesterday" },
      checked,
    });
    await visit(world, STRATEGIES["stale while revalidate"], url);
    world.replyMs = null;
    const { reply } = await visit(world, STRATEGIES["stale while revalidate"], url);
    say(`${checked ? "ok check" : "no ok check"}: next visit shows ${reply.body}`);
  }
}

await allStrategies();
await twoVisits();
await unhashedUrl();
await afterLogout();
await lieFi();
await failedReply();
```

Save it as strategies.mjs and run `node strategies.mjs` in a terminal.

```plaintext

Part 1: time to first paint and what the user gets
  script is saved and matches the server
  feed is saved but the server has a newer one
  new order was never opened so nothing is saved

Online: replies take 120 ms
  strategy                     script          feed            new order
  cache only                   5 ms fresh      5 ms stale      5 ms FAILED
  network only                 120 ms fresh    120 ms fresh    120 ms fresh
  cache first                  5 ms fresh      5 ms stale      125 ms fresh
  network first                120 ms fresh    120 ms fresh    120 ms fresh
  stale while revalidate       5 ms fresh      5 ms stale      125 ms fresh
  network first with timeout   120 ms fresh    120 ms fresh    120 ms fresh

Slow network: replies take 8000 ms
  strategy                     script          feed            new order
  cache only                   5 ms fresh      5 ms stale      5 ms FAILED
  network only                 8000 ms fresh   8000 ms fresh   8000 ms fresh
  cache first                  5 ms fresh      5 ms stale      8005 ms fresh
  network first                8000 ms fresh   8000 ms fresh   8000 ms fresh
  stale while revalidate       5 ms fresh      5 ms stale      8005 ms fresh
  network first with timeout   3005 ms fresh   3005 ms stale   8000 ms fresh

Offline: every request is refused
  strategy                     script          feed            new order
  cache only                   5 ms fresh      5 ms stale      5 ms FAILED
  network only                 20 ms FAILED    20 ms FAILED    20 ms FAILED
  cache first                  5 ms fresh      5 ms stale      25 ms FAILED
  network first                25 ms fresh     25 ms stale     25 ms FAILED
  stale while revalidate       5 ms fresh      5 ms stale      25 ms FAILED
  network first with timeout   25 ms fresh     25 ms stale     25 ms FAILED

Part 2: open the feed twice on the slow network with a minute between
  strategy                     first visit     second visit    page told at
  cache first                  5 ms stale      5 ms stale      never
  network first                8000 ms fresh   8000 ms fresh   never
  stale while revalidate       5 ms stale      5 ms fresh      8005 ms
  network first with timeout   3005 ms stale   3005 ms fresh   never

Part 3: cache first after a deploy, three visits to each URL
  /js/config.js         stale stale stale
  /js/config.4d1f.js    fresh fresh fresh

Part 4: stale while revalidate on a shared phone
  logout keeps the cache: Anupama sees balance of Lalji at 5 ms
  logout clears the cache: Anupama sees balance of Anupama at 125 ms

Part 5: full bars and a reply that takes 60000 ms
  network first                60000 ms fresh
  network first with timeout   3005 ms stale

Part 6: a 503 during a deploy and then the signal drops
  no ok check: next visit shows an error page
  ok check: next visit shows feed from yesterday
```

Here is what each part does.

1. **makeClock.** Runs waiting tasks in time order with no real timers.
2. **STRATEGIES.** The six handlers from section 2 on a fake cache and network.
3. **visit and stateOf.** Record when the answer lands and whether it matches the server.

On the slow network in Part 1 plain network first paints at 8000 ms and the timeout version at 3005 ms with a stale feed. With nothing stored the new order paints at 8000 ms instead of failing at the limit.

In Part 2 the timeout version is fresh on the second visit though the first reply lost the race.

Set `LIMIT_MS` to 100 and the online feed turns stale.

---

## 10. Common Mistakes

Parts 3 to 6 of the demo replay these four failures.

| Failure | What Users See | Fix |
|---|---|---|
| Cache first on an unhashed URL | Old code forever | Hash the name or use stale while revalidate |
| Stale while revalidate on personal data | The last user's data after logout | Clear per user caches on logout |
| Network first with no timeout | A spinner for a minute on lie fi | Add a time limit |
| Caching a failed reply | An error long after the server recovers | Store only when `response.ok` is true |

Name personal caches with one prefix so logout can find them.

```js
async function clearUserCaches() {
  const names = await caches.keys();
  const personal = names.filter((name) => name.startsWith("user-"));
  await Promise.all(personal.map((name) => caches.delete(name)));
}
```

A refresh still running can write once the caches are gone. Put the user id in the name and that late write lands where nobody reads.

> **Golden Rule**
> 
> Pick the strategy from the cost of a wrong answer. Speed is the easy half.

---

## 11. Interview Questions

These check whether you can defend each choice.

| Question | Short Answer |
|---|---|
| How do cache first and network first differ? | One uses the network on a miss. The other uses the copy on a failure. |
| Why does network first need a timeout? | A slow request has not failed so nothing triggers the fallback. |
| Why not use stale while revalidate for a balance? | It is one visit behind and users act on that number. |
| What does waitUntil do here? | It keeps the worker alive until the background write finishes. |
| How does Cache-Control affect a worker? | Its fetch still passes through the HTTP cache so `max-age` can feed it an old reply. |
| What if the worker and the query library both revalidate? | The library can take an old copy as new. Let one layer own freshness. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A strategy fixes the order of cache and network for one kind of request.
- Cache first needs a URL that changes with its content.
- Stale while revalidate is instant and one visit behind.
- Network first needs a time limit and a late reply still fills the cache.
- POST and payments are network only and never cached.
- Tell the page about new data and label or expire old data.
- Worker fetches still pass through the HTTP cache.
- Clear personal caches on logout and store only good replies.

The next lesson **Progressive Web Apps** shows how these pieces come together in a site people can install.
