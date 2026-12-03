# Service Worker Routing and Precaching

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/service-worker-routing-and-precaching

An active service worker does nothing useful until you tell it how to answer requests. Two jobs decide whether your app opens with no signal. **Routing** picks an answer for each request. **Precaching** stores the files those answers need before anyone asks. Get them wrong and a normal deploy becomes a white screen.

![A build writes a manifest. Install stores the files and activate deletes older copies. A router then answers each fetch event by its first matching rule](../images/service-worker-routing-and-precaching/overview.png)

*Files are stored ahead of time and every request is answered by rule.*

This lesson covers the fetch event and a small router with ordered rules. It shows how page loads get an app shell or an offline page and how a build time manifest fills a versioned precache. An eye hospital trust in Satara shows what five traps cost and a Node model replays each rule.

---

## 1. Understanding Routing and Precaching

These terms appear in every section below.

- **Fetch event:** Fires in the worker for each request from a page it controls.
- **Navigation request:** A request that loads a whole page. Its mode is `navigate`.
- **App shell:** The small HTML and core JS and CSS that draw the frame of the app.
- **Precache:** Files stored during install from a list known at build time.
- **Precache manifest:** That list with a hashed name or a revision for each file.
- **Runtime caching:** Storing replies as they pass through the worker.

> 💡 **Think of It Like This**
> 
> Think about the passenger ship from Chennai to the Andaman Islands. The voyage takes about three days with no shop at sea. Before sailing the purser loads the galley from a stores list and marks each crate with the voyage number. Load too much and the ship leaves late. Old crates come off in port.
> 
> On board a counter man reads a card of rules from the top and the first rule that fits decides. Meals come from the galley. A sealed letter goes to the post bag unopened. Trouble starts when a menu card from the last voyage lists a dish whose crate has gone ashore.
> 
> **The stores list is the precache manifest and the voyage number is the cache version. Loading is install and clearing old crates is activate. The rule card is the router and the letter is a POST. The old menu card is a stale index.html.**

---

## 2. The Fetch Event and respondWith

Each request from a controlled page fires one fetch event. That covers page loads and scripts and images and fonts and `fetch()` calls. Requests to other origins fire it too.

```js
self.addEventListener("fetch", (event) => {
  if (event.request.method !== "GET") return;
  event.respondWith(answer(event.request));
});
```

| What the Handler Does | What the Browser Does |
|---|---|
| Calls `event.respondWith(promise)` | Gives the page whatever the promise resolves to |
| Returns without calling it | Goes to the network as if no worker existed |
| Calls it and the promise rejects | The page sees a network error |

Doing nothing is a real choice. Falling through is the safest answer for any request you do not fully understand.

Four fields carry nearly every decision.

| Field | Typical Values | What It Tells You |
|---|---|---|
| `request.method` | GET or POST | Only GET can be cached |
| `url.origin` | Yours or another site's | Cross origin replies may be opaque |
| `request.destination` | document or script or style or image or font | The kind of file. Empty for `fetch()` calls |
| `request.mode` | `navigate` or `cors` or `no-cors` | Whether this is a page load |

Never touch a non GET request. A POST changes something on the server so a stored reply would pretend the work happened.

---

## 3. A Small Router With Ordered Rules

A chain of conditions gets messy after a few releases. A list of rules reads better and is easy to test.

```js
const isPage = ({ request }) => request.mode === "navigate";
const ours = ({ url }) => url.origin === self.location.origin;

const routes = [
  { match: (r) => isPage(r) && r.url.pathname.startsWith("/reports/"), handle: servePage },
  { match: isPage, handle: serveShell },
  { match: (r) => ours(r) && PRECACHED.has(r.url.pathname), handle: fromPrecache },
  { match: (r) => ours(r) && r.request.destination === "image", handle: saveImage },
  { match: (r) => ours(r) && r.url.pathname === "/api/camps", handle: saveCampList },
];

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET") return;
  const url = new URL(request.url);
  const route = routes.find((rule) => rule.match({ request, url }));
  if (route) event.respondWith(route.handle(event));
});
```

The first match wins so narrow rules sit above broad ones. The reports rule sits above the shell rule or it would never run.

![Six tests in order. Non GET and unmatched requests pass through. Page loads get the network or the shell. Manifest files use the precache. Images and the camp list use a runtime cache](../images/service-worker-routing-and-precaching/router.png)

*Rules run from the top and the first yes ends the search.*

Notice what has no rule. POST requests and other origins and any new endpoint all fall through. A new API stays uncached until someone adds a rule on purpose.

---

## 4. Navigation Requests and the Offline Page

A navigation matters most because a failure shows the browser's own error page. There are two common answers.

- **App Shell**: For a single page app. Every page load gets the same precached index.html and JavaScript draws the route. It opens at once with or without signal.
- **Network With an Offline Page**: For server rendered pages. Try the network and show a precached offline.html when that fails. Pages stay fresh but a slow network means a slow page.

```js
async function serveShell() {
  const cache = await caches.open(PRECACHE);
  return cache.match("/index.html");
}

async function servePage(event) {
  try {
    return (await event.preloadResponse) ?? (await fetch(event.request));
  } catch {
    const cache = await caches.open(PRECACHE);
    return cache.match("/offline.html");
  }
}
```

Most apps mix both. Anything that needs the server such as `/auth/callback` needs its own rule above the shell rule.

A stopped worker must boot before it can answer and the network request cannot start until it does. **Navigation preload** starts that request while the worker boots and hands over the result as `event.preloadResponse`.

![Without preload the network request starts after the worker boots. With preload both start together so the page shows sooner](../images/service-worker-routing-and-precaching/preload.png)

*The boot time stops adding to the wait.*

Turn it on during activate with `self.registration.navigationPreload?.enable()`. Use it only when pages go to the network because a shell from the precache wastes the request.

---

## 5. Precaching During Install

Precaching stores a known list of files before the new worker takes charge. The build writes that list.

A bundler names files by content as in `app.44bf14.js`. New content gets a new name and unchanged content keeps its name. A fixed URL such as `/index.html` gets a revision instead.

```json
{
  "version": "v42",
  "files": [
    { "url": "/index.html", "revision": "f0b750" },
    { "url": "/offline.html", "revision": "8cbe7d" },
    { "url": "/assets/app.8aa744.js", "revision": null },
    { "url": "/assets/app.48399b.css", "revision": null },
    { "url": "/assets/nunito.5b2e90.woff2", "revision": null }
  ]
}
```

Each build gets its own cache and activate removes the older ones.

```js
const MANIFEST = self.__MANIFEST;
const PRECACHE = `precache-${MANIFEST.version}`;
const PRECACHED = new Set(MANIFEST.files.map((file) => file.url));

self.addEventListener("install", (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(PRECACHE);
    await cache.addAll(MANIFEST.files.map(({ url }) => new Request(url, { cache: "reload" })));
  })());
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    const old = names.filter((name) => name.startsWith("precache-") && name !== PRECACHE);
    await Promise.all(old.map((name) => caches.delete(name)));
  })());
});
```

- **The list lives in the worker.** The build writes it into `sw.js` in place of `self.__MANIFEST`. So a new build changes the file and the browser starts installing it.
- **One cache for each build.** The running version stays whole while the new one fills.
- **All or nothing.** `addAll` rejects if any file fails and the install fails with it.
- **Fresh copies.** `cache: "reload"` skips the HTTP cache so an old index.html cannot slip in.
- **Delete only your own.** The prefix check leaves runtime caches alone.

**Service Worker Lifecycle** covered when these steps run and how a new version takes over.

![Two precaches side by side. Each index.html names the script beside it and the unchanged CSS keeps its name](../images/service-worker-routing-and-precaching/versions.png)

*Each version is a matching set of page and files.*

---

## 6. How Much to Precache

Every byte on the list downloads during the first visit on top of the page itself. On a slow network it competes with what the user is waiting to see and a long install has more chances to fail.

| File | Precache It | Why |
|---|---|---|
| index.html and offline.html | Yes | Nothing opens without them |
| Main JS and CSS | Yes | They draw the shell |
| One or two subset fonts | Yes | Text stays stable offline |
| Lazy screens | Only core offline ones | Most users never open most screens |
| Photos and API replies | No | Too many and they change |
| Source maps | Never | Users have no need for them |

The list draws on the pool from **Storage Quotas and Eviction** and two versions sit side by side while a new one installs. A lazy screen left off the list needs the network the first time so catch the failed import and show a short message.

> **Golden Rule**
> 
> Precache what the app needs to open and nothing more.

---

## 7. Runtime Caching in Brief

Some things cannot be listed at build time. Camp photos and API replies exist only once someone asks for them. So the worker stores them as they pass through.

```js
async function saveImage({ request }) {
  const cache = await caches.open("images-v1");
  const saved = await cache.match(request);
  if (saved) return saved;
  const response = await fetch(request);
  if (response.ok) await cache.put(request, response.clone());
  return response;
}
```

`clone()` is needed because a body can be read only once. **Caching Strategies** compares the ways to choose between the cache and the network.

---

## 8. What Workbox Does

Workbox is a set of libraries from Google that writes most of this code for you. Its details change between versions so check the current docs.

```js
import { precacheAndRoute, createHandlerBoundToURL } from "workbox-precaching";
import { registerRoute, NavigationRoute } from "workbox-routing";
import { CacheFirst } from "workbox-strategies";

precacheAndRoute(self.__WB_MANIFEST);
registerRoute(new NavigationRoute(createHandlerBoundToURL("/index.html")));
registerRoute(
  ({ request, url }) => request.destination === "image" && url.origin === self.location.origin,
  new CacheFirst({ cacheName: "images-v1" }),
);
```

| Piece | What It Replaces |
|---|---|
| Bundler plugin | Building the manifest and writing it into the worker as `self.__WB_MANIFEST` |
| `precacheAndRoute` | Install and the build file route and removing old entries |
| `registerRoute` | One rule in your router |

- **Hand Written Is Fine**: A short list and a few rules that fit in one file. Each build downloads the whole list again unless you copy unchanged files across.
- **Reach for Workbox**: The bundler emits many files. Only changed entries download and edge cases are handled. You take on a dependency to maintain.

---

## 9. Five Traps

Each of these passes a quick test on a laptop with a warm cache.

| Trap | What Users See | Fix |
|---|---|---|
| Caching an error or opaque reply | A 500 page long after the server recovers | Store only when `response.ok` is true. Opaque replies have status 0 and fail it |
| Stale index.html after a deploy | A white screen | Keep it in the versioned precache with its files |
| Offline page not in the precache | The browser's error page | List it in the manifest |
| A route that matches too much | One user's data on another user's screen | Name exact read only paths and never all of /api |
| respondWith called too late | The worker seems to do nothing | Call it before any `await` |

The second trap hits right after a release. Suppose a rule keeps index.html in a cache with a fixed name. The new worker deletes the old precache and the deploy deletes the old files. The kept page still names them.

![A fixed cache keeps the old index.html whose script is gone so the screen goes white. A versioned precache keeps page and script together so the app starts](../images/service-worker-routing-and-precaching/stale.png)

*A page must travel with the files it names.*

Three habits close it. A page and its files share one versioned precache. The server keeps old hashed files for a few releases because open tabs still load lazy chunks. A missing `/assets/` path returns a real 404 and never index.html.

The last trap looks harmless.

```js
self.addEventListener("fetch", async (event) => {
  const saved = await caches.match(event.request);
  event.respondWith(saved ?? fetch(event.request));
});
```

The first `await` ends the synchronous part of the handler. So the browser goes to the network and the late call throws InvalidStateError. Pass in a promise from the start.

```js
self.addEventListener("fetch", (event) => {
  event.respondWith(caches.match(event.request).then((saved) => saved ?? fetch(event.request)));
});
```

---

## 10. A Real Story: The Eye Camp That Asked for a Deleted File

Satara sits below the Sahyadris in western Maharashtra. Villages near the Koyna backwaters often have no mobile signal.

An eye hospital trust there runs free screening camps in those villages. Optometrists record vision tests on shared tablets through a web app. Medical director Dr Sadhana Pawar wanted it to work offline so frontend developer Swapnil Salunkhe added a service worker.

His first version precached the whole 14 MB build. At about 300 kbps in the field that took over six minutes and one dropped file failed the install. A rule for all of /api stored every reply. Optometrist Vaishali Nikam's name stayed on a tablet after coordinator Mangesh Dhumal logged in and a 500 from the camp list stayed for days.

A release then went out the night before a camp at Bamnoli. Tablets picked up the new worker on hospital WiFi but index.html sat in a fixed cache outside the manifest. Next morning 140 patients stood in line and every tablet opened to a white screen. The old page was asking for a script that no longer existed. Mangesh went back to paper forms.

> 💡 **Step by Step**
> 
> - Swapnil cut the list to the shell and core files and the offline page. It fell to 900 KB.
> - `index.html` moved into the versioned precache with a revision.
> - The deploy kept hashed files for the last three releases and missing `/assets/` paths returned a real 404.
> - The wide rule became one rule for `/api/camps` and every stored reply had to pass `response.ok`.
> - Each release was tested with the signal off before any camp.

![Six problems from the first rollout and the fix for each](../images/service-worker-routing-and-precaching/story.png)

*Same tablets and the same villages with a list that fits.*

A new tablet was ready in under half a minute. The next Bamnoli camp finished on screen.

---

## 11. Model the Router in JavaScript

Node has no service workers. This demo is a tiny model with a fake server and a fake cache store. It models the rules and is not the real browser API. It needs Node.js 18 or newer and no packages.

```js
const SOURCES = {
  v41: { app: "vision test", css: "paper theme", report: "camp report" },
  v42: { app: "vision test with barcode", css: "paper theme", report: "camp report with totals" },
};

const part = (title) => console.log(`\n${title}`);
const say = (text) => console.log(`  ${text}`);

const hashOf = (text) => {
  let h = 2166136261;
  for (const ch of text) h = Math.imul(h ^ ch.codePointAt(0), 16777619) >>> 0;
  return h.toString(16).padStart(8, "0").slice(0, 6);
};

const ask = (url, extra = {}) => ({ method: "GET", mode: "cors", destination: "", url, ...extra });
const page = (url) => ask(url, { mode: "navigate", destination: "document" });
const reply = (status, body, type = "basic") => ({ status, ok: status >= 200 && status < 300, body, type });

function build(version) {
  const source = SOURCES[version];
  const asset = (name, type, body) => ({ url: `/assets/${name}.${hashOf(body)}.${type}`, body, hashed: true });
  const app = asset("app", "js", source.app);
  const css = asset("app", "css", source.css);
  const report = asset("report", "js", source.report);
  const index = { url: "/index.html", body: `${app.url} ${css.url}`, hashed: false };
  const offline = { url: "/offline.html", body: "You are offline", hashed: false };
  const listed = [index, offline, app, css];
  return {
    version,
    app: app.url,
    report: report.url,
    files: [...listed, report],
    manifest: listed.map((file) => ({ url: file.url, revision: file.hashed ? null : hashOf(file.body) })),
  };
}

const server = {
  files: new Map(),
  online: true,
  user: "Vaishali",
  broken: new Set(),
  deploy(output, keepOld) {
    if (!keepOld) this.files.clear();
    output.files.forEach((file) => this.files.set(file.url, file.body));
    say(`deploy ${output.version}: server ${keepOld ? "keeps" : "deletes"} older hashed files`);
  },
  fetch(req) {
    if (!this.online) return null;
    if (req.method === "POST") return reply(201, "saved");
    if (req.mode === "no-cors") return reply(0, "hidden", "opaque");
    if (req.url.startsWith("https://")) return reply(200, "rates", "cors");
    if (this.broken.has(req.url)) return reply(500, "server error");
    if (req.url.startsWith("/reports/")) return reply(200, "report page");
    if (req.mode === "navigate") return reply(200, this.files.get("/index.html"));
    if (req.url === "/api/me") return reply(200, this.user);
    if (req.url === "/api/camps") return reply(200, "camp list");
    if (req.url.startsWith("/images/")) return reply(200, "pixels");
    return this.files.has(req.url) ? reply(200, this.files.get(req.url)) : reply(404, "not found");
  },
};

const store = new Map();
const cacheOf = (name) => {
  if (!store.has(name)) store.set(name, new Map());
  return store.get(name);
};

function network(req) {
  const res = server.fetch(req);
  return res ? { ...res, from: "network" } : { ...reply(0, ""), from: "no network", failed: true };
}

function readThrough(name, keyOf = (req) => req.url) {
  return (req) => {
    const saved = cacheOf(name).get(keyOf(req));
    if (saved) return { ...saved, from: name };
    const res = network(req);
    if (res.ok) cacheOf(name).set(keyOf(req), res);
    const note = res.failed ? "" : res.ok ? ` and stored in ${name}` : " and not stored";
    return { ...res, from: `${res.from}${note}` };
  };
}

function makeWorker(output, { fixedPages = false, wideApi = false } = {}) {
  const precache = `precache-${output.version}`;
  const list = output.manifest.filter((file) => !(fixedPages && file.url === "/index.html"));
  const urls = new Set(list.map((file) => file.url));
  const fromPrecache = (url) => ({ ...cacheOf(precache).get(url), from: precache });
  const serverPage = (req) => {
    const res = network(req);
    return res.failed ? { ...fromPrecache("/offline.html"), from: `${precache} offline page` } : res;
  };
  const shell = fixedPages ? readThrough("pages", () => "/index.html") : () => fromPrecache("/index.html");
  const isNavigation = (req) => req.mode === "navigate";
  const isApi = (req) => (wideApi ? req.url.startsWith("/api/") : req.url === "/api/camps");
  const routes = [
    { name: "server page", match: (req) => isNavigation(req) && req.url.startsWith("/reports/"), handle: serverPage },
    { name: "shell", match: isNavigation, handle: shell },
    { name: "build file", match: (req) => urls.has(req.url), handle: (req) => fromPrecache(req.url) },
    { name: "image", match: (req) => req.destination === "image", handle: readThrough("images") },
    { name: wideApi ? "all of /api" : "camp list", match: isApi, handle: readThrough("api") },
  ];
  return { output, precache, list, routes };
}

function install(worker) {
  const cache = cacheOf(worker.precache);
  worker.list.forEach(({ url }) => cache.set(url, server.fetch(ask(url))));
  say(`install: ${worker.list.length} files stored in ${worker.precache}`);
}

function activate(worker) {
  const old = [...store.keys()].filter((name) => name.startsWith("precache-") && name !== worker.precache);
  old.forEach((name) => store.delete(name));
  say(`activate: deleted ${old.join(" ") || "nothing"} and caches are now ${[...store.keys()].join(" ")}`);
}

function answer(worker, req) {
  const eligible = req.method === "GET" && req.url.startsWith("/");
  const route = eligible ? worker.routes.find((rule) => rule.match(req)) : null;
  const res = route ? route.handle(req) : network(req);
  const shown = req.url.replace(/^https:\/\//, "").padEnd(32);
  say(`${req.method.padEnd(4)} ${shown} ${(route?.name ?? "no rule").padEnd(11)} ${res.status} ${res.from}`);
  return res;
}

function openApp(worker) {
  const shell = answer(worker, page("/"));
  const loaded = shell.body.split(" ").map((url) => answer(worker, ask(url, { destination: "script" })));
  say(loaded.every((res) => res.ok) ? "result: the app starts" : "result: white screen");
}

function reset(output) {
  store.clear();
  server.files = new Map(output.files.map((file) => [file.url, file.body]));
}

async function dispatchFetch(handler, req) {
  const event = {
    request: req,
    open: true,
    reply: null,
    respondWith(promise) {
      if (!this.open) throw new Error("InvalidStateError");
      this.reply = promise;
    },
  };
  const running = handler(event);
  event.open = false;
  const answered = event.reply ? await event.reply : network(req);
  const thrown = await Promise.resolve(running).then(() => "", (err) => ` and the handler threw ${err.message}`);
  say(`${handler.name}: reply from ${answered.from}${thrown}`);
}

const v41 = build("v41");
const v42 = build("v42");

part("Part 1: build v41 and install");
reset(v41);
v41.manifest.forEach((file) => say(`${file.url.padEnd(26)} revision ${file.revision}`));
const worker = makeWorker(v41);
install(worker);
activate(worker);

const REQUESTS = [
  page("/camps/17"),
  page("/reports/2026"),
  ask(v41.app, { destination: "script" }),
  ask("/images/chart.png", { destination: "image" }),
  ask("/api/patients", { method: "POST" }),
  ask("https://rates.example/api/today"),
];

part("Part 2: the same requests with the signal on");
REQUESTS.forEach((req) => answer(worker, req));

part("Part 3: the same requests with the signal off");
server.online = false;
REQUESTS.forEach((req) => answer(worker, req));
server.online = true;

part("Part 4: what must never be stored");
server.broken.add("/images/camp.png");
answer(worker, ask("/images/camp.png", { destination: "image" }));
server.broken.clear();
answer(worker, ask("/images/camp.png", { destination: "image" }));
const opaque = network(ask("https://tiles.example/map.png", { mode: "no-cors" }));
say(`opaque reply has status ${opaque.status} and ok ${opaque.ok} so the same check refuses it`);
const wide = makeWorker(v41, { wideApi: true });
answer(wide, ask("/api/me"));
server.user = "Mangesh";
say("Mangesh logs in on the same tablet");
say(`wide rule greets ${answer(wide, ask("/api/me")).body}`);
say(`narrow rule greets ${answer(worker, ask("/api/me")).body}`);

part("Part 5: respondWith must be called before the handler returns");
const lookup = async () => ({ from: worker.precache });
await dispatchFetch(async function lateHandler(event) {
  const hit = await lookup();
  event.respondWith(hit);
}, ask(v41.app));
await dispatchFetch(function onTimeHandler(event) {
  event.respondWith(lookup());
}, ask(v41.app));

part("Part 6: the bug with index.html in a fixed cache");
reset(v41);
const bugOld = makeWorker(v41, { fixedPages: true });
install(bugOld);
activate(bugOld);
openApp(bugOld);
server.deploy(v42, false);
const bugNew = makeWorker(v42, { fixedPages: true });
install(bugNew);
activate(bugNew);
openApp(bugNew);

part("Part 7: the fix with index.html in the versioned precache");
reset(v41);
const fixOld = makeWorker(v41);
install(fixOld);
activate(fixOld);
openApp(fixOld);
server.deploy(v42, true);
const fixNew = makeWorker(v42);
install(fixNew);
activate(fixNew);
openApp(fixNew);
say("a tab still on v41 opens its lazy report screen");
answer(fixNew, ask(v41.report, { destination: "script" }));
```

Save it as sw_router.mjs and run `node sw_router.mjs` in a terminal.

```plaintext

Part 1: build v41 and install
  /index.html                revision f1d720
  /offline.html              revision 8cbe7d
  /assets/app.44bf14.js      revision null
  /assets/app.48399b.css     revision null
  install: 4 files stored in precache-v41
  activate: deleted nothing and caches are now precache-v41

Part 2: the same requests with the signal on
  GET  /camps/17                        shell       200 precache-v41
  GET  /reports/2026                    server page 200 network
  GET  /assets/app.44bf14.js            build file  200 precache-v41
  GET  /images/chart.png                image       200 network and stored in images
  POST /api/patients                    no rule     201 network
  GET  rates.example/api/today          no rule     200 network

Part 3: the same requests with the signal off
  GET  /camps/17                        shell       200 precache-v41
  GET  /reports/2026                    server page 200 precache-v41 offline page
  GET  /assets/app.44bf14.js            build file  200 precache-v41
  GET  /images/chart.png                image       200 images
  POST /api/patients                    no rule     0 no network
  GET  rates.example/api/today          no rule     0 no network

Part 4: what must never be stored
  GET  /images/camp.png                 image       500 network and not stored
  GET  /images/camp.png                 image       200 network and stored in images
  opaque reply has status 0 and ok false so the same check refuses it
  GET  /api/me                          all of /api 200 network and stored in api
  Mangesh logs in on the same tablet
  GET  /api/me                          all of /api 200 api
  wide rule greets Vaishali
  GET  /api/me                          no rule     200 network
  narrow rule greets Mangesh

Part 5: respondWith must be called before the handler returns
  lateHandler: reply from network and the handler threw InvalidStateError
  onTimeHandler: reply from precache-v41

Part 6: the bug with index.html in a fixed cache
  install: 3 files stored in precache-v41
  activate: deleted nothing and caches are now precache-v41
  GET  /                                shell       200 network and stored in pages
  GET  /assets/app.44bf14.js            build file  200 precache-v41
  GET  /assets/app.48399b.css           build file  200 precache-v41
  result: the app starts
  deploy v42: server deletes older hashed files
  install: 3 files stored in precache-v42
  activate: deleted precache-v41 and caches are now pages precache-v42
  GET  /                                shell       200 pages
  GET  /assets/app.44bf14.js            no rule     404 network
  GET  /assets/app.48399b.css           build file  200 precache-v42
  result: white screen

Part 7: the fix with index.html in the versioned precache
  install: 4 files stored in precache-v41
  activate: deleted nothing and caches are now precache-v41
  GET  /                                shell       200 precache-v41
  GET  /assets/app.44bf14.js            build file  200 precache-v41
  GET  /assets/app.48399b.css           build file  200 precache-v41
  result: the app starts
  deploy v42: server keeps older hashed files
  install: 4 files stored in precache-v42
  activate: deleted precache-v41 and caches are now precache-v42
  GET  /                                shell       200 precache-v42
  GET  /assets/app.8aa744.js            build file  200 precache-v42
  GET  /assets/app.48399b.css           build file  200 precache-v42
  result: the app starts
  a tab still on v41 opens its lazy report screen
  GET  /assets/report.359785.js         no rule     200 network
```

Here is what each part does.

1. **build.** Names files from their content and writes the manifest.
2. **makeWorker.** Holds the ordered rules.
3. **answer.** Skips non GET and cross origin requests and finds the first match.
4. **readThrough.** Runtime caching that stores only good replies.
5. **dispatchFetch.** Closes the event when the handler returns.

In Part 3 the shell and script and image answer with the signal off and the POST fails where the page can handle it. In Part 6 the kept index.html asks for app.44bf14.js and gets a 404. The CSS still loads because its name never changed.

Change `server.deploy(v42, true)` to false in Part 7 and the last request turns into a 404.

---

## 12. Common Mistakes

These go beyond the five traps.

- Editing the manifest by hand so it drifts from the build.
- Looking up the page URL in the cache so a query string misses the shell.
- Turning on navigation preload and never reading `event.preloadResponse`.
- Giving index.html a long cache lifetime at the CDN.

---

## 13. Interview Questions

These questions check whether you can reason about each request and each release.

| Question | Short Answer |
|---|---|
| What if a handler never calls respondWith? | The browser sends the request to the network as normal. |
| Why must respondWith be called synchronously? | Once the handler returns the browser stops waiting and a later call throws. |
| What is navigation preload? | The browser starts the page request while the worker boots. |
| Why generate the manifest at build time? | It always matches the hashed files and a new one changes the worker. |
| What belongs in a precache? | The shell and core JS and CSS and the offline page and key fonts. |
| Why can a deploy cause a white screen? | A stale index.html names hashed files that no longer exist. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Call `respondWith` before the handler returns.
- Ordered rules pick one handler and the first match wins.
- Leave non GET requests alone and let unknown ones fall through.
- Page loads get an app shell or a network try with an offline page.
- Navigation preload overlaps worker boot with the network request.
- The build writes the manifest and each version gets its own precache.
- Keep the list small and store only good replies.
- Keep index.html with the files it names.

The next lesson **Cache API in Practice** opens up the store itself and shows how replies are written and matched and removed.
