# Background Sync

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/background-sync

A user taps Send on one bar of signal. The spinner turns for ten seconds so they close the tab and pocket the phone. That request dies with the page and nobody is told. A retry loop cannot help because the loop lived in the page too. **Background Sync** moves the job to the service worker so the browser finishes it when the connection returns even after the page is gone.

![An item is saved and a tag is registered. After the tab closes and the signal returns the worker sends it](../images/background-sync/overview.png)

*The page writes the job down. The worker finishes it later.*

This lesson covers the one off API with its page and worker code. Then come Periodic Background Sync and Background Fetch and an honest look at browser support. A meter reading contractor in Rewa shows why each rule exists and a Node model replays them.

---

## 1. Understanding Background Sync

Learn these terms first.

- **Background Sync:** A browser API that fires a `sync` event in the worker once a connection exists.
- **Sync tag:** A short name for a job such as `outbox`. It names work and not one message.
- **Backoff:** The growing wait between retries. The browser picks it.
- **lastChance:** A flag on the event that turns true on the final attempt.
- **Periodic Background Sync:** A repeating wake up for quiet refreshes.
- **Background Fetch:** A large download run by the browser with visible progress.

> 💡 **Think of It Like This**
> 
> Think about the cheque drop box in an ATM lounge after the bank has closed. You fill in the slip and drop the cheque and walk away.
> 
> A clerk empties the box when the branch opens. The bank picks that moment and ten cheques still mean one trip to the box. If clearing fails the bank presents the cheque again later. After the last attempt it comes back with a memo. A stale cheque never clears however often it is presented so only you can fix it. The cheque number stops one cheque being credited twice.
> 
> **The box is IndexedDB and the clerk is the worker. One trip for ten cheques is a merged tag. The memo is `lastChance` at work. The stale cheque is an expired login and the cheque number is the idempotency key.**

---

## 2. Why a Normal Send Is Not Enough

Everything a page starts belongs to that page.

| What You Try | Why It Falls Short |
|---|---|
| `fetch` with a retry loop | Closing the tab cancels the fetch and ends the loop |
| `setTimeout` for later | Timers die with the page |
| `keepalive` or `sendBeacon` | The request can outlive the page but it never waits for a connection |
| A Please keep this tab open message | Phones kill background tabs anyway |

So two things must outlive the page. The data needs a durable home and the code needs to run with no tab. IndexedDB gives the first and the service worker gives the second. **IndexedDB Design and Transactions** covered the store. **Service Worker Lifecycle** covered why a worker wakes only for events.

---

## 3. The Page Saves First and Registers Second

Order matters here. Write the item down first so nothing after the tap can lose it.

```js
const openDb = () => new Promise((resolve, reject) => {
  const request = indexedDB.open("meterbook", 1);
  request.onupgradeneeded = () => request.result.createObjectStore("outbox", { keyPath: "key" });
  request.onsuccess = () => resolve(request.result);
  request.onerror = () => reject(request.error);
});

const inStore = async (mode, work) => {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const request = work(db.transaction("outbox", mode).objectStore("outbox"));
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
};

export const outbox = {
  save: (item) => inStore("readwrite", (store) => store.put(item)),
  remove: (key) => inStore("readwrite", (store) => store.delete(key)),
  all: () => inStore("readonly", (store) => store.getAll()),
};
```

The page and the worker share this file through a bundler or a module worker. It stays tiny on purpose. **Queueing Actions While Offline** gives the full queue design with ordering and conflicts.

```js
const sendReading = async (reading) => {
  const item = { key: crypto.randomUUID(), reading, status: "pending" };
  await outbox.save(item);
  showRow(item.key, "Sending");

  const registration = await navigator.serviceWorker.ready;
  await registration.sync.register("outbox");
};
```

`register` resolves when the browser has recorded the job and not when anything is sent. A good signal needs no separate path because the event then fires almost at once. Section 7 adds the feature check.

---

## 4. The Worker Finishes the Job

The browser wakes the worker when it sees a connection and no tab needs to exist. On Android the system can even start the browser. On a laptop the browser usually has to be running. The sender below lives in a shared file because the fallback reuses it.

```js
const channel = new BroadcastChannel("outbox");
const tell = (key, status) => channel.postMessage({ key, status });

const post = async (item) => {
  const res = await fetch("/api/readings", {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json", "Idempotency-Key": item.key },
    body: JSON.stringify(item.reading),
    signal: AbortSignal.timeout(15000),
  });
  if (res.status >= 500) throw new Error(`Server said ${res.status}`);
  return res.status;
};

const mark = async (item, status) => {
  await outbox.save({ ...item, status });
  tell(item.key, status);
};

export const sendAll = async (lastChance = false) => {
  const items = await outbox.all();
  for (const item of items.filter((row) => row.status === "pending")) {
    try {
      const status = await post(item);
      if (status < 300) {
        await outbox.remove(item.key);
        tell(item.key, "sent");
      } else {
        await mark(item, status === 401 ? "login" : "failed");
      }
    } catch (error) {
      if (!lastChance) throw error;
      await mark(item, "failed");
    }
  }
};
```

A failed send throws and stops the loop. Items already sent stay removed so the next attempt only does what is left.

```js
self.addEventListener("sync", (event) => {
  if (event.tag === "outbox") event.waitUntil(sendAll(event.lastChance));
});
```

`event.waitUntil` keeps the job open and its promise reports the result. Leave it out and the event ends at once as a success so a failed send never retries.

| What Happens | What the Browser Does |
|---|---|
| The promise resolves | Removes the job |
| The promise rejects with tries left | Waits and fires the event again |
| The promise rejects on the final attempt | Removes the job. Nothing fires until a new register |
| The browser stops the worker | Treats it as a rejection |

![Two tries reject with a growing wait between them. On the final try lastChance is true and the worker marks the item failed](../images/background-sync/retries.png)

*The browser owns the waits and the count.*

The spec leaves the delay and the number of tries to the browser. Chrome has given about three tries over roughly twenty minutes but that can change.

That is why `lastChance` exists. After a final rejection no event will pick the item up so it would sit on Sending forever. On that attempt the worker stops throwing and marks the item for the user. Keep this cheap because the spec lets a browser give the final attempt less time.

Tags merge too. Many registers with one tag leave one job and fire one event.

![Three registers with one tag become one job and one event and the worker sends all three](../images/background-sync/merge.png)

*A tag names the job. The store holds the items.*

So use one tag for the whole outbox and let the worker read the store. A register that lands while the event is running makes the browser fire once more afterwards. A reading saved mid run is never stranded.

---

## 5. Periodic Background Sync

One off sync finishes a job. Periodic sync repeats a quiet refresh so content is ready before the user opens the app. The register call sits in the page and the listener in the worker.

```js
const refreshDaily = async () => {
  const registration = await navigator.serviceWorker.ready;
  if (!("periodicSync" in registration)) return;

  const { state } = await navigator.permissions.query({ name: "periodic-background-sync" });
  if (state !== "granted") return;

  await registration.periodicSync.register("round", { minInterval: 24 * 60 * 60 * 1000 });
};

self.addEventListener("periodicsync", (event) => {
  if (event.tag !== "round") return;
  event.waitUntil(caches.open("round").then((cache) => cache.add("/api/round/tomorrow")));
});
```

- **minInterval is a floor.** It means no sooner than this and never promises a schedule.
- **The browser decides.** In Chrome the site engagement score sets whether and how often events fire. A site nobody opens gets few or none.
- **It needs an install.** Chrome grants the permission only to an installed app and shows no prompt. So check the state and move on quietly.
- **Refreshes only.** Never use it for the user's writes or for anything with a deadline.

---

## 6. Background Fetch

A sync event gets minutes at most and a 180 MB map pack will not fit. Background Fetch hands the whole download to the browser.

```js
const registration = await navigator.serviceWorker.ready;
await registration.backgroundFetch.fetch("map", ["/packs/area-map.bin"], {
  title: "Area map",
  downloadTotal: 180 * 1024 * 1024,
});

self.addEventListener("backgroundfetchsuccess", (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open("packs");
    const records = await event.registration.matchAll();
    for (const record of records) await cache.put(record.request, await record.responseReady);
    await event.updateUI({ title: "Map ready" });
  })());
});
```

The download keeps going after the tab closes and no worker stays awake for it. The browser shows the progress and the user can cancel. It pauses when the signal drops. The worker wakes only at the end with `backgroundfetchsuccess` or `backgroundfetchfail`. Use it for big files a user asked for and never for small JSON.

---

## 7. Browser Support and the Fallback

These APIs work in Chromium based browsers such as Chrome and Edge. At the time of writing Safari and Firefox do not offer them. This keeps changing so check current docs before you promise a feature.

| Question | Background Sync | Periodic Background Sync | Background Fetch |
|---|---|---|---|
| What it does | Finishes one job later | Refreshes content on a repeat | Downloads large files with the tab closed |
| Trigger | `sync.register` then a connection | `minInterval` passing | `backgroundFetch.fetch` |
| Who decides timing | The browser soon after the signal returns | The browser from site engagement | It starts at once and the user can cancel |
| Support | Chromium based browsers | Chromium based browsers with an installed app | Chromium based browsers |
| A good use | Sending a form or a message | Tomorrow's list or headlines | A map pack or a video |

iPhone users are real users so every app needs a fallback. Detect the feature first. If it is missing or refused the page does the sending. The store and sender stay the same and only the wake up changes.

![With the sync API the app registers the tag. Without it the page sends on the online event or next app open](../images/background-sync/fallback.png)

*Two ways to wake one sender.*

```js
const sendFromPage = () => sendAll().catch(() => showBanner("Will send when the signal returns"));

const wakeSender = async () => {
  const registration = await navigator.serviceWorker.ready;
  if ("sync" in registration) {
    try {
      await registration.sync.register("outbox");
      return;
    } catch {
      showBanner("Background sending is off for this site");
    }
  }
  await sendFromPage();
};

window.addEventListener("online", sendFromPage);
sendFromPage();
```

The `try` block matters because a user can switch background sync off in site settings. The last two lines run in every browser and also rescue items left behind by a stopped job. **Detecting Online and Offline State** covers how far that event can be trusted.

With every tab closed nothing runs on this path so the row should say Will send when you open the app.

---

## 8. Design Rules for Synced Work

The API is small. These rules decide whether it holds up.

- **Safe to repeat.** A worker can stop after the server saved and before the store delete so the item goes out again. Make the idempotency key at tap time and reuse it on every attempt. **Request Deduplication, Cancellation and Retry** covered that key.
- **Short handler.** The browser can stop the worker at any moment. Limit each fetch and delete each item as it lands so a stopped run loses no progress.
- **Tell the truth on screen.** Never show Sent at the tap.

| Status in the Store | The Row Shows | What Happens Next |
|---|---|---|
| `pending` | Sending | The browser keeps trying |
| Item removed | Sent | Nothing |
| `failed` | Not sent with a Try again button | A tap registers again |
| `login` | Log in to send | Login registers again |

The worker reports back with the channel it already opened. The page only has to listen.

```js
new BroadcastChannel("outbox").onmessage = ({ data }) => updateRow(data.key, data.status);
```

A `postMessage` to tabs from `clients.matchAll` works too. Either way it is only a nudge. With no tab open it goes nowhere so the page rebuilds its rows from the store on every open.

Logins need their own plan because a sync can run hours after the tap.

![A 401 tries one silent refresh and then resends or marks the item](../images/background-sync/token.png)

*A retry cannot fix a dead login.*

Rejecting on a 401 only burns tries. An access token in page memory does not exist in the worker so prefer an HttpOnly cookie with `credentials: "include"` and never write a token into the item. If a refresh cookie exists try one silent refresh first. Otherwise mark the item and resolve. After login the page registers again and the same key goes out.

> **Golden Rule**
> 
> Write it down first and make it safe to repeat. Then the browser can stop or retry whenever it likes and the user loses nothing.

---

## 9. A Real Story: The Readings That Never Left the Village

Rewa sits on the Vindhya plateau in Madhya Pradesh and many villages around it get one bar of data on a good day. A contractor there reads electricity meters for the power company and pays its 60 readers for each accepted reading.

Owner Rajmani Baghel moved the readers from paper to a web app on cheap Android phones and Anamika Gautam built the frontend. Reader Shivkumar Bagri walked the lanes near Sirmour typing a number at each door. He tapped Send and saw a spinner. With 200 homes to finish he closed the tab to save battery and moved on. When he doubted a send he tapped twice.

About 1 reading in 12 never arrived. Those homes got estimated bills and Shivkumar lost pay. Some homes got two readings.

> 💡 **Step by Step**
> 
> - Anamika saved each reading to IndexedDB as the first step.
> - One `outbox` tag covered the whole round.
> - Every reading got a key so a second tap or a stopped worker added no extra row.
> - Evening sends had been failing silently at the 8 hour session limit. A 401 now marked the row Log in to send.
> - Installed apps refreshed the next day's round overnight and supervisors pulled the area map with Background Fetch.
> - The few iPhone readers got the fallback and a clear line on the row.

![Five areas compared before and after the fix](../images/background-sync/story.png)

*Same phones and villages with far fewer lost readings.*

Lost readings fell from about 1 in 12 to almost none and any left behind had a marked row.

---

## 10. Model the Rules in JavaScript

Node has no sync APIs. This demo is a tiny model with a fake clock and network and a store of pending items and a fake browser scheduler. It models the rules and is not the real browser API. It needs Node.js 18 or newer.

```js
const RETRY_WAITS = [5, 15];
const MAX_TRIES = RETRY_WAITS.length + 1;

let minute = 0;
let timers = [];
let timerCount = 0;
let muted = false;

const time = () => `${String(Math.floor(minute / 60)).padStart(2, "0")}:${String(minute % 60).padStart(2, "0")}`;
const say = (text) => {
  if (!muted) console.log(`${time()}  ${text}`);
};

const part = (title, hour) => {
  minute = hour * 60;
  timers = [];
  console.log(`\n${title}`);
};

const at = (when, job) => {
  timerCount += 1;
  timers.push({ when, job, id: timerCount });
  timers.sort((a, b) => a.when - b.when || a.id - b.id);
};

const pass = (minutes) => {
  const end = minute + minutes;
  while (timers.length && timers[0].when <= end) {
    const next = timers.shift();
    minute = next.when;
    next.job();
  }
  minute = end;
};

const createWorld = ({ hasSync = true, usesKey = true } = {}) => ({
  hasSync,
  usesKey,
  network: "up",
  tabOpen: true,
  loggedIn: true,
  outbox: new Map(),
  serverRows: [],
  serverKeys: new Set(),
  jobs: new Map(),
  syncEvents: 0,
  taps: 0,
  stopWorkerAfterSave: false,
  afterPost: null,
});

const postReading = (world, item) => {
  if (world.network !== "up") throw new Error("no reply from the server");
  if (!world.loggedIn) return 401;
  if (world.usesKey && world.serverKeys.has(item.key)) {
    say(`server: ${item.key} seen before so nothing new is saved`);
    return 200;
  }
  world.serverKeys.add(item.key);
  world.serverRows.push(item.reading);
  say(`server: saved ${item.reading}`);
  return 200;
};

const tellPage = (world, item, label) => {
  if (world.tabOpen) say(`page: ${item.reading} shows ${label}`);
};

const sendAll = (world, lastChance) => {
  const pending = [...world.outbox.values()].filter((item) => item.status === "pending");
  for (const item of pending) {
    try {
      const status = postReading(world, item);
      const hook = world.afterPost;
      world.afterPost = null;
      hook?.();
      if (world.stopWorkerAfterSave) {
        world.stopWorkerAfterSave = false;
        throw new Error("browser stopped the worker before the delete");
      }
      if (status === 401) {
        item.status = "login";
        say(`sender: 401 so ${item.reading} is marked for login`);
        tellPage(world, item, "Log in to send");
      } else {
        world.outbox.delete(item.key);
        tellPage(world, item, "Sent");
      }
    } catch (error) {
      if (!lastChance) throw error;
      item.status = "failed";
      say(`sender: last chance so ${item.reading} is marked failed`);
      tellPage(world, item, "Not sent. Try again");
    }
  }
};

const fire = (world, tag, job) => {
  job.tries += 1;
  job.firing = true;
  world.syncEvents += 1;
  const lastChance = job.tries === MAX_TRIES;
  say(`browser: sync event ${tag} try ${job.tries} of ${MAX_TRIES} lastChance ${lastChance}`);
  let failed = false;
  try {
    sendAll(world, lastChance);
    say("worker: promise resolved");
  } catch (error) {
    failed = true;
    say(`worker: promise rejected because ${error.message}`);
  }
  job.firing = false;
  if (job.again) {
    job.again = false;
    job.tries = 0;
    fire(world, tag, job);
    return;
  }
  if (!failed || lastChance) {
    world.jobs.delete(tag);
    return;
  }
  const gap = RETRY_WAITS[job.tries - 1];
  job.readyAt = minute + gap;
  say(`browser: next try in ${gap} minute${gap === 1 ? "" : "s"}`);
  at(job.readyAt, () => fireReady(world));
};

const fireReady = (world) => {
  if (world.network === "down") return;
  for (const [tag, job] of world.jobs) {
    if (job.readyAt <= minute) fire(world, tag, job);
  }
};

const register = (world, tag) => {
  const job = world.jobs.get(tag);
  if (job?.firing) {
    job.again = true;
    say(`browser: ${tag} is firing so it will fire once more`);
    return;
  }
  if (job) {
    job.readyAt = minute;
    say(`browser: ${tag} already waiting so this register merges`);
  } else {
    world.jobs.set(tag, { tries: 0, readyAt: minute, firing: false, again: false });
  }
  fireReady(world);
};

const flushFromPage = (world, reason) => {
  say(`page: ${reason} so it sends the outbox itself`);
  try {
    sendAll(world, false);
  } catch {
    say("page: no reply so the reading stays in the store");
  }
};

const tapSend = (world, reading) => {
  world.taps += 1;
  const item = { key: `key-${world.taps}`, reading, status: "pending" };
  world.outbox.set(item.key, item);
  say(`page: ${reading} saved as ${item.key} and shows Sending`);
  if (world.hasSync) register(world, "outbox");
  else flushFromPage(world, "no sync API");
};

const tapRetry = (world) => {
  say("page: user taps the button on the marked row");
  for (const item of world.outbox.values()) item.status = "pending";
  register(world, "outbox");
};

const setNetwork = (world, state) => {
  const wasDown = world.network === "down";
  world.network = state;
  say(`network: ${state}`);
  if (wasDown && state !== "down" && world.tabOpen && !world.hasSync) flushFromPage(world, "online event");
  fireReady(world);
};

const closeTab = (world) => {
  world.tabOpen = false;
  say("tab closed");
};

const openApp = (world) => {
  world.tabOpen = true;
  say("app opened");
  for (const item of world.outbox.values()) {
    if (item.status === "login") say(`page: ${item.reading} shows Log in to send`);
  }
  if (!world.hasSync) flushFromPage(world, "next app open");
};

const report = (world, label = "result") => {
  say(`${label}: server rows ${world.serverRows.length} and outbox ${world.outbox.size} and sync events ${world.syncEvents}`);
};

part("Part 1: A plain fetch dies with the tab", 9);
{
  const world = createWorld();
  setNetwork(world, "weak");
  say("page: meter 4471 goes out in a plain fetch");
  pass(2);
  closeTab(world);
  say("browser: the tab is gone so its fetch is cancelled");
  pass(38);
  setNetwork(world, "up");
  report(world);
}

part("Part 2: Save first and the send survives a closed tab", 9);
{
  const world = createWorld();
  setNetwork(world, "down");
  tapSend(world, "meter 4471");
  pass(2);
  closeTab(world);
  pass(38);
  setNetwork(world, "up");
  report(world);
}

part("Part 3: Three registers and one event", 10);
{
  const world = createWorld();
  setNetwork(world, "down");
  tapSend(world, "meter 4471");
  pass(1);
  tapSend(world, "meter 4472");
  pass(1);
  tapSend(world, "meter 4473");
  closeTab(world);
  pass(10);
  setNetwork(world, "up");
  report(world);
}

part("Part 4: A tap lands while the worker is sending", 10);
{
  const world = createWorld();
  world.afterPost = () => tapSend(world, "meter 4475");
  tapSend(world, "meter 4474");
  report(world);
}

part("Part 5: Rejections then lastChance", 11);
{
  const world = createWorld();
  setNetwork(world, "weak");
  tapSend(world, "meter 4476");
  pass(20);
  setNetwork(world, "up");
  say("browser: the job is gone so nothing fires");
  pass(5);
  tapRetry(world);
  report(world);
}

part("Part 6: The same reading sent twice", 12);
for (const usesKey of [true, false]) {
  const world = createWorld({ usesKey });
  muted = !usesKey;
  world.stopWorkerAfterSave = true;
  tapSend(world, "meter 4477");
  pass(5);
  muted = false;
  report(world, usesKey ? "result with the key" : "same run with no key");
}

part("Part 7: The login expires while the reading waits", 17);
{
  const world = createWorld();
  setNetwork(world, "down");
  tapSend(world, "meter 4478");
  closeTab(world);
  pass(60);
  world.loggedIn = false;
  say("session expired");
  pass(30);
  setNetwork(world, "up");
  pass(30);
  openApp(world);
  world.loggedIn = true;
  say("user logs in");
  tapRetry(world);
  report(world);
}

part("Part 8: No sync API with the tab open", 9);
{
  const world = createWorld({ hasSync: false });
  setNetwork(world, "down");
  tapSend(world, "meter 4479");
  pass(25);
  setNetwork(world, "up");
  report(world);
}

part("Part 9: No sync API with the tab closed", 9);
{
  const world = createWorld({ hasSync: false });
  setNetwork(world, "down");
  tapSend(world, "meter 4480");
  closeTab(world);
  pass(25);
  setNetwork(world, "up");
  say("nothing runs because no page is open");
  pass(120);
  report(world);
  openApp(world);
  report(world);
}
```

Save it as background_sync_model.mjs and run `node background_sync_model.mjs` in a terminal.

```plaintext

Part 1: A plain fetch dies with the tab
09:00  network: weak
09:00  page: meter 4471 goes out in a plain fetch
09:02  tab closed
09:02  browser: the tab is gone so its fetch is cancelled
09:40  network: up
09:40  result: server rows 0 and outbox 0 and sync events 0

Part 2: Save first and the send survives a closed tab
09:00  network: down
09:00  page: meter 4471 saved as key-1 and shows Sending
09:02  tab closed
09:40  network: up
09:40  browser: sync event outbox try 1 of 3 lastChance false
09:40  server: saved meter 4471
09:40  worker: promise resolved
09:40  result: server rows 1 and outbox 0 and sync events 1

Part 3: Three registers and one event
10:00  network: down
10:00  page: meter 4471 saved as key-1 and shows Sending
10:01  page: meter 4472 saved as key-2 and shows Sending
10:01  browser: outbox already waiting so this register merges
10:02  page: meter 4473 saved as key-3 and shows Sending
10:02  browser: outbox already waiting so this register merges
10:02  tab closed
10:12  network: up
10:12  browser: sync event outbox try 1 of 3 lastChance false
10:12  server: saved meter 4471
10:12  server: saved meter 4472
10:12  server: saved meter 4473
10:12  worker: promise resolved
10:12  result: server rows 3 and outbox 0 and sync events 1

Part 4: A tap lands while the worker is sending
10:00  page: meter 4474 saved as key-1 and shows Sending
10:00  browser: sync event outbox try 1 of 3 lastChance false
10:00  server: saved meter 4474
10:00  page: meter 4475 saved as key-2 and shows Sending
10:00  browser: outbox is firing so it will fire once more
10:00  page: meter 4474 shows Sent
10:00  worker: promise resolved
10:00  browser: sync event outbox try 1 of 3 lastChance false
10:00  server: saved meter 4475
10:00  page: meter 4475 shows Sent
10:00  worker: promise resolved
10:00  result: server rows 2 and outbox 0 and sync events 2

Part 5: Rejections then lastChance
11:00  network: weak
11:00  page: meter 4476 saved as key-1 and shows Sending
11:00  browser: sync event outbox try 1 of 3 lastChance false
11:00  worker: promise rejected because no reply from the server
11:00  browser: next try in 5 minutes
11:05  browser: sync event outbox try 2 of 3 lastChance false
11:05  worker: promise rejected because no reply from the server
11:05  browser: next try in 15 minutes
11:20  browser: sync event outbox try 3 of 3 lastChance true
11:20  sender: last chance so meter 4476 is marked failed
11:20  page: meter 4476 shows Not sent. Try again
11:20  worker: promise resolved
11:20  network: up
11:20  browser: the job is gone so nothing fires
11:25  page: user taps the button on the marked row
11:25  browser: sync event outbox try 1 of 3 lastChance false
11:25  server: saved meter 4476
11:25  page: meter 4476 shows Sent
11:25  worker: promise resolved
11:25  result: server rows 1 and outbox 0 and sync events 4

Part 6: The same reading sent twice
12:00  page: meter 4477 saved as key-1 and shows Sending
12:00  browser: sync event outbox try 1 of 3 lastChance false
12:00  server: saved meter 4477
12:00  worker: promise rejected because browser stopped the worker before the delete
12:00  browser: next try in 5 minutes
12:05  browser: sync event outbox try 2 of 3 lastChance false
12:05  server: key-1 seen before so nothing new is saved
12:05  page: meter 4477 shows Sent
12:05  worker: promise resolved
12:05  result with the key: server rows 1 and outbox 0 and sync events 2
12:10  same run with no key: server rows 2 and outbox 0 and sync events 2

Part 7: The login expires while the reading waits
17:00  network: down
17:00  page: meter 4478 saved as key-1 and shows Sending
17:00  tab closed
18:00  session expired
18:30  network: up
18:30  browser: sync event outbox try 1 of 3 lastChance false
18:30  sender: 401 so meter 4478 is marked for login
18:30  worker: promise resolved
19:00  app opened
19:00  page: meter 4478 shows Log in to send
19:00  user logs in
19:00  page: user taps the button on the marked row
19:00  browser: sync event outbox try 1 of 3 lastChance false
19:00  server: saved meter 4478
19:00  page: meter 4478 shows Sent
19:00  worker: promise resolved
19:00  result: server rows 1 and outbox 0 and sync events 2

Part 8: No sync API with the tab open
09:00  network: down
09:00  page: meter 4479 saved as key-1 and shows Sending
09:00  page: no sync API so it sends the outbox itself
09:00  page: no reply so the reading stays in the store
09:25  network: up
09:25  page: online event so it sends the outbox itself
09:25  server: saved meter 4479
09:25  page: meter 4479 shows Sent
09:25  result: server rows 1 and outbox 0 and sync events 0

Part 9: No sync API with the tab closed
09:00  network: down
09:00  page: meter 4480 saved as key-1 and shows Sending
09:00  page: no sync API so it sends the outbox itself
09:00  page: no reply so the reading stays in the store
09:00  tab closed
09:25  network: up
09:25  nothing runs because no page is open
11:25  result: server rows 0 and outbox 1 and sync events 0
11:25  app opened
11:25  page: next app open so it sends the outbox itself
11:25  server: saved meter 4480
11:25  page: meter 4480 shows Sent
11:25  result: server rows 1 and outbox 0 and sync events 0
```

Here is what each part does.

1. **pass.** Moves the fake clock and runs whatever is due.
2. **fire.** The fake browser. It counts tries and sets lastChance and books the next wait.
3. **sendAll.** The one sender used by the worker and the page.
4. **postReading.** The fake server with its key check and session check.

Part 1 ends with nothing anywhere while Part 2 lands the reading 38 minutes after the tab closed. In Part 4 a tap during a run earns one more event. After the final attempt in Part 5 a returning signal wakes nobody. The key in Part 6 keeps one row instead of two and the closed tab in Part 9 waits two hours.

Set RETRY_WAITS to `[1, 2]` and watch the final attempt in Part 5 arrive at 11:03.

---

## 11. Common Mistakes

Most of these pass on a laptop with a good signal.

- Registering before the item is saved.
- Leaving out `event.waitUntil`.
- Rejecting on a 401 or any 4xx that a retry cannot fix.
- Rejecting on the final attempt so the item stays on Sending.
- Creating a new key on each attempt.
- Shipping with no fallback.

---

## 12. Interview Questions

These check that you can defend the design.

| Question | Short Answer |
|---|---|
| Why not retry from the page? | The page may be gone and only the worker runs after it closes. |
| What happens when the promise rejects? | The browser retries later with its own backoff until the final attempt. |
| What is `lastChance` for? | Marking the item for the user because nothing will wake it again. |
| Ten registers use one tag. What fires? | One event. The worker then sends everything in the store. |
| Why must synced actions be safe to repeat? | The worker can stop after the server saved. The same key blocks the duplicate. |
| What do you do with a 401 during sync? | Try one silent refresh. Otherwise mark the item and resolve. |
| What about Safari and Firefox? | Feature detect and send from the page on the online event or the next open. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Save to IndexedDB first and then call `sync.register`.
- Wrap the send in `event.waitUntil` and reject only when a retry can help.
- On `lastChance` mark the item for the user.
- One tag covers the whole outbox because registers merge.
- Send an idempotency key and keep the handler short.
- Periodic sync suits quiet refreshes and Background Fetch suits big downloads.
- Browsers with no sync API fall back to sending from the page.

The next lesson **Detecting Online and Offline State** shows how far your app can trust what the browser says about the connection.
