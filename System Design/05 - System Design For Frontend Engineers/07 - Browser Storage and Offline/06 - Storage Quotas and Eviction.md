# Storage Quotas and Eviction

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/storage-quotas-and-eviction

A phone has one disk and dozens of sites want a piece of it. Your offline maps share it with a news site's photo cache and the user's own videos. The browser decides how much each site may keep and what to delete when space runs out. That is **storage quotas and eviction**. Most teams meet it the day a user opens the app with no signal and the offline data is gone.

![One quota pool per site and a quota error past it. estimate() reads rounded numbers. Eviction removes whole sites oldest first unless persist() keeps them](../images/storage-quotas-and-eviction/overview.png)

*How much a site gets and when it goes.*

This lesson covers how the disk is shared and how to read `navigator.storage.estimate()`. It shows when the browser deletes a whole site and how `persist()` asks it not to. Then come the design rules. A motorbike expedition company in Leh shows the cost of skipping them and a Node model replays each rule.

---

## 1. Understanding Storage Quotas

These terms come up in every section below.

- **Quota:** The most one site may store. The browser picks it.
- **Storage key:** What a quota belongs to. Usually the origin. In a third party iframe the top level site is added so a widget gets a separate pool on each site.
- **Best effort storage:** The starting mode. The browser may delete it without asking.
- **Persistent storage:** Storage the browser keeps until the user clears it.
- **Eviction:** The browser deleting a site's data to free space.
- **Opaque response:** A `no-cors` response from another origin. The page cannot see its status or body or size.

> 💡 **Think of It Like This**
> 
> Think about the steel almirah in a joint family home. Each person gets one shelf and saris and files and shoe boxes all count against it. A small drawer of fixed size holds keys.
> 
> Ask mother how full your shelf is and she says about half. A sealed gift box counts as a big one because she cannot see inside.
> 
> Before Diwali the almirah overflows. Mother empties the shelf of whoever opened theirs longest ago and the whole shelf goes at once. A shelf with a keep label she agreed to stays. Visiting cousins lose their shelf after a week away. Father bought the almirah and can empty any shelf on any day.
> 
> **The almirah is the disk and each shelf is one site's quota. Saris and files and boxes are IndexedDB and the Cache API and OPFS. The drawer is localStorage. Mother's rough answer is `estimate()` and the sealed box is an opaque response. Emptying the oldest shelf is eviction and the label is `persist()`. The week away is Safari's wipe. Father is the user.**

---

## 2. How the Browser Shares the Disk

Every storage key gets one pool and the big stores all draw from it.

![IndexedDB plus the Cache API plus OPFS share one quota per storage key. localStorage sits outside with its own cap](../images/storage-quotas-and-eviction/pool.png)

*One pool and a small fixed box beside it.*

A 1 GB video in OPFS leaves less room for IndexedDB on the same site. localStorage keeps the fixed cap from **localStorage and sessionStorage Limits**.

Pool sizes are rough and change between releases.

| Browser | Typical Space for One Site | How It Clears Space |
|---|---|---|
| Chromium browsers | A large share of the disk and often more than half | Whole sites on a low disk with the oldest visit first |
| Firefox | About a tenth of the disk up to near 10 GB. Persisted sites get far more | The same rule for best effort sites |
| Safari | Smaller and stricter and it changes often | Low disk eviction plus a wipe after 7 days without a visit |

The quota is a ceiling and not free space. Other apps can fill the disk after you check. Private windows often get a tiny pool that vanishes on close.

---

## 3. Reading the Numbers With estimate()

`navigator.storage.estimate()` returns what this site uses and what it may use. It works on the page and in workers.

```js
const { usage, quota, usageDetails } = await navigator.storage.estimate();
const left = quota - usage;
const percent = Math.round((usage / quota) * 100);

console.log(`${percent}% used and about ${Math.round(left / 1e6)} MB left`);
console.log(usageDetails);
```

| Field | Meaning | Watch Out For |
|---|---|---|
| usage | Bytes held across the pooled stores | Rounded and padded |
| quota | The ceiling chosen for this site | Not the free disk space |
| usageDetails | A split by store | Chromium only |

The numbers are blurred on purpose. Exact usage could reveal whether a private response from another site sits in the cache. An exact quota would expose free disk space and help fingerprint the device.

Opaque responses get the biggest padding because their size must stay secret. Chromium adds about 7 MB to each one in its count. So a 20 KB map tile fetched with `no-cors` can eat 7 MB of quota.

![With no-cors 300 tiles count as about 2,100 MB. With CORS they count as about 6 MB](../images/storage-quotas-and-eviction/opaque.png)

*Same bytes on disk and a very different count.*

Fetch from your own origin or with CORS and each response counts at its real size. **Cache API in Practice** covers storing responses properly.

---

## 4. How Eviction Works

Every site starts as best effort and the browser can take that storage back without asking.

- **Best Effort Storage**: Where every site starts. It can be deleted with no prompt and no event. Your code finds out on the next start.
- **Persistent Storage**: Granted after a persist request succeeds. Eviction skips it and only the user can clear it.

When space runs out the browser deletes sites by last use until it has room.

![The browser picks the site used longest ago and skips persisted ones. Any other site loses all its storage at once until there is room](../images/storage-quotas-and-eviction/eviction.png)

*Oldest first and the whole site at once.*

The browser never deletes half a site. Every pooled store and the service worker go together. So your stores cannot end up out of step after an eviction. An offline app also loses its shell with its data and may not open at all.

The browser is not the only one that deletes.

| Who Deletes | When | Can You Stop It |
|---|---|---|
| The browser | The disk runs low | Yes with persistent storage |
| Safari's 7 day rule | Seven days of browser use with no visit | Yes by installing to the home screen |
| The user | Any time from settings | No |
| A private window | When it closes | No |
| Your own code | When your budget says so | It is your plan |

The Safari rule removes everything a script wrote including IndexedDB and localStorage and the service worker registration. A site added to the home screen counts as an app and keeps its data.

---

## 5. Asking to Stay With persist()

A site can ask to move from best effort to persistent. Ask right after the user shows intent such as tapping Download for offline.

```js
async function keepOfflineData() {
  if (!navigator.storage?.persist) return "unsupported";
  if (await navigator.storage.persisted()) return "kept";
  const granted = await navigator.storage.persist();
  return granted ? "kept" : "best effort";
}

downloadButton.addEventListener("click", async () => {
  await downloadRoutePack("manali-leh");
  showKeepStatus(await keepOfflineData());
});
```

| Browser | How It Decides |
|---|---|
| Chromium | No prompt. Grants quietly for sites that are installed or bookmarked or used a lot or allowed to notify. Otherwise false |
| Firefox | Asks the user with a prompt |
| Safari | Its own rules with no prompt. Home screen apps fare best |

A false answer is normal. Ask again once the user installs the app. A Firefox prompt on a first visit gets a quick no.

| Threat | Does persist() Help |
|---|---|
| Eviction on a low disk | Yes |
| The user clears site data | No |
| Reaching the quota | No. Writes still fail at the ceiling |
| A phone that is simply full | No |
| Safari's weekly wipe | Do not count on it. Install instead |

> **Golden Rule**
> 
> Persistent storage stops the browser from deleting your data. It never stops the user so keep what matters on the server too.

---

## 6. Designing for Storage That Can Vanish

These rules follow for any app that keeps real data on the device.

- **The server owns the truth.** Client storage is a cache. Unsent work goes to the server as soon as there is signal.
- **Check before big downloads.** Compare the size plus a margin with `quota - usage` and offer a smaller pack when it does not fit.
- **Catch quota errors in every store.** Each one reports them its own way.
- **Run your own eviction.** An LRU index and a budget per feature clear old items before the browser steps in.
- **Show the space.** A Downloads screen lists each item with its size and offers Remove and Clear all.
- **Recover on start.** Check that expected data exists and fetch what is missing.

| Store | How a Quota Error Arrives |
|---|---|
| localStorage | `setItem` throws at once |
| IndexedDB | The transaction aborts with QuotaExceededError in `tx.error`. Sometimes only at commit |
| Cache API | `cache.put` or `cache.add` rejects |
| OPFS | A writable stream rejects and a sync handle write throws |

**IndexedDB Design and Transactions** showed why that error can wait until commit. One helper keeps the checks together.

```js
const isQuotaError = (err) => err?.name === "QuotaExceededError";

async function saveOffline(item, writeToStore) {
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      await writeToStore();
      await library.record(item);
      return true;
    } catch (err) {
      if (!isQuotaError(err)) throw err;
      const freed = await library.evictOldest(item.feature, item.bytes);
      if (freed === 0) break;
    }
  }
  showSpaceMessage(item);
  return false;
}
```

The `library` is your own IndexedDB index. Each row holds an item's key and feature and size and last opened time and a pinned flag.

![Unpinned packs opened longest ago are removed until the new pack fits the budget. With nothing left to remove the app refuses](../images/storage-quotas-and-eviction/budget.png)

*The app clears its own old packs first.*

Show sizes from this index and not from `estimate()` because the browser's numbers are padded. Which responses deserve a place at all is the job of **Caching Strategies**.

Startup needs a check too. An eviction takes your index with the data so an empty index can mean a wipe. Your own delete can crash halfway and leave index and files out of step.

```js
async function checkOfflineOnStart() {
  const rows = await library.all();
  if (rows.length === 0) {
    const saved = await api.getMyDownloads().catch(() => []);
    if (saved.length) return offerRestore(saved);
  }
  for (const row of rows) {
    if (!(await library.hasData(row))) await library.markMissing(row);
  }
}
```

Keeping each user's download list on the server makes that restore offer possible.

> **Golden Rule**
> 
> Design every offline feature as if the browser will delete it tonight. Then a wipe costs one download and never the user's work.

---

## 7. A Real Story: The Route Pack That Was Gone at Sarchu

Leh in Ladakh sits at about 3,500 metres. Every summer thousands of riders come up the Manali highway on motorbikes through long stretches with no signal.

A motorbike expedition company in Leh runs group rides on that road. Founder Stanzin Dorjay gave riders a web app with offline route packs of maps and fuel stops and permit copies. The Manali to Leh pack was about 700 MB.

Midway through the first season road captain Rigzin Namgyal kept hearing one complaint at Sarchu. Riders opened the app and got the browser's offline page. iPhone riders had downloaded the pack in Safari nine days earlier and never returned. Android riders had filled their phones with ride videos and Chrome had evicted the site.

Frontend developer Tsering Angmo found a third bug. Map tiles came from another origin with `no-cors`. Each 25 KB tile counted as about 7 MB so a pack of 4,000 tiles counted as 28 GB. Downloads hit QuotaExceededError halfway and the code swallowed it and showed Ready offline.

> 💡 **Step by Step**
> 
> - Tiles moved to the company's own origin and counted at their real size.
> - The app compared the pack size plus 20% with `estimate()` and offered a lighter pack when space was short.
> - Every write caught quota errors and Ready offline appeared only after a file check.
> - The ride checklist asked riders to add the app to the home screen. After a download the app called `persist()` and showed the answer.
> - A Downloads screen showed each pack with its size. Finished routes left first to stay inside 1.5 GB.
> - An SMS the night before asked riders to open the app on hotel WiFi in Manali and tap Check my packs. That filled any gaps and reset the Safari count.

![Six problems from the first season and their fixes in the second](../images/storage-quotas-and-eviction/story.png)

*Same road and same phones with a plan for every loss.*

The next season none of the company's 400 riders reached Sarchu with an empty app.

---

## 8. Model a Shared Disk in JavaScript

Node has no browser storage so this demo models a disk shared by several sites with a fake clock. It shows the rules and not real browser numbers. You need Node.js 18 or newer and no packages.

```js
const DAY = 24 * 3600000;
const START = Date.UTC(2026, 5, 1, 4, 30, 0);
const MB = 1000;
const OPAQUE_PAD = 7 * MB;
const LOCAL_CAP = 5 * MB;
const STORES = ["indexedDB", "cache", "opfs"];
const APP = "routes.example";

const count = (n) => n.toLocaleString("en-US");
const mb = (kb) => (kb > 0 && kb < MB ? `${kb} KB` : `${count(Math.round(kb / 100) / 10)} MB`);
const say = (text) => console.log(`  ${text}`);

class FakeQuotaError extends Error {
  constructor(message) {
    super(message);
    this.name = "QuotaExceededError";
  }
}

function createClock(start) {
  let now = start;
  return { now: () => now, goTo: (day) => (now = start + day * DAY) };
}

class Site {
  constructor(name) {
    this.name = name;
    this.stores = { indexedDB: new Map(), cache: new Map(), opfs: new Map() };
    this.local = new Map();
    this.persisted = false;
    this.installed = false;
    this.lastUsed = 0;
  }
  entries() {
    return STORES.flatMap((store) => [...this.stores[store].values()]);
  }
  realBytes() {
    return this.entries().reduce((total, e) => total + e.size, 0);
  }
  countedBytes() {
    return this.entries().reduce((total, e) => total + e.size + (e.opaque ? OPAQUE_PAD : 0), 0);
  }
  usedStores() {
    return STORES.filter((store) => this.stores[store].size > 0);
  }
  wipe() {
    for (const store of STORES) this.stores[store].clear();
    this.local.clear();
  }
}

class Browser {
  constructor({ disk, otherFiles, clock, share = 0.6, lowDisk = 1000 * MB, sevenDayRule = false }) {
    Object.assign(this, { disk, otherFiles, clock, share, lowDisk, sevenDayRule });
    this.sites = new Map();
  }
  site(name) {
    if (!this.sites.has(name)) this.sites.set(name, new Site(name));
    return this.sites.get(name);
  }
  free() {
    let used = this.otherFiles;
    for (const site of this.sites.values()) used += site.countedBytes();
    return this.disk - used;
  }
  quota(site) {
    return Math.min(this.share * this.disk, site.countedBytes() + this.free());
  }
  open(name) {
    const site = this.site(name);
    site.lastUsed = this.clock.now();
    return site;
  }
  write(name, store, key, size, opaque = false) {
    const site = this.open(name);
    const old = site.stores[store].get(key);
    const oldCounted = old ? old.size + (old.opaque ? OPAQUE_PAD : 0) : 0;
    const added = size + (opaque ? OPAQUE_PAD : 0) - oldCounted;
    if (added > this.quota(site) - site.countedBytes()) throw new FakeQuotaError(`${name} ${store} ${key}`);
    site.stores[store].set(key, { size, opaque });
  }
  remove(name, store, key) {
    this.site(name).stores[store].delete(key);
  }
  setLocal(name, key, size) {
    const site = this.open(name);
    let used = 0;
    for (const [k, v] of site.local) if (k !== key) used += v;
    if (used + size > LOCAL_CAP) throw new FakeQuotaError(`${name} localStorage ${key}`);
    site.local.set(key, size);
  }
  estimate(name) {
    const site = this.site(name);
    const usage = Math.ceil(site.countedBytes() / (10 * MB)) * 10 * MB;
    const quota = Math.floor(this.quota(site) / (100 * MB)) * 100 * MB;
    return { usage, quota };
  }
  install(name) {
    this.site(name).installed = true;
  }
  persist(name) {
    const site = this.site(name);
    if (site.installed) site.persisted = true;
    return site.persisted;
  }
  addOtherFiles(size) {
    this.otherFiles += size;
    const evicted = [];
    while (this.free() < this.lowDisk) {
      const victim = [...this.sites.values()]
        .filter((s) => !s.persisted && s.countedBytes() > 0)
        .sort((a, b) => a.lastUsed - b.lastUsed)[0];
      if (!victim) break;
      evicted.push({ name: victim.name, stores: victim.usedStores(), size: victim.countedBytes() });
      victim.wipe();
    }
    return evicted;
  }
  endOfDay() {
    const wiped = [];
    if (!this.sevenDayRule) return wiped;
    for (const site of this.sites.values()) {
      if (site.installed || site.countedBytes() === 0) continue;
      if (this.clock.now() - site.lastUsed >= 7 * DAY) {
        wiped.push(site.name);
        site.wipe();
      }
    }
    return wiped;
  }
}

class OfflineLibrary {
  constructor(browser, site, budgets, clock) {
    Object.assign(this, { browser, site, budgets, clock });
    this.items = new Map();
  }
  used(feature) {
    let total = 0;
    for (const item of this.items.values()) if (item.feature === feature) total += item.size;
    return total;
  }
  open(key) {
    this.items.get(key).lastUsed = this.clock.now();
  }
  pin(key) {
    this.items.get(key).pinned = true;
  }
  add(key, feature, size) {
    const budget = this.budgets[feature];
    if (size > budget) return `refused before download, bigger than the ${mb(budget)} ${feature} budget`;
    const removed = [];
    while (this.used(feature) + size > budget) {
      const victim = [...this.items.values()]
        .filter((item) => item.feature === feature && !item.pinned)
        .sort((a, b) => a.lastUsed - b.lastUsed)[0];
      if (!victim) return `refused, pinned items fill the ${feature} budget`;
      this.browser.remove(this.site, "opfs", victim.key);
      this.items.delete(victim.key);
      removed.push(victim.key);
    }
    try {
      this.browser.write(this.site, "opfs", key, size);
    } catch (err) {
      if (err.name === "QuotaExceededError") return "quota error, shown to the rider";
      throw err;
    }
    this.items.set(key, { key, feature, size, lastUsed: this.clock.now(), pinned: false });
    return removed.length ? `saved after removing ${removed.join(" and ")}` : "saved";
  }
}

function onePool() {
  console.log("Part 1: one quota for the whole site");
  const clock = createClock(START);
  const browser = new Browser({ disk: 10000 * MB, otherFiles: 4321 * MB, clock });
  browser.write(APP, "indexedDB", "trip", 40 * MB);
  browser.write(APP, "cache", "app shell", 25 * MB);
  browser.write(APP, "opfs", "map pack", 60 * MB);
  const site = browser.site(APP);
  say(`IndexedDB 40 MB + Cache API 25 MB + OPFS 60 MB = ${mb(site.realBytes())} in one pool`);
  const est = browser.estimate(APP);
  say(`estimate() says usage ${mb(est.usage)} and quota ${mb(est.quota)}`);
  say(`the exact numbers are ${mb(site.countedBytes())} and ${mb(browser.quota(site))}`);
  browser.setLocal(APP, "settings", 2 * MB);
  say("localStorage holds 2 MB under its own small cap");
  try {
    browser.setLocal(APP, "rider list", 4 * MB);
  } catch (err) {
    say(`4 MB more in localStorage throws ${err.name}`);
  }
  say(`while the shared pool still has ${mb(browser.quota(site) - site.countedBytes())} of room`);
}

function opaque() {
  console.log("\nPart 2: opaque responses count far more than they weigh");
  const clock = createClock(START);
  const browser = new Browser({ disk: 10000 * MB, otherFiles: 3000 * MB, clock });
  const site = browser.site(APP);
  browser.write(APP, "cache", "app shell", 25 * MB);
  for (let i = 0; i < 300; i++) browser.write(APP, "cache", `tile ${i}`, 20, true);
  say(`300 tiles of 20 KB fetched with no-cors: real ${mb(site.realBytes())} and estimate() ${mb(browser.estimate(APP).usage)}`);
  for (let i = 0; i < 300; i++) browser.write(APP, "cache", `tile ${i}`, 20, false);
  say(`the same tiles fetched with CORS: real ${mb(site.realBytes())} and estimate() ${mb(browser.estimate(APP).usage)}`);
}

function checkFirst() {
  console.log("\nPart 3: check estimate() before a big download");
  const clock = createClock(START);
  const browser = new Browser({ disk: 10000 * MB, otherFiles: 4321 * MB, clock });
  browser.write(APP, "indexedDB", "trip", 40 * MB);
  browser.write(APP, "cache", "app shell", 25 * MB);
  browser.write(APP, "opfs", "map pack", 60 * MB);
  const need = 6500 * MB;
  const { usage, quota } = browser.estimate(APP);
  const room = quota - usage;
  say(`all Ladakh routes need ${mb(need)} and estimate() leaves about ${mb(room)}`);
  say(room > need * 1.1 ? "start the download" : "too big, so offer the 700 MB Manali to Leh pack");
  let written = 0;
  let part = 0;
  try {
    for (part = 1; part <= 13; part++) {
      browser.write(APP, "opfs", `all routes ${part}`, 500 * MB);
      written += 500 * MB;
    }
  } catch (err) {
    say(`a download that skipped the check threw ${err.name} on part ${part} after ${mb(written)}`);
  }
  for (let i = 1; i < part; i++) browser.remove(APP, "opfs", `all routes ${i}`);
  say(`it removed ${part - 1} half written parts and usage is back to ${mb(browser.estimate(APP).usage)}`);
  browser.write(APP, "opfs", "manali to leh", 700 * MB);
  say(`the 700 MB pack saved and usage is ${mb(browser.estimate(APP).usage)}`);
}

function crowdedPhone(persistRoutes) {
  const clock = createClock(START);
  const browser = new Browser({ disk: 10000 * MB, otherFiles: 4000 * MB, clock });
  browser.install("notes.example");
  browser.write("notes.example", "indexedDB", "notes", 400 * MB);
  browser.persist("notes.example");
  clock.goTo(2);
  browser.write("news.example", "indexedDB", "articles", 300 * MB);
  browser.write("news.example", "cache", "photos", 600 * MB);
  clock.goTo(5);
  browser.write("shop.example", "cache", "catalogue", 300 * MB);
  clock.goTo(9);
  browser.write(APP, "indexedDB", "trip", 200 * MB);
  browser.write(APP, "cache", "app shell", 100 * MB);
  browser.write(APP, "opfs", "manali to leh", 1500 * MB);
  if (persistRoutes) browser.install(APP);
  say(`${APP} asks persist() and gets ${browser.persist(APP)}`);
  clock.goTo(10);
  for (const videos of [2000 * MB, 1200 * MB]) {
    const evicted = browser.addOtherFiles(videos);
    const freed = evicted.reduce((total, e) => total + e.size, 0);
    say(`rider records ${mb(videos)} of video and free space falls to ${mb(browser.free() - freed)}`);
    for (const e of evicted) say(`  browser evicts ${e.name} whole: ${e.stores.join(" and ")} with ${mb(e.size)}`);
  }
  const left = [...browser.sites.values()].filter((s) => s.countedBytes() > 0).map((s) => `${s.name}${s.persisted ? " (persisted)" : ""}`);
  say(`still on the phone: ${left.join(" and ")}`);
  say(`free space: ${mb(browser.free())}`);
  return browser;
}

function lowDisk() {
  console.log("\nPart 4: low disk evicts whole sites, least recently used first");
  console.log(" Run A: the route app in a browser tab");
  crowdedPhone(false);
  console.log(" Run B: the route app installed to the home screen");
  const browser = crowdedPhone(true);
  try {
    browser.write(APP, "opfs", "leh to nubra", 700 * MB);
  } catch (err) {
    say(`a new 700 MB pack still throws ${err.name} because the disk is full`);
  }
}

function sevenDays() {
  console.log("\nPart 5: seven days of Safari use with no visit");
  for (const installed of [false, true]) {
    const clock = createClock(START);
    const browser = new Browser({ disk: 10000 * MB, otherFiles: 4000 * MB, clock, sevenDayRule: true });
    if (installed) browser.install(APP);
    browser.write(APP, "opfs", "manali to leh", 700 * MB);
    browser.write(APP, "indexedDB", "trip", 2 * MB);
    let wipedOn = null;
    for (let day = 1; day <= 9; day++) {
      clock.goTo(day);
      browser.open("news.example");
      if (browser.endOfDay().includes(APP)) wipedOn = day;
    }
    const where = installed ? "home screen app" : "Safari tab";
    const fate = wipedOn ? `wiped at the end of day ${wipedOn}` : "never wiped";
    say(`${where}: ${fate}. At Sarchu on day 9 it holds ${mb(browser.site(APP).realBytes())}`);
  }
}

function appBudget() {
  console.log("\nPart 6: the app clears its own old packs first");
  const clock = createClock(START);
  const browser = new Browser({ disk: 10000 * MB, otherFiles: 4000 * MB, clock });
  const library = new OfflineLibrary(browser, APP, { maps: 1200 * MB, guides: 100 * MB }, clock);
  const step = (day, text) => {
    clock.goTo(day);
    say(`day ${day} ${text}`);
  };
  step(1, `first aid guide 30 MB: ${library.add("first aid guide", "guides", 30 * MB)}`);
  library.pin("first aid guide");
  step(1, `manali to leh 700 MB: ${library.add("manali to leh", "maps", 700 * MB)}`);
  clock.goTo(2);
  library.open("manali to leh");
  step(3, `leh to nubra 400 MB: ${library.add("leh to nubra", "maps", 400 * MB)}`);
  clock.goTo(4);
  library.open("leh to nubra");
  step(5, `leh to pangong 450 MB: ${library.add("leh to pangong", "maps", 450 * MB)}`);
  library.pin("leh to pangong");
  step(6, `leh to tso moriri 500 MB: ${library.add("leh to tso moriri", "maps", 500 * MB)}`);
  step(7, `spiti loop 1,300 MB: ${library.add("spiti loop", "maps", 1300 * MB)}`);
  const maps = library.used("maps");
  const guides = library.used("guides");
  say(`Downloads screen: maps ${mb(maps)} of 1,200 MB and guides ${mb(guides)} of 100 MB`);
  say(`Clear all button would free ${mb(maps + guides)} and estimate() shows ${mb(browser.estimate(APP).usage)}`);
  say(`browser evictions needed: ${browser.addOtherFiles(0).length}`);
}

onePool();
opaque();
checkFirst();
lowDisk();
sevenDays();
appBudget();
```

Save it as quota_model.mjs and run `node quota_model.mjs` in a terminal.

```plaintext
Part 1: one quota for the whole site
  IndexedDB 40 MB + Cache API 25 MB + OPFS 60 MB = 125 MB in one pool
  estimate() says usage 130 MB and quota 5,600 MB
  the exact numbers are 125 MB and 5,679 MB
  localStorage holds 2 MB under its own small cap
  4 MB more in localStorage throws QuotaExceededError
  while the shared pool still has 5,554 MB of room

Part 2: opaque responses count far more than they weigh
  300 tiles of 20 KB fetched with no-cors: real 31 MB and estimate() 2,140 MB
  the same tiles fetched with CORS: real 31 MB and estimate() 40 MB

Part 3: check estimate() before a big download
  all Ladakh routes need 6,500 MB and estimate() leaves about 5,470 MB
  too big, so offer the 700 MB Manali to Leh pack
  a download that skipped the check threw QuotaExceededError on part 12 after 5,500 MB
  it removed 11 half written parts and usage is back to 130 MB
  the 700 MB pack saved and usage is 830 MB

Part 4: low disk evicts whole sites, least recently used first
 Run A: the route app in a browser tab
  routes.example asks persist() and gets false
  rider records 2,000 MB of video and free space falls to 600 MB
    browser evicts news.example whole: indexedDB and cache with 900 MB
  rider records 1,200 MB of video and free space falls to 300 MB
    browser evicts shop.example whole: cache with 300 MB
    browser evicts routes.example whole: indexedDB and cache and opfs with 1,800 MB
  still on the phone: notes.example (persisted)
  free space: 2,400 MB
 Run B: the route app installed to the home screen
  routes.example asks persist() and gets true
  rider records 2,000 MB of video and free space falls to 600 MB
    browser evicts news.example whole: indexedDB and cache with 900 MB
  rider records 1,200 MB of video and free space falls to 300 MB
    browser evicts shop.example whole: cache with 300 MB
  still on the phone: notes.example (persisted) and routes.example (persisted)
  free space: 600 MB
  a new 700 MB pack still throws QuotaExceededError because the disk is full

Part 5: seven days of Safari use with no visit
  Safari tab: wiped at the end of day 7. At Sarchu on day 9 it holds 0 MB
  home screen app: never wiped. At Sarchu on day 9 it holds 702 MB

Part 6: the app clears its own old packs first
  day 1 first aid guide 30 MB: saved
  day 1 manali to leh 700 MB: saved
  day 3 leh to nubra 400 MB: saved
  day 5 leh to pangong 450 MB: saved after removing manali to leh
  day 6 leh to tso moriri 500 MB: saved after removing leh to nubra
  day 7 spiti loop 1,300 MB: refused before download, bigger than the 1,200 MB maps budget
  Downloads screen: maps 950 MB of 1,200 MB and guides 30 MB of 100 MB
  Clear all button would free 980 MB and estimate() shows 980 MB
  browser evictions needed: 0
```

Here is what each part of the code does.

1. **Site.** Three pooled stores and a separate localStorage map. It counts real and padded bytes.
2. **Browser.** The quota is 60% of the disk or the free space if smaller. It rounds `estimate()` and throws past the ceiling.
3. **addOtherFiles.** Adds videos and evicts best effort sites oldest first.
4. **endOfDay.** The weekly wipe for sites that are not installed.
5. **OfflineLibrary.** The app's LRU index with budgets and pins.

In Part 4 Run A the route app goes whole while the older persisted notes app survives. Run B keeps the route app but a new pack still fails on the full disk. In Part 6 the app clears its own packs and the browser evicts nothing.

Try deleting the line that persists notes.example. It becomes the first site to go.

---

## 9. Common Mistakes

Each of these works on a developer laptop with a big empty disk.

- Treating offline data as permanent and never checking it on start.
- Caching third party responses with `no-cors` in bulk.
- Showing Ready offline before every file is confirmed.
- Swallowing QuotaExceededError or catching it in one store only.
- Asking for `persist()` on the first page load.
- Showing `estimate()` numbers to users as exact sizes.
- Keeping the only copy of user work in the browser.

---

## 10. Interview Questions

These questions check whether you can plan for storage that disappears.

| Question | Short Answer |
|---|---|
| What shares one quota? | Every pooled store for one storage key. localStorage has its own small cap. |
| Why is estimate() not exact? | Exact numbers could leak cross site details and free disk space. |
| Why can a tiny opaque response use megabytes? | Its size is hidden so the browser pads it. Chromium adds about 7 MB. |
| What goes when the disk is low? | Whole best effort sites with the oldest visit first. |
| What does persist() protect against? | Eviction under storage pressure. Not the user and not a full disk. |
| How do you keep data on iOS Safari past a week? | Have the user add the site to the home screen. |
| Where should Downloads screen sizes come from? | Your own index because estimate() is padded. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- One quota per storage key covers IndexedDB and the Cache API and OPFS but not localStorage.
- Quotas are a share of the disk and differ by browser.
- `estimate()` is rounded and padded and opaque responses count as megabytes.
- A low disk evicts whole sites oldest first unless they are persisted.
- Safari wipes script written data after 7 days with no visit unless the site is installed.
- `persist()` stops eviction but never stops the user.
- Check space first and catch quota errors and run your own LRU budget.
- Show sizes to users and recover on start.

The next lesson **Service Worker Lifecycle** follows the script that serves your app offline from install until a new version takes over.
