# Service Worker Lifecycle

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/service-worker-lifecycle

An offline app leans on a script the user never sees. The **service worker** sits between your pages and the network and keeps the app working with no signal. It does not simply load and run like page code. Each version installs and then waits its turn before it takes charge. Most bugs here come from not knowing which version controls which tab.

![Register then install then waiting then activate then controlling and finally redundant](../images/service-worker-lifecycle/overview.png)

*Six stages from download until a newer version replaces it.*

This lesson covers what a service worker is and how scope works. It walks through every lifecycle state and how updates reach users. You will build a reload banner and a kill switch and meet the common traps. A prawn exporter in Kakinada shows what tabs that never close can do and a Node model replays each rule.

---

## 1. Understanding the Service Worker Lifecycle

These terms appear in every section below.

- **Service worker:** A script the browser runs on its own thread between your pages and the network.
- **Registration:** The browser's record for one scope with three slots called installing and waiting and active.
- **Scope:** The URL path a registration covers.
- **Controller:** The active worker handling a page's requests. Read it from `navigator.serviceWorker.controller`.
- **Redundant:** A worker that failed to install or was replaced. It never runs again.

> 💡 **Think of It Like This**
> 
> Think about the signal cabin at a small railway station. Every train gets its path from the cabin. The cabin man never touches a train. He acts only when a bell rings and he may doze off on a quiet afternoon. So he writes everything in the train register.
> 
> A new cabin man first takes a test on the lever frame. If he fails he goes home. If he passes he sits in the corner until every train the old man cleared has left the section. Then he takes the chair and wipes the old notes off the board. Push him into the chair while a train is halfway through and the driver follows one plan while the cabin follows another.
> 
> **So the cabin is the service worker and trains are requests. Each bell is an event and the register is IndexedDB. The test is install and the corner is waiting. Taking the chair is activation and wiping the board is deleting old caches. The forced swap is `skipWaiting`.**

---

## 2. What a Service Worker Is

A service worker is a JavaScript file with special powers and strict limits.

![The page talks to the worker and the worker talks to the network. Its state lives in IndexedDB or the Cache API](../images/service-worker-lifecycle/position.png)

*Between page and network with no memory you can trust.*

- **Own thread.** It has no DOM and talks to pages through messages.
- **Event driven.** It wakes for install and activate and fetch and message. Push and background sync come in later lessons.
- **Stopped when idle.** Chrome usually stops it after about 30 seconds with no events. The next event runs the file again from the top.
- **No state in memory.** Globals can reset between events. Keep state in IndexedDB or the Cache API.
- **HTTPS only.** It can see every request so it needs a secure origin. `http://localhost` works for development.

One running copy serves every tab in the scope.

---

## 3. Registering a Worker and Its Scope

The page asks for a worker with one call. Make it after the load event so the download does not slow the first visit.

```js
if ("serviceWorker" in navigator) {
  window.addEventListener("load", async () => {
    const reg = await navigator.serviceWorker.register("/sw.js");
    console.log("scope:", reg.scope);
    console.log("controlled:", Boolean(navigator.serviceWorker.controller));
  });
}
```

On a first visit the page logs controlled as false because it loaded before any worker existed. The scope comes from the folder that holds the file.

| Worker File | Scope You Ask For | Result |
|---|---|---|
| /sw.js | None | Scope / covers every page |
| /static/js/sw.js | None | Scope /static/js/ covers no real page |
| /sw.js | /admin/ | Allowed since narrower is fine |
| /static/sw.js | / | Rejected without `Service-Worker-Allowed: /` |

So serve the worker from the site root at a URL that never changes.

---

## 4. The Lifecycle Step by Step

Every version passes through the same states and each slot holds at most one worker.

![An installing worker either fails and is redundant or finishes. It waits while an old worker controls a tab. Then it activates and controls pages until a newer version replaces it](../images/service-worker-lifecycle/states.png)

*One version from download to retirement.*

| State | Browser | Your Code |
|---|---|---|
| Installing | Fires install once per version | Setup inside `event.waitUntil` |
| Waiting | Holds it while old tabs live. Its state reads installed | Offer a reload |
| Activating | Fires activate and holds other events | Delete old caches |
| Activated | Routes events from controlled pages | Answer them |
| Redundant | Drops it for good | Nothing |

Here is a skeleton worker file.

```js
const VERSION = "v7";
const SHELL = `shell-${VERSION}`;

self.addEventListener("install", (event) => {
  event.waitUntil(prepareShell(SHELL));
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(names.filter((name) => name !== SHELL).map((name) => caches.delete(name)));
  })());
});
```

`event.waitUntil` keeps the step open until the promise settles. A rejection fails the install and the new worker is thrown away. The old one carries on and the browser retries on a later page load. What `prepareShell` stores belongs to a later lesson.

Activate is the safe place to delete old caches because the old worker is gone. Fetch events wait until it finishes.

The first page that registers stays uncontrolled since its requests went out before the worker existed. It is controlled on its next load or after `clients.claim()`.

---

## 5. How Updates Reach Users

Shipping a new `sw.js` changes nothing on screen at first. The browser checks for a new version at three moments.

- **Page loads.** Every navigation to a page in scope.
- **Wake up events.** A push or sync event when the last check is over 24 hours old.
- **Your call.** `registration.update()` at any time.

It compares the file byte for byte with the installed one and imported scripts count too. Any change starts a new install beside the current worker.

![v1 controls tabs A and B. v2 installs beside it and waits. When both tabs close v2 activates and clears the old cache](../images/service-worker-lifecycle/update.png)

*Two versions side by side until the old one has no tabs.*

The wait stops a tab from mixing a page from one version with a worker from another. A reload does not end it because the old page stays open while the old worker serves the reload. Every old tab must close. A single page app open all day may never even check so call `registration.update()` on a timer.

Two calls cut the wait short.

```js
self.addEventListener("install", (event) => {
  event.waitUntil(prepareShell(SHELL).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (event) => {
  event.waitUntil(deleteOldCaches().then(() => self.clients.claim()));
});
```

| Call | What It Changes | The Catch |
|---|---|---|
| `self.skipWaiting()` | Activates the new worker at once and moves old tabs onto it | Old page code now talks to new worker logic |
| `clients.claim()` | Takes pages that have no controller such as a first visit | Part of that page loaded without the worker |

- **Default Waiting**: Safe and slow. Page and worker always match. Users who never close the tab stay behind.
- **Forced Takeover**: Fast and risky. An hour old page may ask for files the new activate step deleted.

Say an old page asks for `payments.v6.js` after the new worker deleted it. Offline the screen goes blank. A changed message format or IndexedDB shape breaks the same way.

> **Golden Rule**
> 
> Let the user pick the moment a new version takes over. Never swap the worker under a page in the middle of a task.

---

## 6. A New Version Banner That Reloads Once

The usual middle path keeps the wait and lets the user end it.

![A new worker waits and every tab shows New version ready. A tap posts a message and the worker calls skipWaiting. Then controllerchange reloads each tab once](../images/service-worker-lifecycle/banner.png)

*The user picks the moment and all tabs reload together.*

The page watches for a waiting worker and reloads when control changes.

```js
const hadController = Boolean(navigator.serviceWorker.controller);
const reg = await navigator.serviceWorker.register("/sw.js");

const offer = (worker) =>
  showBanner("New version ready", () => worker.postMessage({ type: "SKIP_WAITING" }));

if (reg.waiting && hadController) offer(reg.waiting);
reg.addEventListener("updatefound", () => {
  const worker = reg.installing;
  worker.addEventListener("statechange", () => {
    if (worker.state === "installed" && navigator.serviceWorker.controller) offer(worker);
  });
});

let reloading = false;
navigator.serviceWorker.addEventListener("controllerchange", () => {
  if (!hadController || reloading) return;
  reloading = true;
  location.reload();
});

setInterval(() => reg.update(), 30 * 60 * 1000);
document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "visible") reg.update();
});
```

Inside the worker a message listener is enough.

```js
self.addEventListener("message", (event) => {
  if (event.data?.type === "SKIP_WAITING") self.skipWaiting();
});
```

1. **Already waiting.** A worker left from an earlier visit gets the banner at once.
2. **statechange.** Installed while a controller exists means an update and not a first install.
3. **controllerchange.** Fires in every tab on takeover and the flag stops a reload loop.
4. **hadController.** Ignores the event a first visit fires after `clients.claim()`.
5. **The timer.** Pages that never reload still hear about new versions.

---

## 7. Traps and Escape Hatches

A worker can hold users on a broken version long after the server is fixed. Plan the exits first.

- **No long caching for the worker file.** Browsers skip their HTTP cache for it on update checks. A CDN or an imported script can still serve an old copy so send `Cache-Control: no-cache` for `/sw.js`.
- **One stable URL.** Never hash the worker's name. Old cached pages would keep registering the old one.
- **Late work.** The worker may stop once a handler returns. Wrap later work in `event.waitUntil`.
- **A kill switch file.** An empty worker that removes itself. Deploy it at the same URL when a release goes wrong.

```js
self.addEventListener("install", () => self.skipWaiting());

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(names.map((name) => caches.delete(name)));
    await self.registration.unregister();
    const tabs = await self.clients.matchAll({ type: "window" });
    tabs.forEach((tab) => tab.navigate(tab.url));
  })());
});
```

Drop the register call from the page in that release. A page can also unregister by itself.

```js
const regs = await navigator.serviceWorker.getRegistrations();
await Promise.all(regs.map((reg) => reg.unregister()));
```

Open tabs stay controlled until they close or reload. New page loads skip the worker at once. Chrome DevTools shows all of this under Application and then Service workers.

| Control | Effect | Use It For |
|---|---|---|
| Update on reload | Installs and activates a fresh worker each reload | Local work |
| Bypass for network | Skips the worker for requests | Finding whether a bug is in the worker |
| skipWaiting link | Activates the waiting worker | Testing a takeover |
| Unregister link | Removes the registration | Starting clean |

A Shift reload also skips the worker and leaves the page uncontrolled.

> **Golden Rule**
> 
> Ship the kill switch before you need it. A worker with no exit can trap users on a broken build for weeks.

---

## 8. A Real Story: The Label Fix That Took a Week to Reach Uppada

Kakinada is a port city on the Andhra coast. Prawn ponds cover the Godavari delta around it and much of the harvest is frozen for export.

A prawn exporter there buys from farmers at 14 collection centres. Supervisors weigh and grade each lot on a tablet and print crate labels. A service worker keeps the web app working when the signal fades. Each tablet keeps two tabs open all day for weighing and payment slips.

Founder Bhargav Chowdary got a call from a buyer in Japan who wanted the lot number as a barcode. Frontend developer Anusha Pericherla shipped it on a Monday. By Thursday 9 centres still printed old labels. On some tablets the new worker sat waiting behind tabs that never closed. On others the CDN served the old file because it cached all JavaScript for a year.

A teammate then added `skipWaiting` and `clients.claim`. The next release went live at eleven in the morning. At the Uppada centre supervisor Satya Babu was halfway through a lot when the payments tab moved to the new worker. Its activate step had deleted the old cache and the old page asked for its payment screen. The signal was down. The screen went blank while a farmer waited and Satya wrote slips by hand for forty minutes.

> 💡 **Step by Step**
> 
> - Anusha removed the automatic `skipWaiting`.
> - The app called `registration.update()` every 30 minutes and on wake.
> - A New version ready banner let supervisors reload between lots.
> - The tap messaged the waiting worker and `controllerchange` reloaded each tab once.
> - The CDN served `/sw.js` with `no-cache`.
> - A kill switch went into the repo and was tested monthly on a spare tablet.

![Six problems from the first rollout and the fix for each](../images/service-worker-lifecycle/story.png)

*Same tablets and tabs with a safe path to each new version.*

The next release reached all 14 centres before lunch. No screen went blank in the middle of a lot again.

---

## 9. Model the Lifecycle in JavaScript

Node has no service workers. This demo is a tiny state machine with a fake clock that models the rules. It is not the real browser API. It needs Node.js 18 or newer and no packages.

```js
let minute = 9 * 60;
const time = () => `${String(Math.floor(minute / 60)).padStart(2, "0")}:${String(minute % 60).padStart(2, "0")}`;
const later = (minutes) => {
  minute += minutes;
};
const say = (text) => console.log(`${time()}  ${text}`);
const part = (title) => console.log(`\n${title}`);
const tabsUse = (count, name) => (count === 1 ? `1 tab still uses ${name}` : `${count} tabs still use ${name}`);

const server = { worker: null, page: null, registers: true };

const script = (name, extra = {}) => ({ name, failInstall: false, skipWaiting: false, claim: false, kill: false, ...extra });

function release(worker, page = worker.name, registers = true) {
  Object.assign(server, { worker, page, registers });
  say(`server ships page ${page} and /sw.js ${worker.name}`);
}

class Browser {
  constructor(label) {
    this.label = label;
    this.reg = null;
    this.tabs = new Map();
    this.caches = new Set();
    this.online = true;
  }

  usersOf(worker) {
    return [...this.tabs.values()].filter((tab) => worker && tab.controller === worker).length;
  }

  load(id) {
    const reloading = this.tabs.has(id);
    const active = this.reg?.active ?? null;
    const tab = { id, controller: active, page: active ? active.name : server.page, registers: active ? true : server.registers };
    this.tabs.set(id, tab);
    const source = active ? `the cache of ${active.name}` : "the network with no controller";
    say(`tab ${id} ${reloading ? "reloads" : "opens"} and gets page ${tab.page} from ${source}`);
    if (reloading && this.reg?.waiting) say(`the reload was served by ${active.name} so tab ${id} stays on it`);
    this.check(tab);
  }

  check(tab) {
    if (!this.reg) {
      if (!tab.registers) return say(`page ${tab.page} never calls register so no worker comes back`);
      this.reg = { installing: null, waiting: null, active: null };
      say(`tab ${tab.id} calls register("/sw.js") and the scope is /`);
      return this.install(server.worker);
    }
    const newest = this.reg.installing ?? this.reg.waiting ?? this.reg.active;
    if (newest.name === server.worker.name) return say(`update check: /sw.js matches ${newest.name} byte for byte`);
    say(`update check: /sw.js differs from ${newest.name} so ${server.worker.name} starts installing`);
    this.install(server.worker);
  }

  install(source) {
    const worker = { ...source, state: "installing" };
    this.reg.installing = worker;
    if (worker.failInstall) {
      this.reg.installing = null;
      worker.state = "redundant";
      say(`${worker.name} install fails so ${worker.name} is redundant and ${this.reg.active?.name ?? "nothing"} stays active`);
      if (!this.reg.active) this.reg = null;
      return;
    }
    if (!worker.kill) this.caches.add(`shell-${worker.name}`);
    say(`${worker.name} install finishes${worker.kill ? "" : ` and fills shell-${worker.name}`}`);
    this.reg.installing = null;
    this.reg.waiting = worker;
    worker.state = "installed";
    if (!this.reg.active) return this.activate("no worker is active yet");
    if (worker.skipWaiting) return this.activate("it called skipWaiting");
    say(`${worker.name} is waiting because ${tabsUse(this.usersOf(this.reg.active), this.reg.active.name)}`);
  }

  activate(reason) {
    const worker = this.reg.waiting;
    const old = this.reg.active;
    this.reg.waiting = null;
    this.reg.active = worker;
    worker.state = "activated";
    if (old) old.state = "redundant";
    say(`${worker.name} activates because ${reason}${old ? ` and ${old.name} is now redundant` : ""}`);
    if (worker.kill) return this.killSwitch();
    for (const name of [...this.caches]) {
      if (name === `shell-${worker.name}`) continue;
      this.caches.delete(name);
      say(`activate deletes the old cache ${name}`);
    }
    for (const tab of this.tabs.values()) {
      if (old && tab.controller === old) {
        tab.controller = worker;
        say(`tab ${tab.id} gets controllerchange and is now on ${worker.name}`);
      } else if (!tab.controller && worker.claim) {
        tab.controller = worker;
        say(`clients.claim takes control of tab ${tab.id}`);
      } else if (!tab.controller) {
        say(`tab ${tab.id} stays uncontrolled until its next load`);
      }
      if (tab.controller === worker && tab.page !== worker.name) say(`warning: tab ${tab.id} runs page ${tab.page} code under worker ${worker.name}`);
    }
  }

  killSwitch() {
    for (const name of [...this.caches]) {
      this.caches.delete(name);
      say(`kill switch deletes ${name}`);
    }
    this.reg = null;
    say("kill switch calls registration.unregister() and reloads every tab");
    for (const id of [...this.tabs.keys()]) this.load(id);
  }

  close(id) {
    this.tabs.delete(id);
    say(`tab ${id} closes`);
    const reg = this.reg;
    if (!reg?.waiting) return;
    const users = this.usersOf(reg.active);
    if (users === 0) return this.activate(`no tab uses ${reg.active.name} any more`);
    say(`${reg.waiting.name} keeps waiting because ${tabsUse(users, reg.active.name)}`);
  }

  openScreen(id, screen) {
    const tab = this.tabs.get(id);
    const file = `${screen}.${tab.page}.js`;
    if (this.caches.has(`shell-${tab.page}`)) return say(`tab ${id} opens ${screen} and loads ${file} from shell-${tab.page}`);
    if (this.online) return say(`tab ${id} opens ${screen} and loads ${file} from the network`);
    say(`tab ${id} opens ${screen} but ${file} is in no cache and the network is down so the screen is blank`);
  }

  goOffline() {
    this.online = false;
    say("the signal drops");
  }

  goOnline() {
    this.online = true;
    say("the signal is back");
  }

  show() {
    const reg = this.reg;
    const slot = (worker) => worker?.name ?? "empty";
    const slots = reg ? `installing ${slot(reg.installing)} | waiting ${slot(reg.waiting)} | active ${slot(reg.active)}` : "no registration";
    const tabs = [...this.tabs.values()].map((tab) => `${tab.id} page ${tab.page} on ${tab.controller?.name ?? "no worker"}`);
    console.log(`       ${this.label} slots   ${slots}`);
    console.log(`       ${this.label} tabs    ${tabs.join(" | ") || "none"}`);
    console.log(`       ${this.label} caches  ${[...this.caches].join(" ") || "none"}`);
  }
}

const tablet = new Browser("tablet 1");

part("Part 1: first install");
release(script("v1"));
tablet.load("A");
later(5);
tablet.load("A");
tablet.show();

part("Part 2: a new version waits while two tabs use the old one");
later(30);
tablet.load("B");
later(60);
release(script("v2"));
later(10);
tablet.load("A");
later(5);
tablet.load("B");
later(240);
tablet.close("A");
later(120);
tablet.close("B");
later(60);
tablet.load("C");
tablet.show();

part("Part 3: skipWaiting plus clients.claim");
later(30);
release(script("v3", { skipWaiting: true, claim: true }));
const fresh = new Browser("tablet 2");
later(5);
fresh.load("P");
fresh.show();
later(5);
tablet.load("D");
tablet.goOffline();
tablet.openScreen("C", "payments");
tablet.show();

part("Part 4: an install that fails");
later(20);
tablet.goOnline();
release(script("v4", { failInstall: true }));
later(5);
tablet.load("C");
later(30);
tablet.load("D");
tablet.show();

part("Part 5: the kill switch");
later(30);
release(script("kill", { skipWaiting: true, kill: true }), "v5", false);
later(5);
tablet.load("C");
later(10);
tablet.load("E");
tablet.show();
```

Save it as sw_lifecycle.mjs and run `node sw_lifecycle.mjs` in a terminal.

```plaintext

Part 1: first install
09:00  server ships page v1 and /sw.js v1
09:00  tab A opens and gets page v1 from the network with no controller
09:00  tab A calls register("/sw.js") and the scope is /
09:00  v1 install finishes and fills shell-v1
09:00  v1 activates because no worker is active yet
09:00  tab A stays uncontrolled until its next load
09:05  tab A reloads and gets page v1 from the cache of v1
09:05  update check: /sw.js matches v1 byte for byte
       tablet 1 slots   installing empty | waiting empty | active v1
       tablet 1 tabs    A page v1 on v1
       tablet 1 caches  shell-v1

Part 2: a new version waits while two tabs use the old one
09:35  tab B opens and gets page v1 from the cache of v1
09:35  update check: /sw.js matches v1 byte for byte
10:35  server ships page v2 and /sw.js v2
10:45  tab A reloads and gets page v1 from the cache of v1
10:45  update check: /sw.js differs from v1 so v2 starts installing
10:45  v2 install finishes and fills shell-v2
10:45  v2 is waiting because 2 tabs still use v1
10:50  tab B reloads and gets page v1 from the cache of v1
10:50  the reload was served by v1 so tab B stays on it
10:50  update check: /sw.js matches v2 byte for byte
14:50  tab A closes
14:50  v2 keeps waiting because 1 tab still uses v1
16:50  tab B closes
16:50  v2 activates because no tab uses v1 any more and v1 is now redundant
16:50  activate deletes the old cache shell-v1
17:50  tab C opens and gets page v2 from the cache of v2
17:50  update check: /sw.js matches v2 byte for byte
       tablet 1 slots   installing empty | waiting empty | active v2
       tablet 1 tabs    C page v2 on v2
       tablet 1 caches  shell-v2

Part 3: skipWaiting plus clients.claim
18:20  server ships page v3 and /sw.js v3
18:25  tab P opens and gets page v3 from the network with no controller
18:25  tab P calls register("/sw.js") and the scope is /
18:25  v3 install finishes and fills shell-v3
18:25  v3 activates because no worker is active yet
18:25  clients.claim takes control of tab P
       tablet 2 slots   installing empty | waiting empty | active v3
       tablet 2 tabs    P page v3 on v3
       tablet 2 caches  shell-v3
18:30  tab D opens and gets page v2 from the cache of v2
18:30  update check: /sw.js differs from v2 so v3 starts installing
18:30  v3 install finishes and fills shell-v3
18:30  v3 activates because it called skipWaiting and v2 is now redundant
18:30  activate deletes the old cache shell-v2
18:30  tab C gets controllerchange and is now on v3
18:30  warning: tab C runs page v2 code under worker v3
18:30  tab D gets controllerchange and is now on v3
18:30  warning: tab D runs page v2 code under worker v3
18:30  the signal drops
18:30  tab C opens payments but payments.v2.js is in no cache and the network is down so the screen is blank
       tablet 1 slots   installing empty | waiting empty | active v3
       tablet 1 tabs    C page v2 on v3 | D page v2 on v3
       tablet 1 caches  shell-v3

Part 4: an install that fails
18:50  the signal is back
18:50  server ships page v4 and /sw.js v4
18:55  tab C reloads and gets page v3 from the cache of v3
18:55  update check: /sw.js differs from v3 so v4 starts installing
18:55  v4 install fails so v4 is redundant and v3 stays active
19:25  tab D reloads and gets page v3 from the cache of v3
19:25  update check: /sw.js differs from v3 so v4 starts installing
19:25  v4 install fails so v4 is redundant and v3 stays active
       tablet 1 slots   installing empty | waiting empty | active v3
       tablet 1 tabs    C page v3 on v3 | D page v3 on v3
       tablet 1 caches  shell-v3

Part 5: the kill switch
19:55  server ships page v5 and /sw.js kill
20:00  tab C reloads and gets page v3 from the cache of v3
20:00  update check: /sw.js differs from v3 so kill starts installing
20:00  kill install finishes
20:00  kill activates because it called skipWaiting and v3 is now redundant
20:00  kill switch deletes shell-v3
20:00  kill switch calls registration.unregister() and reloads every tab
20:00  tab C reloads and gets page v5 from the network with no controller
20:00  page v5 never calls register so no worker comes back
20:00  tab D reloads and gets page v5 from the network with no controller
20:00  page v5 never calls register so no worker comes back
20:10  tab E opens and gets page v5 from the network with no controller
20:10  page v5 never calls register so no worker comes back
       tablet 1 slots   no registration
       tablet 1 tabs    C page v5 on no worker | D page v5 on no worker | E page v5 on no worker
       tablet 1 caches  none
```

Here is what each part does.

1. **release.** Puts a page and a `/sw.js` on the fake server.
2. **load.** Opens or reloads a tab and runs an update check.
3. **install.** Discards a failing worker or fills its cache and then waits or activates.
4. **activate.** Retires the old worker and its caches and moves tabs across.
5. **close.** Activates the waiting worker once no tab uses the old one.
6. **killSwitch.** Deletes caches and unregisters and reloads every tab.

In Part 2 v2 survives a reload and the first close and activates only when tab B closes. Part 3 shows claim taking a first visit at once and a takeover that leaves tab C on v2 code with a blank payments screen. Part 4 discards v4 twice while v3 keeps working. In Part 5 no worker comes back.

Remove `skipWaiting: true` from v3 and run it again. Tabs C and D stay on v2 and payments loads.

---

## 10. Common Mistakes

Each of these passes a quick test on a laptop with one tab open.

- Calling `skipWaiting` on every install without thinking about open pages.
- Deleting old caches during install while the old worker still serves tabs.
- Keeping state in global variables inside the worker.
- Caching `/sw.js` at the CDN or renaming it on every build.
- Expecting a reload to activate the waiting worker.
- Shipping the first worker with no kill switch ready.
- Leaving Update on reload ticked and never seeing the real waiting state.

---

## 11. Interview Questions

These questions check whether you can reason about versions and tabs.

| Question | Short Answer |
|---|---|
| What are the lifecycle states? | Installing and waiting and activating and activated and redundant. |
| Why is the first page not controlled? | It loaded before the worker existed. The next load or `clients.claim()` fixes it. |
| Why does a new version wait? | So no tab mixes a page from one version with a worker from another. |
| Does a reload activate the waiting worker? | No. The old worker serves the reload so every old tab must close. |
| What does skipWaiting do? | Activates the new worker at once and moves old tabs onto it. |
| How do you update a tab that never closes? | Check on a timer and show a banner. On tap send a message and reload once on controllerchange. |
| How do you remove a broken worker? | Deploy a kill switch at the same URL that clears caches and unregisters. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A service worker has its own thread and no DOM and can stop whenever it is idle.
- Keep its state in IndexedDB or the Cache API and serve it over HTTPS.
- The file's folder sets the widest scope it can control.
- A failed install throws the new version away.
- A new version waits until no tab uses the old one and a reload is not enough.
- Activate deletes old caches and first loads stay uncontrolled unless claimed.
- Prefer a reload banner over a blind `skipWaiting` and keep a kill switch ready.

The next lesson **Service Worker Routing and Precaching** shows how the worker answers each request and what it stores during install.
