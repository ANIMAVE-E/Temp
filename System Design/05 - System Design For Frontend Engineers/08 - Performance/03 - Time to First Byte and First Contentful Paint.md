# Time to First Byte and First Contentful Paint

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/time-to-first-byte-and-first-contentful-paint

**Time to First Byte** or TTFB is when the first byte of the HTML reaches the browser. **First Contentful Paint** or FCP is when the first text or image shows on the screen. Neither one is a Core Web Vital. Yet LCP can never come before them so a slow start drags down everything after it.

![The parts of TTFB on top and the causes of the gap up to FCP below](../images/time-to-first-byte-and-first-contentful-paint/overview.png)

*Everything before the first byte is TTFB. Everything after it and before the first paint is the FCP gap.*

This lesson splits TTFB into parts and shows what a frontend team can fix in each. Then it closes the gap up to FCP. An online music school in Tiruchirappalli ties it together.

---

## 1. Understanding TTFB and FCP

These terms come up whenever people talk about the start of a page load.

- **TTFB:** The time from navigation start until the HTML response begins to arrive. Redirects and connection setup and server time all count.
- **FCP:** The time until the browser first paints text or an image or a drawn canvas.
- **Navigation Timing API:** The browser API that stores a timestamp for each step of the page request in one `PerformanceNavigationTiming` entry.
- **Edge cache:** A CDN copy of a response near the visitor. A miss goes back to your origin.
- **`Server-Timing`:** A header that tells page JavaScript facts such as the cache result.

> 💡 **Think of It Like This**
> 
> Think about calling your broadband provider when the internet stops. The number on an old bill has moved so you dial again. A menu asks for your language and city. Then you wait on hold until an agent says hello.
> 
> Even then she opens three slow screens before she mentions a cable cut nearby. On a good day a recorded message names the outage at once.
> 
> **The moved number is a redirect. The menu is DNS and connection setup and the hold is server time. Hello is TTFB. The slow screens are render blocking files and hearing about the cut is FCP. The recorded message is a CDN cache hit.**

---

## 2. What TTFB Measures

TTFB starts when the user taps a link and ends when the response starts to arrive. Steps before the server sees the real request count too.

![A tap at time 0 then redirect hops and the worker step and DNS and TCP and TLS and the request until responseStart](../images/time-to-first-byte-and-first-contentful-paint/nav-timing.png)

*Each part of TTFB starts at a field of the navigation entry.*

Each part has its own fields and its own usual suspect.

| Part | Navigation Timing Fields | What Usually Makes It Slow |
|---|---|---|
| Waiting | 0 to `workerStart` or `fetchStart` | Redirect hops and browser start up |
| Redirects | `redirectStart` to `redirectEnd` when every hop stays on one origin | http to https to www to a locale path |
| Worker and cache | `workerStart` or `fetchStart` to `domainLookupStart` | A stopped service worker that has to boot |
| DNS | `domainLookupStart` to `connectStart` | A new host name or a slow resolver |
| TCP and TLS | `connectStart` to `connectEnd` | A cold connection on a high latency network |
| Request | `connectEnd` to `responseStart` | A cache miss and slow origin work |

As a guide aim for a TTFB near 0.8 s or less at the 75th percentile of real visits. Above roughly 1.8 s it is usually called poor. **Core Web Vitals** explained why p75 is used. Treat TTFB as a diagnostic that explains a slow FCP or LCP and not as a score of its own.

---

## 3. Reading the Parts in the Browser

This function turns the navigation entry into the parts above. Paste it into the DevTools console.

```js
function breakdown(nav) {
  const waitEnd = nav.workerStart || nav.fetchStart;
  const tlsAt = nav.secureConnectionStart || nav.connectEnd;
  return {
    redirects: nav.redirectEnd - nav.redirectStart,
    waiting: waitEnd,
    workerAndCache: nav.domainLookupStart - waitEnd,
    dns: nav.connectStart - nav.domainLookupStart,
    tcp: tlsAt - nav.connectStart,
    tls: nav.connectEnd - tlsAt,
    request: nav.responseStart - nav.connectEnd,
    ttfb: nav.responseStart,
    cache: nav.serverTiming?.find((s) => s.name === "cdn-cache")?.description ?? "unknown",
  };
}

console.table(breakdown(performance.getEntriesByType("navigation")[0]));
```

- **The parts add up.** Together they equal TTFB and redirects sit inside waiting.
- **Redirects can hide.** If a hop changes origin the browser reports the redirect fields as zero. The time still shows inside waiting.
- **Reused connections read zero.** An open connection skips DNS and TCP and TLS.
- **The cache result needs a header.** Many CDNs can send `Server-Timing: cdn-cache; desc=HIT` and the page reads it from `serverTiming`.

---

## 4. Frontend Levers for TTFB

Much of TTFB is decided before any server code runs. These levers belong to the frontend team.

| Lever | What It Removes | How |
|---|---|---|
| Link the final URL | Redirect hops | Ads point at the final https URL and HSTS skips the http hop. |
| Cache the HTML at the edge | The trip to the origin | Pages that look the same for everyone send `Cache-Control: public, s-maxage=300`. |
| Keep public pages cacheable | Misses you never meant | No `Set-Cookie` on public pages and no ad parameters in the cache key. |
| Build static pages ahead | Server work per request | SSG and ISR pages wait on the edge as ready files. |
| Stream the HTML | The wait for the whole page | The head and first screen leave while slow data loads. |
| Keep the service worker quick | Worker boot time | Turn on navigation preload or narrow the worker scope. |

**Streaming SSR and Suspense** and **Service Worker Routing and Precaching** cover the last two levers. A `preconnect` link warms a connection to another origin and a **103 Early Hints** reply sends preload hints while the origin still builds the page. **Resource Hints** covers both.

Slow database queries are backend problems. Measure them and hand the numbers over.

> **Golden Rule**
> 
> Count redirects and cache misses before you blame the server. They are often most of a slow TTFB and the frontend team can fix both.

---

## 5. What FCP Measures

FCP is the moment the screen stops being blank. As a guide aim for roughly 1.8 s or less at p75. Past about 3 s it is usually called poor.

FCP always includes TTFB because nothing can paint before the HTML lands. The useful number is the gap between the two. These are the usual fillers.

- **Render blocking CSS.** Every stylesheet in the head must arrive before the first paint. One on another origin adds a full connection setup.
- **Sync scripts in the head.** A classic script stops the parser until it downloads and runs.
- **Invisible web font text.** During a block period text stays hidden until the font lands and hidden text does not count.
- **A heavy document.** Big inline JSON ahead of the first heading pushes content further down.
- **A client only shell.** A page that ships only `<div id="root"></div>` paints nothing until the bundle runs and often fetches data too.

The two numbers together tell you where to look first.

- **Good TTFB and Slow FCP**: The start is fine so look at the head. Count stylesheets and sync scripts and check whether text waits for a font.
- **Slow TTFB and Slow FCP**: Fix the start first. No head change can paint before the HTML lands. Check redirects and the cache result and the worker.

---

## 6. Frontend Levers for FCP

Each cause has a matching fix. Later lessons go deep on some so here they get one line each.

- **Inline small critical CSS.** Put the few KB that style the first screen in a style tag and load the rest without blocking. **Critical CSS** shows how to pick them.
- **Unblock scripts.** App code gets `defer` and independent third party code gets `async`.
- **Let text show early.** `font-display: swap` paints fallback text at once. **Font Loading** covers the rest.
- **Send real HTML.** Server render or prerender the first screen.
- **Keep the head small.** Move big inline data below the content.

Here is the head of a course page before the fix.

```html
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Veena Classes for Children</title>
  <link rel="stylesheet" href="https://fonts.example.com/css?family=Mukta">
  <link rel="stylesheet" href="/assets/app.css">
  <script src="https://widgets.example.com/currency.js"></script>
  <script src="/assets/app.js"></script>
</head>
```

Two stylesheets and two classic scripts hold the paint and two of them need their own connection. Here is the same head after the fix.

```html
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Veena Classes for Children</title>
  <style>
    @font-face { font-family: Mukta; src: url("/fonts/mukta-600.woff2") format("woff2"); font-weight: 600; font-display: swap; }
    body { margin: 0; font-family: Mukta, system-ui, sans-serif; color: #1a1a1a; }
    .hero { padding: 24px 16px; }
    .hero h1 { font-size: 28px; line-height: 1.2; }
    .trial-button { display: inline-block; padding: 12px 20px; background: #8a5a00; color: #fff; }
  </style>
  <link rel="stylesheet" href="/assets/app.css" media="print" onload="this.media='all'">
  <script src="/assets/app.js" defer></script>
  <script src="https://widgets.example.com/currency.js" async></script>
</head>
```

Only first screen rules stay inline. The full stylesheet loads as print and switches to all when it lands. The font is self hosted with swap and neither script holds the parser anymore.

![Three heads with the same TTFB of 838 ms. FCP lands at 2058 ms then 1691 ms then 1085 ms](../images/time-to-first-byte-and-first-contentful-paint/head-fix.png)

*Same TTFB. Each blocking file removed pulls FCP closer to it.*

---

## 7. Measuring Both in the Field and the Lab

Field data tells you who is slow and lab data tells you why. **Measuring Performance with Lighthouse** covered the lab side. This section adds only what is special about TTFB and FCP.

```js
import { onFCP, onTTFB } from "web-vitals/attribution";

const rows = [];

function cacheResult() {
  const nav = performance.getEntriesByType("navigation")[0];
  return nav?.serverTiming?.find((s) => s.name === "cdn-cache")?.description ?? "unknown";
}

function base(metric) {
  return {
    name: metric.name,
    value: Math.round(metric.value),
    page: location.pathname.split("/")[1] || "home",
    network: navigator.connection?.effectiveType ?? "unknown",
    cache: cacheResult(),
  };
}

onTTFB((metric) => {
  const a = metric.attribution;
  rows.push({ ...base(metric), waiting: a.waitingDuration, workerAndCache: a.cacheDuration, dns: a.dnsDuration, connection: a.connectionDuration, request: a.requestDuration });
});

onFCP((metric) => {
  const a = metric.attribution;
  rows.push({ ...base(metric), firstByte: a.timeToFirstByte, afterFirstByte: a.firstByteToFCP, loadState: a.loadState });
});

addEventListener("visibilitychange", () => {
  if (document.visibilityState !== "hidden" || rows.length === 0) return;
  navigator.sendBeacon("/rum", JSON.stringify(rows.splice(0)));
});
```

- **FCP attribution** splits FCP into `timeToFirstByte` and `firstByteToFCP`. The second number is the gap you fix in the head.
- **Country** comes from the CDN geo header at the `/rum` endpoint.

Split the rows before you read a single p75.

| Split | Why It Matters |
|---|---|
| Country | Distance to the origin sets the cost of each miss and hop |
| Network | Each connection step takes several times longer on 4G than on fibre |
| Cache hit or miss | A hit and a miss can differ by a second |
| Page type | Logged in pages skip the edge cache by design |
| Navigation type | Back forward cache restores and prerendered pages report a TTFB near zero |

The cache split matters most. If hits take 0.2 s and misses take 1.3 s then a miss rate above one in four puts the 75th percentile visit on a miss.

![Eight sorted visits. With two misses the sixth visit is a hit and with three misses it is a miss](../images/time-to-first-byte-and-first-contentful-paint/miss-rate.png)

*One extra miss in eight moves the p75 from 0.2 s to 1.3 s.*

In the lab the DevTools Network panel shows each redirect as its own row and the Timing tab splits the rest. Test from the visitor's country with a tool such as WebPageTest and read the cache header on every run.

---

## 8. Common Causes at a Glance

Keep this table close when a TTFB or FCP alert fires.

| Cause | Metric It Hurts | Fix |
|---|---|---|
| Redirect chain before the real page | TTFB and all later metrics | Link the final URL and add HSTS |
| A miss on a page that is the same for everyone | TTFB | Cache the HTML at the edge |
| A cookie or ad parameter on public pages | TTFB through misses | Drop the cookie and strip the parameters from the cache key |
| A stylesheet on another origin | FCP | Inline critical CSS and self host the font |
| A classic script in the head | FCP | Add `defer` or `async` |
| A font with a block period | FCP | Use `font-display: swap` |
| A page that ships an empty root div | FCP | Server render the first screen |

---

## 9. A Real Story: The Veena Course Page That Waited in New Jersey

An online music school in Tiruchirappalli teaches veena and vocal lessons over video. Most students are children of Tamil families in the US and Singapore.

Founder Padmini Srinivasan ran ads for a free trial lesson. Marketing lead Sowmya Ramalingam saw that most US visitors left before the page showed anything. Frontend developer Saravanan Ilango opened it from his desk in Trichy and it loaded in under a second. His test ran close to the Mumbai origin on a warm cache.

> 💡 **Step by Step**
> 
> - He shipped the field snippet with the cache result and the country.
> - A week later US visitors had a p75 TTFB of 2.2 s against 0.9 s in India. Their course pages missed the edge cache 64 percent of the time.
> - Every ad click carried its own `gclid` or `utm` value so the CDN saw a new URL each time. The pages also set a session cookie.
> - The ads pointed at `http://example.in` which hopped to https and www and `/en-us/`. He linked the final URL and turned on HSTS.
> - A service worker built for class notes handled every page. He scoped it to the notes pages.
> - He inlined critical CSS with a self hosted swap font and made the currency script async.

![Before and after numbers for TTFB in the US and Singapore and India plus the miss rate and FCP on phones](../images/time-to-first-byte-and-first-contentful-paint/story.png)

*Most of the win came from removing hops and misses and not from faster servers.*

Not one line of server code changed.

---

## 10. Model TTFB and FCP in JavaScript

This demo splits five fake loads like the ones in the story and finds the p75. Then it models FCP and shows how the miss rate moves the p75. It needs Node.js 18 or newer and no packages.

```js
const LINES = { TTFB: [800, 1800], FCP: [1800, 3000] };
const PAINT_MS = 40;

const hit = [{ name: "cdn-cache", description: "HIT" }];
const miss = [{ name: "cdn-cache", description: "MISS" }];

const LOADS = [
  {
    label: "redirect chain",
    where: "India phone on 4G",
    rtt: 120,
    kbPerMs: 0.25,
    nav: { redirectStart: 0, redirectEnd: 0, workerStart: 0, fetchStart: 1152, domainLookupStart: 1152, connectStart: 1152, secureConnectionStart: 1152, connectEnd: 1152, requestStart: 1154, responseStart: 1282, serverTiming: hit },
  },
  {
    label: "cold connection",
    where: "India phone on weak 4G",
    rtt: 200,
    kbPerMs: 0.15,
    nav: { redirectStart: 0, redirectEnd: 0, workerStart: 0, fetchStart: 6, domainLookupStart: 8, connectStart: 218, secureConnectionStart: 420, connectEnd: 622, requestStart: 624, responseStart: 838, serverTiming: hit },
  },
  {
    label: "CDN hit",
    where: "India laptop on fibre",
    rtt: 25,
    kbPerMs: 1.25,
    nav: { redirectStart: 0, redirectEnd: 0, workerStart: 0, fetchStart: 4, domainLookupStart: 5, connectStart: 19, secureConnectionStart: 45, connectEnd: 71, requestStart: 72, responseStart: 104, serverTiming: hit },
  },
  {
    label: "CDN miss",
    where: "US laptop on WiFi",
    rtt: 30,
    kbPerMs: 1.25,
    nav: { redirectStart: 0, redirectEnd: 0, workerStart: 0, fetchStart: 5, domainLookupStart: 6, connectStart: 30, secureConnectionStart: 61, connectEnd: 92, requestStart: 93, responseStart: 1240, serverTiming: miss },
  },
  {
    label: "slow service worker",
    where: "India phone on 4G",
    rtt: 130,
    kbPerMs: 0.25,
    nav: { redirectStart: 0, redirectEnd: 0, workerStart: 14, fetchStart: 12, domainLookupStart: 440, connectStart: 440, secureConnectionStart: 572, connectEnd: 704, requestStart: 706, responseStart: 868, serverTiming: hit },
  },
];

const FILES = {
  "app.css": { kb: 48, newOrigin: false, runMs: 0 },
  "fonts.css": { kb: 2, newOrigin: true, runMs: 0 },
  "currency.js": { kb: 36, newOrigin: true, runMs: 140 },
};

const HEADS = [
  { name: "as shipped", htmlKb: 22, blocking: ["app.css", "fonts.css", "currency.js"] },
  { name: "script deferred", htmlKb: 22, blocking: ["app.css", "fonts.css"] },
  { name: "critical CSS inlined", htmlKb: 31, blocking: [] },
];

const HIT_MS = [100, 125, 150, 175, 200];
const MISS_MS = [1150, 1250, 1350, 1450];

const rate = (metric, v) => (v <= LINES[metric][0] ? "good" : v <= LINES[metric][1] ? "needs improvement" : "poor");
const num = (v, w = 5) => String(Math.round(v)).padStart(w);

function p75(values) {
  const sorted = [...values].sort((a, b) => a - b);
  return sorted[Math.ceil(sorted.length * 0.75) - 1];
}

function breakdown(nav) {
  const waitEnd = nav.workerStart || nav.fetchStart;
  const tlsAt = nav.secureConnectionStart || nav.connectEnd;
  return {
    redirects: nav.redirectEnd - nav.redirectStart,
    waiting: waitEnd,
    workerAndCache: nav.domainLookupStart - waitEnd,
    dns: nav.connectStart - nav.domainLookupStart,
    tcp: tlsAt - nav.connectStart,
    tls: nav.connectEnd - tlsAt,
    request: nav.responseStart - nav.connectEnd,
    ttfb: nav.responseStart,
    cache: nav.serverTiming?.find((s) => s.name === "cdn-cache")?.description ?? "unknown",
  };
}

function fileCost(name, load) {
  const f = FILES[name];
  const setup = f.newOrigin ? 3 * load.rtt : 0;
  return setup + load.rtt + Math.round(f.kb / load.kbPerMs) + f.runMs;
}

function fcp(load, head, ttfb) {
  const costs = [{ name: "html", ms: Math.round(head.htmlKb / load.kbPerMs) }, ...head.blocking.map((name) => ({ name, ms: fileCost(name, load) }))];
  const slowest = costs.reduce((a, b) => (b.ms > a.ms ? b : a));
  return { value: ttfb + slowest.ms + PAINT_MS, slowest };
}

const COLS = [["waiting", 8], ["worker", 7], ["dns", 6], ["tcp", 6], ["tls", 6], ["request", 8], ["TTFB", 6]];

function partOne() {
  console.log("Part 1: TTFB split into parts for five page loads (times in ms)");
  console.log(`  ${"load".padEnd(20)}${COLS.map(([h, w]) => h.padStart(w)).join("")}  cache  ${"rating".padEnd(19)}where`);
  const rows = LOADS.map((load) => ({ load, b: breakdown(load.nav) }));
  for (const { load, b } of rows) {
    const values = [b.waiting, b.workerAndCache, b.dns, b.tcp, b.tls, b.request, b.ttfb];
    const cells = values.map((v, i) => num(v, COLS[i][1])).join("");
    console.log(`  ${load.label.padEnd(20)}${cells}  ${b.cache.padEnd(5)}  ${rate("TTFB", b.ttfb).padEnd(19)}${load.where}`);
  }
  const first = rows[0].b;
  console.log(`  redirect chain: the redirect fields read ${first.redirects} because the hops changed origin so all ${first.waiting} ms sits inside waiting`);
  const value = p75(rows.map((r) => r.b.ttfb));
  console.log(`  p75 TTFB across the five loads: ${value} ms ${rate("TTFB", value)}`);
  return rows;
}

function partTwo(rows) {
  console.log(`\nPart 2: FCP as TTFB plus the slowest of the HTML and each blocking file plus ${PAINT_MS} ms to paint`);
  console.log(`  ${"load".padEnd(20)}  TTFB  ${HEADS.map((h) => ` ${h.name}`.padEnd(25)).join("")}`.trimEnd());
  const columns = HEADS.map(() => []);
  for (const { load, b } of rows) {
    const cells = HEADS.map((head, i) => {
      const r = fcp(load, head, b.ttfb);
      columns[i].push(r.value);
      return `${num(r.value)} by ${r.slowest.name}`.padEnd(25);
    });
    console.log(`  ${load.label.padEnd(20)}${num(b.ttfb, 6)}  ${cells.join("")}`.trimEnd());
  }
  const p = columns.map((c) => p75(c));
  console.log(`  ${"p75".padEnd(20)}${num(p75(rows.map((r) => r.b.ttfb)), 6)}  ${p.map((v) => `${num(v)} ${rate("FCP", v)}`.padEnd(25)).join("")}`.trimEnd());
  console.log(`  the redirect chain is the slowest in every column because no head change can paint before TTFB`);
}

function partThree() {
  console.log("\nPart 3: how the cache miss rate moves p75 TTFB over 20 visits");
  console.log(`  hits take ${HIT_MS[0]} to ${HIT_MS.at(-1)} ms and misses take ${MISS_MS[0]} to ${MISS_MS.at(-1)} ms`);
  for (const misses of [2, 4, 5, 6, 10]) {
    const visits = Array.from({ length: 20 }, (_, i) => (i < misses ? MISS_MS[i % MISS_MS.length] : HIT_MS[i % HIT_MS.length]));
    const value = p75(visits);
    const kind = MISS_MS.includes(value) ? "miss" : "hit";
    const share = `${(misses / visits.length) * 100} percent`.padEnd(11);
    console.log(`  miss rate ${share} p75 ${num(value)} ms  ${rate("TTFB", value).padEnd(18)} the p75 visit is a ${kind}`);
  }
}

const rows = partOne();
partTwo(rows);
partThree();
```

Save it as ttfb_fcp.mjs and run `node ttfb_fcp.mjs` in a terminal.

```plaintext
Part 1: TTFB split into parts for five page loads (times in ms)
  load                 waiting worker   dns   tcp   tls request  TTFB  cache  rating             where
  redirect chain          1152      0     0     0     0     130  1282  HIT    needs improvement  India phone on 4G
  cold connection            6      2   210   202   202     216   838  HIT    needs improvement  India phone on weak 4G
  CDN hit                    4      1    14    26    26      33   104  HIT    good               India laptop on fibre
  CDN miss                   5      1    24    31    31    1148  1240  MISS   needs improvement  US laptop on WiFi
  slow service worker       14    426     0   132   132     164   868  HIT    needs improvement  India phone on 4G
  redirect chain: the redirect fields read 0 because the hops changed origin so all 1152 ms sits inside waiting
  p75 TTFB across the five loads: 1240 ms needs improvement

Part 2: FCP as TTFB plus the slowest of the HTML and each blocking file plus 40 ms to paint
  load                  TTFB   as shipped               script deferred          critical CSS inlined
  redirect chain        1282   2086 by currency.js      1810 by fonts.css        1446 by html
  cold connection        838   2058 by currency.js      1691 by fonts.css        1085 by html
  CDN hit                104    413 by currency.js       246 by fonts.css         169 by html
  CDN miss              1240   1569 by currency.js      1402 by fonts.css        1305 by html
  slow service worker    868   1712 by currency.js      1436 by fonts.css        1032 by html
  p75                   1240   2058 needs improvement   1691 good                1305 good
  the redirect chain is the slowest in every column because no head change can paint before TTFB

Part 3: how the cache miss rate moves p75 TTFB over 20 visits
  hits take 100 to 200 ms and misses take 1150 to 1450 ms
  miss rate 10 percent  p75   200 ms  good               the p75 visit is a hit
  miss rate 20 percent  p75   200 ms  good               the p75 visit is a hit
  miss rate 25 percent  p75   200 ms  good               the p75 visit is a hit
  miss rate 30 percent  p75  1150 ms  needs improvement  the p75 visit is a miss
  miss rate 50 percent  p75  1250 ms  needs improvement  the p75 visit is a miss
```

Here is what each part does.

1. **LOADS.** Five fake entries with real field names.
2. **fileCost.** Three round trips to open a new origin and one for the request plus download and run time.
3. **fcp.** TTFB plus the slowest blocking file plus 40 ms to paint.
4. **partThree.** Twenty visits with a growing share of misses.

The redirect chain reads zero in its redirect fields and still waits 1152 ms. No head change helps it because nothing paints before its TTFB. Deferring the script and inlining critical CSS cut the p75 FCP from 2058 ms to 1305 ms. In Part 3 the p75 jumps from a hit to a miss between 25 and 30 percent.

Try it yourself. Set the `responseStart` of the CDN miss to 140 and watch the p75 TTFB.

---

## 11. Common Mistakes

These hide a slow start or send the team after the wrong fix.

- Testing TTFB from your own city on a warm cache.
- Reading one p75 TTFB without splitting it by cache result.
- Trusting the redirect fields when a chain crosses origins.
- Blaming the server for a slow FCP when TTFB is fine.

> **Golden Rule**
> 
> Fix TTFB from the outside in. Remove redirects and misses first and only then look at server time.

---

## 12. Interview Questions

These check that you can measure the start of a page load and explain it.

| Question | Short Answer |
|---|---|
| What does TTFB measure? | Navigation start until the HTML starts arriving. Redirects and the worker and DNS and connection and server time all count. |
| What is a good TTFB? | Roughly 0.8 s at p75 of real visits. |
| Why can redirect time read zero? | The browser hides it when a hop changes origin. The time shows up as waiting. |
| Why does the CDN miss rate matter for p75? | Once more than a quarter of visits miss the 75th percentile visit pays the full origin trip. |
| TTFB is good but FCP is poor. Where do you look? | The head. Blocking CSS and sync scripts and hidden font text and a client only shell. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- TTFB runs from navigation start to the first byte of the HTML with a p75 target near 0.8 s.
- It splits into waiting and worker and DNS and connection and request time.
- Redirects and cache misses and slow workers are frontend fixes. Slow queries belong to the backend.
- FCP is the first text or image paint with a p75 target near 1.8 s.
- The gap between them lives in the head. Unblock CSS and scripts and fonts and send real HTML.
- Split field data by country and network and cache result.

The next lesson **Largest Contentful Paint Optimization** picks up after FCP and works on the largest element on the screen.
