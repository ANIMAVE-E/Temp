# Progressive Web Apps

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/progressive-web-apps

Users rarely ask whether something is a website or an app. They ask if it opens fast and if it still works on a bad signal. A **Progressive Web App** is a normal website that adds three things to earn those answers. HTTPS gives it a secure origin. A manifest lets a phone install it. A service worker keeps it working offline. The URL and the code base and the deploy stay the same.

![A website adds HTTPS and a manifest and a service worker](../images/progressive-web-apps/overview.png)

*Three additions to a site you already have.*

This lesson explains what a PWA really is and how the app shell works. It compares PWAs with native apps and plain websites for Indian users and covers a safe rollout and how to measure it. A solar pump company in Anantapur shows what a rushed rollout costs and a Node audit checks three sites.

---

## 1. Understanding Progressive Web Apps

Five terms carry this lesson.

- **PWA:** A website that gains install and offline abilities through web standards. It is not a framework or a separate kind of app.
- **Progressive enhancement:** Every browser gets the working site and capable browsers get more.
- **Manifest:** A JSON file that gives the site a name and an icon and a way to open.
- **Standalone window:** The site opens without an address bar like any other app.
- **App shell:** The small cached frame of the app such as the header and nav and layout.

> 💡 **Think of It Like This**
> 
> Think about how a family in a small town builds a home. They finish the ground floor and move in. Iron rods stay sticking out of the roof for later. A nameplate goes on the gate. An overhead tank and an inverter come next so life goes on through water and power cuts. A second floor comes only when someone needs it.
> 
> Their neighbour buys a finished flat in a gated society. It is complete on day one and the society committee must approve every change.
> 
> **The land papers are HTTPS and the nameplate is the manifest. The tank and inverter are the service worker and its cache. The flat is a native app and the committee is store review.**

---

## 2. What a PWA Really Is

A PWA is a set of capabilities and not a product you adopt. A React app or a server rendered PHP site can become one.

| Ingredient | What It Gives | Without It |
|---|---|---|
| HTTPS | A secure origin that workers and many device APIs require | No worker and no install |
| Manifest | A name and an icon and a standalone window | The site stays a browser tab |
| Service worker | Control over requests so pages open offline | Every page needs the network |

The change to your pages is small.

```html
<link rel="manifest" href="/manifest.webmanifest">
<script>
  if ("serviceWorker" in navigator) navigator.serviceWorker.register("/sw.js");
</script>
```

That feature check is the progressive part. A browser without workers skips the line and still shows your website. Each ability works alone so you can ship offline support and never ask anyone to install. Search engines can still read it and any link still opens it.

---

## 3. The App Shell Model

This model splits the screen into two parts. The frame rarely changes so it lives in the cache. Content changes so it arrives on each visit.

![The worker answers from the cache and the shell paints at once. Fresh or saved content then fills the frame](../images/progressive-web-apps/shell.png)

*The frame never waits for the network.*

**Service Worker Routing and Precaching** showed how the shell gets stored. The design question is what belongs inside it.

- **Inside the Shell**: Header and nav and layout CSS. Routing code. The logo and one font. The offline page.
- **Outside the Shell**: Offers and phone numbers and prices. Personal data. Code for screens few people open.

How the shell fits depends on how your pages are rendered.

| Site Type | How the Shell Works | The Catch |
|---|---|---|
| SPA | One cached `index.html` answers every page load | The first visit pays for the whole bundle |
| SSR | Pages stay network first with a timeout and only assets and an offline page are cached | Repeat visits still wait for the server |
| SSR then shell | The first visit gets server HTML. Later visits use the cached shell with API data | Two render paths to keep in step |

A shell helps only from the second visit so it must stay small for the first.

---

## 4. PWA vs Native App vs Plain Website

Each of the three can be the right answer.

| Aspect | Plain Website | PWA | Native App |
|---|---|---|---|
| Install | None | Optional from the browser | Store download first |
| Updates | Next page load | Next visit after the worker swaps | Store review and then the phone updates |
| Store presence | None | None by default. A wrapper can list it on Google Play | Full listing and store search |
| Device APIs | Basic | Varies by browser | Everything the platform offers |
| Offline | None | As much as you build | As much as you build |
| Push | None | Yes with limits on iPhone | Yes and the most dependable |
| Size on the phone | Browser cache only | A small shell plus its cache | Often tens of MB |
| Cost for two platforms | One code base | One code base | Two code bases or a cross platform build with two stores |

Browser support shifts every year so check current docs before you promise a feature. iOS has been the cautious platform so far.

- **Install.** Safari has shown no automatic prompt so users go through the Share menu.
- **Push.** Web push has needed the site on the home screen first.
- **Background work.** Background sync has been missing.
- **Hardware.** Web Bluetooth and Web USB and Web NFC have lived mainly in Chromium browsers.

Some needs call for native on any platform. Classic Bluetooth printers and medical devices and custom camera pipelines are examples. So are location tracking through a whole shift and home screen widgets.

---

## 5. When a PWA Fits and When It Does Not

Start from your users. Four Indian realities push the answer towards the web.

- **Low storage.** Cheap Android phones fill up with photos and WhatsApp videos and the biggest app goes first.
- **Patchy data.** Signal drops in basements and on trains and in fields. A cached shell still opens there.
- **Download resistance.** Someone who tapped a link will not spend a prepaid pack on a 60 MB install.
- **Store friction.** Review delays and rejections can hold an urgent fix for days. A web deploy takes minutes.

![Three questions lead to a native app or a plain website or a PWA](../images/progressive-web-apps/choose.png)

*Three questions settle most cases.*

- **A PWA Fits**: News and shopping and booking and service tools. People arrive by link and visit now and then. A small team wants one code base.
- **A PWA Does Not Fit**: Heavy games and hardware tools. Apps that work all day in the background. Products that grow through store search.

Public cases follow this pattern. Flipkart Lite was an early Indian example and Twitter Lite was built for slow networks. Pinterest rebuilt its mobile site as a PWA and reported better engagement. Read such reports with care because most were rebuilds that also fixed speed. Many of these companies kept native apps for daily users.

---

## 6. Rolling Out a PWA on an Existing Site

Never ship all of it at once. Each step goes live alone and has a way back.

![Six steps from HTTPS through to measuring](../images/progressive-web-apps/rollout.png)

*Finish one step before starting the next.*

| Step | What You Ship | Done When | Way Back |
|---|---|---|---|
| 1. HTTPS | Certificates and redirects | No mixed content anywhere | Not needed |
| 2. Manifest | The file and icons and a link tag | DevTools shows the name and icons | Remove the link tag |
| 3. Worker | An offline page and an update banner | Airplane mode shows your page | Kill switch |
| 4. Caching | The shell and one strategy per route | Repeat visits paint fast when throttled | A new cache version |
| 5. Prompts | Install and push if users want them | They appear only after real value | Turn the flag off |

Step 3 can start this small. It touches only page loads that already failed so it can do little harm.

```js
self.addEventListener("install", (event) => {
  event.waitUntil(caches.open("offline-v1").then((cache) => cache.add("/offline.html")));
});

self.addEventListener("fetch", (event) => {
  if (event.request.mode !== "navigate") return;
  event.respondWith(fetch(event.request).catch(() => caches.match("/offline.html")));
});
```

Steps 3 and 4 build on **Service Worker Lifecycle** and **Caching Strategies**. Later lessons pick up the rest.

- **Web App Manifest and Installability** covers manifest fields and install prompts.
- **Web Push Notifications** covers permission and delivery.
- **Background Sync** covers finishing work after the signal returns.
- **Offline First and Sync Conflicts** covers writes made with no network.

> **Golden Rule**
> 
> Ship one step at a time and keep a way back for each. A bad worker outlives the deploy that shipped it.

---

## 7. Measuring Success

A PWA is a bet on user behaviour so measure behaviour.

| Metric | How to Read It | What It Tells You |
|---|---|---|
| Install rate | Installs divided by people who saw the prompt | Whether the prompt comes at the right moment |
| Return visits | Visitors back within 7 or 30 days | Whether it became a habit. Keen users install first so compare with care |
| Offline sessions | Sessions that ran with no network | Whether anyone uses offline support |
| Shell size | Compressed KB with a hard limit in CI | Whether features quietly bloat the frame |

Tag each session so you can split these numbers.

```js
const installed = matchMedia("(display-mode: standalone)").matches || navigator.standalone === true;

track("session_start", {
  installed,
  online: navigator.onLine,
  controlled: Boolean(navigator.serviceWorker?.controller),
});

window.addEventListener("appinstalled", () => track("installed"));
```

Not every browser fires `appinstalled` so count standalone sessions too. Keep offline events in IndexedDB and send them on the next online visit.

Lighthouse is one input and not the goal. It is a lab test and its PWA checks have changed over time. A green score proves little if real users never come back.

---

## 8. A Real Story: The Error Code That Needed a Signal

Anantapur in Rayalaseema is one of the driest districts in Andhra Pradesh and many farms depend on borewells. A solar pump company there serves farms around Dharmavaram and Kadiri. Farmers open its service tools about twice a year when something breaks.

Founder Narasimhulu Vemula paid an agency for a 62 MB Android app. Few farmers kept it. Everyone else got an SMS link to the website. One fix sat in store review for four days during sowing.

Then Eswaramma's pump stopped with code E07. Her borewell sat two kilometres from any signal and the link would not load. She walked to the main road to read the help page and walked back to reset a breaker. Her crop lost a morning of water.

Frontend developer Poojitha Yerrapu argued that people who need a tool twice a year will never keep an app. She added a manifest and a worker over one weekend. The worker cached everything with no update plan. An install prompt covered the first visit. Offline users saw a page that said You are offline. An Ugadi subsidy offer and an old helpline number sat inside the shell for weeks.

Most farmers dismissed the prompt and Eswaramma still had to walk. Poojitha shipped a kill switch and started again.

> 💡 **Step by Step**
> 
> - The manifest stayed and the prompt went away.
> - A new worker shipped with a New version banner and a tested kill switch before any caching.
> - The shell shrank from 324 KB to 142 KB and offers moved to fetched content.
> - The error guide and warranty card for each pump were saved on the phone.
> - The offline page became a My Pump page with a date label.
> - Logout cleared saved data because families share phones.
> - An install card appeared only after a pump was registered.

![Four areas compared across the weekend rollout and the second rollout](../images/progressive-web-apps/story.png)

*Same three ingredients with a plan behind each one.*

Technicians stayed on the native app because it reads controller logs over Bluetooth and uploads them in the background.

Poojitha tracked saved guides opened with no signal. By the next season most farmers cleared common codes at the pump and helpline calls fell.

---

## 9. Audit a Site in JavaScript

This demo models the rollout as a list of checks and audits three fake site configs. Then it works out a shell budget. It needs Node.js 18 or newer and no packages.

```js
const NETWORK = { downKbps: 400, rttMs: 400, setupTrips: 3 };
const PHONE = { jsMsPerKb: 3, cacheReadMs: 40 };
const TARGET_MS = 5000;
const JS_SHARE = 0.7;

const transferMsPerKb = (8 * 1000) / NETWORK.downKbps;
const setupMs = NETWORK.rttMs * NETWORK.setupTrips;
const budgetKb = Math.floor((TARGET_MS - setupMs) / (transferMsPerKb + JS_SHARE * PHONE.jsMsPerKb));

const shellKb = ({ shell }) => shell.html + shell.css + shell.js + shell.font;
const firstVisitMs = (site) => setupMs + shellKb(site) * transferMsPerKb + site.shell.js * PHONE.jsMsPerKb;
const repeatVisitMs = (site) => (site.worker ? PHONE.cacheReadMs + site.shell.js * PHONE.jsMsPerKb : firstVisitMs(site));

const REQUIRED_FIELDS = ["name", "short_name", "start_url", "display"];
const missingFields = ({ manifest }) => REQUIRED_FIELDS.filter((field) => !manifest?.[field]);
const hasIcon = ({ manifest }, size) => Boolean(manifest?.icons?.includes(size));

const STAGES = ["Secure", "Manifest", "Worker", "Caching", "Prompts"];

const CHECKS = [
  { stage: 1, label: "Every page loads over HTTPS", pass: (s) => s.https, fix: "Move the site to HTTPS and redirect plain HTTP" },
  { stage: 1, label: "No mixed content on any page", pass: (s) => !s.mixedContent, fix: "Load every script and image over HTTPS" },
  { stage: 2, label: "Pages link a manifest", pass: (s) => Boolean(s.manifest), fix: "Add a manifest file and link it from every page" },
  { stage: 2, label: "Manifest has its core fields", pass: (s) => missingFields(s).length === 0, fix: (s) => `Add ${missingFields(s).join(" and ")} to the manifest` },
  { stage: 2, label: "Manifest has 192 and 512 icons", pass: (s) => hasIcon(s, 192) && hasIcon(s, 512), fix: "Export the icon at 192 and 512 pixels" },
  { stage: 3, label: "Worker covers the whole site", pass: (s) => s.worker?.scope === "/", fix: "Serve /sw.js from the site root" },
  { stage: 3, label: "/sw.js is sent with no-cache", pass: (s) => s.worker?.cacheControl === "no-cache", fix: "Send Cache-Control: no-cache for /sw.js" },
  { stage: 3, label: "Update banner and kill switch", pass: (s) => s.worker?.updateBanner && s.worker?.killSwitch, fix: "Build a New version banner and test a kill switch" },
  { stage: 3, label: "Offline page shows saved content", pass: (s) => s.offline?.precached && s.offline?.showsSaved, fix: "Precache an offline page that lists saved content" },
  { stage: 4, label: "Each route has its own strategy", pass: (s) => s.caching?.perRoute, fix: "Replace the catch all rule with one rule for each route" },
  { stage: 4, label: "Shell holds no changing content", pass: (s) => s.caching?.leanShell, fix: "Move offers and phone numbers out of the shell" },
  { stage: 4, label: "Logout clears personal caches", pass: (s) => s.caching?.clearOnLogout, fix: "Delete personal caches on logout" },
  { stage: 4, label: "Shell fits the size budget", pass: (s) => shellKb(s) <= budgetKb, fix: (s) => `Cut the shell from ${shellKb(s)} KB to ${budgetKb} KB or less` },
  { stage: 5, label: "Install prompt waits for value", pass: (s) => s.prompts.install === "after value", fix: "Show the install prompt after the user gets value" },
  { stage: 5, label: "Push is never asked on page load", pass: (s) => s.prompts.push !== "on load", fix: "Ask for push only after a useful action" },
];

const SITES = [
  {
    name: "Plain site",
    https: false,
    mixedContent: true,
    manifest: null,
    worker: null,
    offline: null,
    caching: null,
    prompts: { install: "none", push: "none" },
    shell: { html: 20, css: 40, js: 380, font: 60 },
  },
  {
    name: "Half done site",
    https: true,
    mixedContent: false,
    manifest: { name: "Pump Care", short_name: "Pump Care", start_url: "/", display: "standalone", icons: [192, 512] },
    worker: { scope: "/", cacheControl: "no-cache", updateBanner: false, killSwitch: false },
    offline: { precached: true, showsSaved: false },
    caching: { perRoute: false, leanShell: false, clearOnLogout: false },
    prompts: { install: "first visit", push: "none" },
    shell: { html: 14, css: 30, js: 240, font: 40 },
  },
  {
    name: "Finished site",
    https: true,
    mixedContent: false,
    manifest: { name: "Pump Care", short_name: "Pump Care", start_url: "/", display: "standalone", icons: [192, 512] },
    worker: { scope: "/", cacheControl: "no-cache", updateBanner: true, killSwitch: true },
    offline: { precached: true, showsSaved: true },
    caching: { perRoute: true, leanShell: true, clearOnLogout: true },
    prompts: { install: "after value", push: "after action" },
    shell: { html: 8, css: 14, js: 96, font: 24 },
  },
];

const audit = (site) => CHECKS.map((check) => ({ ...check, ok: Boolean(check.pass(site)) }));

const stagesFinished = (results) => {
  let done = 0;
  for (let stage = 1; stage <= STAGES.length; stage++) {
    if (results.some((r) => r.stage === stage && !r.ok)) break;
    done = stage;
  }
  return done;
};

const printAudit = (site) => {
  const results = audit(site);
  const failed = results.filter((r) => !r.ok);
  const done = stagesFinished(results);
  console.log(`\n${site.name}`);
  for (const r of results) {
    const stage = `${r.stage} ${STAGES[r.stage - 1]}`.padEnd(11);
    console.log(`  ${stage} ${r.ok ? "PASS" : "FAIL"}  ${r.label}`);
  }
  console.log(`  Passed ${results.length - failed.length} of ${results.length}. Finished through stage ${done}.`);
  if (!failed.length) {
    console.log("  Fix next: nothing. Watch real user numbers now.");
    return;
  }
  console.log("  Fix next:");
  failed.slice(0, 3).forEach((r, i) => {
    const text = typeof r.fix === "function" ? r.fix(site) : r.fix;
    console.log(`    ${i + 1}. ${text}`);
  });
};

const printBudget = () => {
  console.log("\nShell budget for a low end phone on slow data");
  console.log(`  Network: ${NETWORK.downKbps} kbps and ${NETWORK.rttMs} ms round trips`);
  console.log(`  Setup: ${NETWORK.setupTrips} round trips cost ${setupMs} ms`);
  console.log(`  Transfer: ${transferMsPerKb} ms for each KB`);
  console.log(`  Phone: ${PHONE.jsMsPerKb} ms to run each KB of JavaScript`);
  console.log(`  Target: first paint within ${TARGET_MS} ms`);
  console.log(`  Budget: ${budgetKb} KB compressed when ${JS_SHARE * 100}% is JavaScript\n`);
  console.log(`  ${"Site".padEnd(16)}${"Shell".padEnd(9)}${"First".padEnd(10)}${"Repeat".padEnd(10)}Fits`);
  for (const site of SITES) {
    const kb = shellKb(site);
    const row = [
      site.name.padEnd(16),
      `${kb} KB`.padEnd(9),
      `${firstVisitMs(site)} ms`.padEnd(10),
      `${repeatVisitMs(site)} ms`.padEnd(10),
      kb <= budgetKb ? "yes" : "no",
    ];
    console.log(`  ${row.join("")}`);
  }
};

console.log("PWA readiness audit");
SITES.forEach(printAudit);
printBudget();
```

Save it as pwa_audit.mjs and run `node pwa_audit.mjs` in a terminal.

```plaintext
PWA readiness audit

Plain site
  1 Secure    FAIL  Every page loads over HTTPS
  1 Secure    FAIL  No mixed content on any page
  2 Manifest  FAIL  Pages link a manifest
  2 Manifest  FAIL  Manifest has its core fields
  2 Manifest  FAIL  Manifest has 192 and 512 icons
  3 Worker    FAIL  Worker covers the whole site
  3 Worker    FAIL  /sw.js is sent with no-cache
  3 Worker    FAIL  Update banner and kill switch
  3 Worker    FAIL  Offline page shows saved content
  4 Caching   FAIL  Each route has its own strategy
  4 Caching   FAIL  Shell holds no changing content
  4 Caching   FAIL  Logout clears personal caches
  4 Caching   FAIL  Shell fits the size budget
  5 Prompts   FAIL  Install prompt waits for value
  5 Prompts   PASS  Push is never asked on page load
  Passed 1 of 15. Finished through stage 0.
  Fix next:
    1. Move the site to HTTPS and redirect plain HTTP
    2. Load every script and image over HTTPS
    3. Add a manifest file and link it from every page

Half done site
  1 Secure    PASS  Every page loads over HTTPS
  1 Secure    PASS  No mixed content on any page
  2 Manifest  PASS  Pages link a manifest
  2 Manifest  PASS  Manifest has its core fields
  2 Manifest  PASS  Manifest has 192 and 512 icons
  3 Worker    PASS  Worker covers the whole site
  3 Worker    PASS  /sw.js is sent with no-cache
  3 Worker    FAIL  Update banner and kill switch
  3 Worker    FAIL  Offline page shows saved content
  4 Caching   FAIL  Each route has its own strategy
  4 Caching   FAIL  Shell holds no changing content
  4 Caching   FAIL  Logout clears personal caches
  4 Caching   FAIL  Shell fits the size budget
  5 Prompts   FAIL  Install prompt waits for value
  5 Prompts   PASS  Push is never asked on page load
  Passed 8 of 15. Finished through stage 2.
  Fix next:
    1. Build a New version banner and test a kill switch
    2. Precache an offline page that lists saved content
    3. Replace the catch all rule with one rule for each route

Finished site
  1 Secure    PASS  Every page loads over HTTPS
  1 Secure    PASS  No mixed content on any page
  2 Manifest  PASS  Pages link a manifest
  2 Manifest  PASS  Manifest has its core fields
  2 Manifest  PASS  Manifest has 192 and 512 icons
  3 Worker    PASS  Worker covers the whole site
  3 Worker    PASS  /sw.js is sent with no-cache
  3 Worker    PASS  Update banner and kill switch
  3 Worker    PASS  Offline page shows saved content
  4 Caching   PASS  Each route has its own strategy
  4 Caching   PASS  Shell holds no changing content
  4 Caching   PASS  Logout clears personal caches
  4 Caching   PASS  Shell fits the size budget
  5 Prompts   PASS  Install prompt waits for value
  5 Prompts   PASS  Push is never asked on page load
  Passed 15 of 15. Finished through stage 5.
  Fix next: nothing. Watch real user numbers now.

Shell budget for a low end phone on slow data
  Network: 400 kbps and 400 ms round trips
  Setup: 3 round trips cost 1200 ms
  Transfer: 20 ms for each KB
  Phone: 3 ms to run each KB of JavaScript
  Target: first paint within 5000 ms
  Budget: 171 KB compressed when 70% is JavaScript

  Site            Shell    First     Repeat    Fits
  Plain site      500 KB   12340 ms  12340 ms  no
  Half done site  324 KB   8400 ms   760 ms    no
  Finished site   142 KB   4328 ms   328 ms    yes
```

Here is what each part does.

1. **NETWORK and PHONE.** Assumed numbers for slow data and a cheap phone.
2. **CHECKS.** Fifteen rules in rollout order with a fix for each.
3. **SITES.** Three configs. The half done one matches the weekend rollout.
4. **stagesFinished.** Counts stages from the start and stops at the first gap.
5. **printBudget.** Works out how many KB fit the target and times each shell.

The half done site looks like a PWA yet passes 8 of 15 checks and stops at stage 2. At 400 kbps the finished shell paints in 4328 ms on a first visit and 328 ms on a repeat visit. The model ignores the HTTP cache so the plain site pays in full each time.

Change `downKbps` to 1600 and watch the budget grow.

---

## 10. Common Mistakes

Each failure comes from treating a PWA as a checkbox.

| Failure | What Users See | Fix |
|---|---|---|
| A worker with no update plan | Old code for days with no way to correct it | Ship the banner and kill switch first |
| An install prompt on the first visit | A popup over the page they came for | Wait until they have received value |
| Offline as only an error page | A polite dead end | Show saved content and what still works |
| An app shell that goes stale | Old offers and numbers inside the frame | Keep changing content out and version the shell with each release |

> **Golden Rule**
> 
> Offline support is judged by what people can still get done. An error page in your brand colours is still an error page.

---

## 11. Interview Questions

These check whether you can defend a PWA decision.

| Question | Short Answer |
|---|---|
| What makes a website a PWA? | HTTPS and a manifest and a service worker. |
| What does progressive mean here? | Abilities sit on top and browsers without them still get the site. |
| What is an app shell? | A small cached frame that opens at once while content fills in. |
| How does a shell work with SSR? | Server HTML on the first visit and the cached shell with API data later. |
| When would you pick native? | For deep hardware or constant background work or when the store drives growth. |
| What are the main iOS gaps? | No automatic install prompt and push only after install and little background work. |
| How do you know it worked? | Track install rate and return visits and offline sessions and shell size. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A PWA is a website plus HTTPS and a manifest and a service worker.
- Each ability stands alone and old browsers still get the site.
- The shell holds the frame and content arrives on each visit.
- A PWA suits light users on low storage phones and patchy data.
- Deep hardware and constant background work still need native.
- iOS support lags and keeps changing so check before you promise.
- Roll out one step at a time and measure real behaviour.

The next lesson **Web App Manifest and Installability** goes through the manifest fields and how install prompts work.
