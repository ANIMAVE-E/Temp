# Core Web Vitals

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/core-web-vitals

This lesson opens the Performance module. A faster page starts with numbers that match what a person on a phone feels. Google boiled that down to three questions. Did the main content show up quickly? Did the page answer my tap? And did it stay still? The metrics that answer them are the **Core Web Vitals** and each is judged on real visits.

![LCP for loading and INP for responsiveness and CLS for visual stability with the good line for each](../images/core-web-vitals/overview.png)

*Three questions a user asks and the metric for each.*

You will learn what each vital measures and where its lines sit. Then come field and lab data and collecting vitals from your own users with the `web-vitals` library. A property site in Mohali and a Node demo tie it together.

---

## 1. Understanding Core Web Vitals

These terms come up in every performance discussion.

- **LCP (Largest Contentful Paint):** When the largest image or text block in the viewport has painted.
- **INP (Interaction to Next Paint):** How long the page takes to respond to taps and key presses across a visit.
- **CLS (Cumulative Layout Shift):** A score for how much visible content moves on its own.
- **Field and lab data:** Numbers from real visits versus numbers from one test run on one machine.
- **RUM:** Real user monitoring. Your own script reporting vitals from every visit.
- **CrUX:** The Chrome UX Report. Public field data from Chrome users who share usage statistics.
- **Attribution:** Detail that names the element or interaction behind a number.

> 💡 **Think of It Like This**
> 
> Think about a single screen cinema hall on a Saturday night. You care how long you sit in the dark before the film starts. You care how fast the canteen boy comes when you wave for a samosa. And you hate it when a late family makes your whole row stand up and shift one seat.
> 
> The owner tests the projector in the empty morning hall and finds nothing wrong. Yet the hall is judged by what most of the packed night show felt.
> 
> **Waiting for the film is LCP and waiting for the canteen boy is INP. A shifting row is CLS. The morning test is lab data and the night show is field data.**

---

## 2. The Three Vitals and Their Thresholds

Each vital has two lines. Up to the first is good and past the second is poor. The band between needs improvement.

| Vital | What the User Feels | Good | Needs Improvement | Poor |
|---|---|---|---|---|
| LCP | The main content has appeared | 2.5 s or less | Up to 4 s | Over 4 s |
| INP | The page answered my tap or key | 200 ms or less | Up to 500 ms | Over 500 ms |
| CLS | The page stayed still while I used it | 0.1 or less | Up to 0.25 | Over 0.25 |

Each vital is judged at the **75th percentile** of real page loads with mobile and desktop judged separately. So three of every four phone visits must be good for the page to be good on phones. A page passes only when all three vitals are good.

Why not an average? It blends a laptop on fibre with a cheap phone on a weak signal and describes neither.

INP replaced First Input Delay in March 2024 because FID only timed the wait before the first tap's handler ran.

---

## 3. LCP and the Main Content

LCP is the time from the start of navigation until the largest content element in the viewport paints. Only these kinds of element can win.

- **Images.** An img element or an image inside an SVG.
- **Video posters.** The poster or the first painted frame of a video.
- **Background images.** A CSS background image loaded from a URL but not a gradient.
- **Text blocks.** A heading or paragraph or other block of text.

The browser reports a new candidate each time a larger element paints and the last one wins. Only the part inside the viewport counts toward its size. Reporting stops at the first tap or scroll or key press.

![The LCP candidate moves from the heading to the price block to the main photo. A scroll stops it](../images/core-web-vitals/lcp-candidates.png)

*Larger content replaces the candidate until the first scroll or tap.*

---

## 4. INP and Every Tap

INP watches every tap and click and key press during the visit but not scrolling or hovering. Each interaction is timed until the next frame paints and the time has three parts.

1. **Input delay.** The wait before handlers start because the main thread is busy.
2. **Processing.** The time your event handlers run.
3. **Presentation delay.** Style and layout and paint until the frame reaches the screen.

The slowest interaction becomes the INP of the visit. On busy pages the browser skips one of the slowest for each block of 50 interactions so a single freak tap does not decide it. A visit with no taps has no INP.

![Tapping the Map view totals 332 ms and is the slowest of four so it sets INP](../images/core-web-vitals/inp-visit.png)

*Add the three parts. The slowest interaction is the INP.*

---

## 5. CLS and the Jumping Page

Each unexpected move of visible content gets a layout shift score. It multiplies how much of the viewport the moving content touches by how far it moved. Content filling the top half that drops by a quarter of the screen touches three quarters of it and scores 0.75 times 0.25 or about 0.19.

CLS is not the sum of every shift.

- **Session windows.** Shifts less than one second apart share a window. A window closes after five seconds.
- **Worst window wins.** CLS is the total of the worst window. A long visit with small jumps far apart is not punished.
- **Expected shifts are free.** Shifts within half a second of a tap or key press are ignored. So is movement done with a CSS transform.

![Window 1 totals 0.27. A shift right after a tap is not counted. Window 2 totals 0.08. CLS is 0.27 and not 0.65](../images/core-web-vitals/cls-windows.png)

*Drop the shifts the user caused. The worst window is the CLS.*

---

## 6. Field Data vs Lab Data

The same page can score very differently in each.

| Question | Field Data | Lab Data |
|---|---|---|
| Source | Real visits from CrUX and your own RUM | One run on one machine |
| Devices and networks | Every phone and connection your users have | One simulated phone on one throttled network |
| Interactions | Real taps so INP is measured | Nobody taps so TBT stands in for INP |
| Layout shifts | The whole visit including after scrolling | Only the load |
| Best use | Finding which pages and users suffer | Finding the cause and testing a fix |

Field data decides how Google sees your page. PageSpeed Insights and Search Console show CrUX from a rolling 28 day window and no lab score changes that. A site with little Chrome traffic may get only an origin number or none.

You need both. Field data shows that a problem exists and who has it. Lab data reproduces it and checks a fix before release.

![Field data finds the slow page and the lab reproduces it and checks the fix](../images/core-web-vitals/field-lab.png)

*Field finds it. Lab explains it. Field confirms the fix.*

> **Golden Rule**
> 
> Judge a page by its field data at the 75th percentile on phones. A lab score on your laptop is a debugging tool and not the verdict.

---

## 7. Supporting Metrics

These numbers help explain a vital but are not vitals themselves.

| Metric | What It Measures | Where | How It Feeds a Vital |
|---|---|---|---|
| TTFB (Time to First Byte) | When the first byte of HTML arrives | Field and lab | LCP cannot start before it |
| FCP (First Contentful Paint) | When the first text or image paints | Field and lab | LCP can never come earlier |
| TBT (Total Blocking Time) | Long task time past 50 ms during load | Lab only | Stands in for INP in a lab run |

---

## 8. Measuring Vitals in Your Own App

CrUX says a page is slow but not which element or button. For that you collect field data yourself with the `web-vitals` library from the Chrome team.

```js
import { onCLS, onINP, onLCP } from "web-vitals/attribution";

const queue = new Map();

function pageType() {
  const path = location.pathname;
  if (path.startsWith("/property/")) return "detail";
  if (path.startsWith("/search")) return "search";
  return path === "/" ? "home" : "other";
}

function deviceClass() {
  if (!matchMedia("(pointer: coarse)").matches) return "desktop";
  return (navigator.deviceMemory ?? 8) <= 4 ? "low_end_mobile" : "mobile";
}

function culprit(metric) {
  const a = metric.attribution;
  if (metric.name === "LCP") return { target: a.target, url: a.url, loadDelay: a.resourceLoadDelay, renderDelay: a.elementRenderDelay };
  if (metric.name === "INP") return { target: a.interactionTarget, input: a.inputDelay, processing: a.processingDuration, presentation: a.presentationDelay };
  return { target: a.largestShiftTarget, at: a.largestShiftTime };
}

function record(metric) {
  queue.set(metric.id, {
    name: metric.name,
    value: metric.value,
    rating: metric.rating,
    navigation: metric.navigationType,
    page: pageType(),
    device: deviceClass(),
    network: navigator.connection?.effectiveType ?? "unknown",
    ...culprit(metric),
  });
}

function flush() {
  if (queue.size === 0) return;
  const body = JSON.stringify([...queue.values()]);
  queue.clear();
  if (!navigator.sendBeacon("/rum", body)) fetch("/rum", { method: "POST", body, keepalive: true });
}

onLCP(record);
onINP(record);
onCLS(record);
addEventListener("visibilitychange", () => {
  if (document.visibilityState === "hidden") flush();
});
```

- **Attribution build.** Importing from `web-vitals/attribution` adds the culprit details for a slightly bigger bundle.
- **Keyed by id.** CLS and INP can report again later so keep only the latest value per id.
- **Sent when hidden.** Phones often kill tabs without an unload. `sendBeacon` hands the data to the browser so it survives. The body arrives as plain text for the endpoint to parse.

Attribution turns a number into a fix.

| Vital | Fields | What They Tell You |
|---|---|---|
| LCP | `target` and `url` and the load and render delays | The largest element and its image and whether it was requested late or painted late |
| INP | `interactionTarget` and the three parts | The button touched and which part was slow |
| CLS | `largestShiftTarget` and `largestShiftTime` | The element that moved most and when |

Split every row before reading it. One p75 for the whole site hides the failing page.

| Split | Source | Why It Matters |
|---|---|---|
| Page type | The route such as `/property/:id` | Each template has its own LCP element |
| Device class | Pointer type and `navigator.deviceMemory` | Desktop numbers hide cheap phones |
| Network | `navigator.connection.effectiveType` | 3g and WiFi visits need different fixes |
| Navigation type | `metric.navigationType` | Back forward cache restores are near instant and flatter the numbers |

Device memory and connection exist only in Chromium browsers so the code falls back for the rest.

---

## 9. Why Vitals Matter for a Business

Keep the case honest. Users come first and search comes second.

- **What Good Vitals Give You**: Content appears sooner and taps answer at once. Buttons stay put so people stop tapping the wrong thing. In Google Search vitals feed the page experience signals.
- **What They Cannot Give You**: They never replace relevance. Google says great content can rank with average vitals. Page experience mostly helps when several results are equally useful.

Skip other people's case study numbers. Join your RUM rows with your own conversions and compare visits with good and poor LCP.

---

## 10. The Main Causes and Where This Module Fixes Them

This lesson is the map. Each cause gets a full lesson later in the module.

| Vital | Main Causes | Lesson That Fixes It |
|---|---|---|
| LCP | A slow server and a hero image found late and render blocking files and client rendering | Time to First Byte and First Contentful Paint. Then Largest Contentful Paint Optimization |
| INP | Long tasks and heavy handlers and large DOM updates | Interaction to Next Paint Optimization |
| CLS | Media and ads without reserved space and late inserted content and font swaps | Cumulative Layout Shift Fixes |
| All three | Each release adds weight until the numbers slip | Performance Budgets |

---

## 11. A Real Story: The Listings That Looked Fast on a Laptop

Mohali sits next to Chandigarh and new housing sectors open there every year. Most buyers browse flats on mid range Android phones.

A property listings startup there covers flats and plots in Mohali and Zirakpur and Kharar. SEO lead Ishmeet Randhawa saw Search Console mark most property pages poor on mobile. Product head Gurleen Bajwa asked frontend developer Harshdeep Sekhon to check. His laptop lab run looked fine.

Harshdeep explained that Search Console showed 28 days of real phones while his test was one cold load with nobody tapping.

> 💡 **Step by Step**
> 
> - He shipped a beacon like the one above with page type and device and network on each row.
> - A week later the p75 for each split showed home pages and desktop passing everywhere.
> - Search results failed on phones with INP near 330 ms. Attribution named the Map view button with most time in processing.
> - Property pages failed on phones with LCP near 4.4 s. Attribution named the main gallery photo which the gallery script requested late.
> - The same pages had CLS near 0.27. Attribution named the price block pushed down by a late home loan banner.

![Phone p75 for each page type with the cause attribution named for each failing vital](../images/core-web-vitals/story.png)

*A week of split RUM data turned a vague poor rating into three named causes.*

The team fixed all three over two sprints. Their RUM moved within days while Search Console took about four weeks. Calls about prices jumping under a thumb stopped.

---

## 12. Rate Field Data in JavaScript

This demo rates fixed samples at the 75th percentile. Then it builds CLS from session windows and picks INP from a list of interactions. It needs Node.js 18 or newer.

```js
const THRESHOLDS = { LCP: [2500, 4000], INP: [200, 500], CLS: [0.1, 0.25] };

const FIELD = [
  { page: "home", device: "mobile", LCP: [2000, 3600, 1400, 2300, 1900, 2900, 1700, 2100], INP: [104, 56, 410, 152, 88, 236, 72, 120], CLS: [0.03, 0, 0.12, 0.01, 0.05, 0, 0.2, 0.02] },
  { page: "home", device: "desktop", LCP: [1200, 900, 2600, 1300, 1000, 1800, 1500, 1100], INP: [48, 180, 24, 56, 96, 32, 72, 40], CLS: [0.01, 0, 0.09, 0, 0.02, 0.04, 0.01, 0] },
  { page: "search", device: "mobile", LCP: [2100, 4100, 1500, 2400, 2000, 3000, 1800, 2200], INP: [216, 96, 712, 328, 176, 456, 128, 264], CLS: [0.02, 0, 0.15, 0.03, 0.04, 0.01, 0.08, 0.02] },
  { page: "search", device: "desktop", LCP: [1200, 800, 2800, 1400, 1000, 1900, 1600, 1100], INP: [64, 240, 32, 80, 144, 40, 104, 56], CLS: [0.01, 0, 0.1, 0, 0.02, 0.05, 0.03, 0.01] },
  { page: "detail", device: "mobile", LCP: [3400, 6800, 2600, 4400, 2100, 5200, 3900, 3000], INP: [120, 64, 384, 168, 104, 232, 88, 144], CLS: [0.12, 0.02, 0.44, 0.19, 0.27, 0.05, 0.31, 0.08] },
  { page: "detail", device: "desktop", LCP: [1600, 3500, 1100, 2200, 1500, 2700, 1300, 1800], INP: [56, 208, 24, 88, 72, 40, 120, 48], CLS: [0.04, 0, 0.22, 0.05, 0.02, 0.08, 0.14, 0.01] },
];

const SHIFTS = [
  { at: 1200, value: 0.04, cause: "web font swaps in the title" },
  { at: 1900, value: 0.16, cause: "loan banner lands above the price" },
  { at: 2600, value: 0.07, cause: "gallery grows when the photo loads" },
  { at: 6400, value: 0.3, cause: "amenities open after a tap", recentInput: true },
  { at: 9800, value: 0.05, cause: "similar flats rail loads" },
  { at: 10500, value: 0.03, cause: "rail photos load without a size" },
];

const VISIT_A = [
  { type: "tap", target: "Sort by price", input: 24, processing: 70, presentation: 18 },
  { type: "key", target: "locality box", input: 16, processing: 38, presentation: 10 },
  { type: "key", target: "locality box", input: 12, processing: 36, presentation: 10 },
  { type: "tap", target: "Shortlist", input: 8, processing: 32, presentation: 12 },
  { type: "tap", target: "Map view", input: 40, processing: 250, presentation: 42 },
  { type: "tap", target: "Next page", input: 20, processing: 96, presentation: 30 },
];

const VISIT_B = [
  ...Array.from({ length: 117 }, (_, i) => ({ type: "tap", target: "Next photo", input: 8 + (i % 3) * 4, processing: 24 + (i % 5) * 6, presentation: 12 + (i % 4) * 4 })),
  { type: "tap", target: "Open chat", input: 180, processing: 380, presentation: 80 },
  { type: "tap", target: "Map view", input: 60, processing: 300, presentation: 50 },
  { type: "tap", target: "Map view", input: 40, processing: 262, presentation: 42 },
];

const round = (v) => Math.round(v * 1000) / 1000;
const rate = (name, v) => (v <= THRESHOLDS[name][0] ? "good" : v <= THRESHOLDS[name][1] ? "needs improvement" : "poor");
const fmt = (name, v) => (name === "LCP" ? `${(v / 1000).toFixed(1)} s` : name === "INP" ? `${v} ms` : v.toFixed(2));
const sec = (ms) => `${(ms / 1000).toFixed(1)} s`.padStart(6);

function p75(values) {
  const sorted = [...values].sort((a, b) => a - b);
  return sorted[Math.ceil(sorted.length * 0.75) - 1];
}

function rateField(rows) {
  console.log("Part 1: p75 of real visits for each page and device (8 visits per row)");
  console.log(`  ${"page".padEnd(8)}${"device".padEnd(9)}${"LCP".padEnd(24)}${"INP".padEnd(26)}${"CLS".padEnd(24)}verdict`);
  for (const row of rows) {
    const cells = ["LCP", "INP", "CLS"].map((name) => {
      const v = p75(row[name]);
      return { name, v, rating: rate(name, v) };
    });
    const failing = cells.filter((c) => c.rating !== "good").map((c) => c.name);
    const verdict = failing.length ? `fails on ${failing.join(" and ")}` : "passes";
    const text = cells.map((c, i) => `${fmt(c.name, c.v)} ${c.rating}`.padEnd(i === 1 ? 26 : 24)).join("");
    console.log(`  ${row.page.padEnd(8)}${row.device.padEnd(9)}${text}${verdict}`);
  }
  const detail = rows.find((r) => r.page === "detail" && r.device === "mobile");
  const mean = detail.LCP.reduce((sum, v) => sum + v, 0) / detail.LCP.length;
  console.log(`  detail on mobile: mean LCP ${fmt("LCP", mean)} looks like ${rate("LCP", mean)} but p75 ${fmt("LCP", p75(detail.LCP))} is ${rate("LCP", p75(detail.LCP))}`);
}

function sessionWindows(shifts) {
  const windows = [];
  let current = null;
  for (const s of shifts) {
    if (s.recentInput) {
      s.label = "ignored because it came right after a tap";
      continue;
    }
    const last = current?.shifts.at(-1);
    if (current && s.at - last.at < 1000 && s.at - current.start < 5000) {
      current.shifts.push(s);
      current.total = round(current.total + s.value);
    } else {
      current = { start: s.at, shifts: [s], total: s.value };
      windows.push(current);
    }
    s.label = `window ${windows.length}`;
  }
  return windows;
}

function computeCLS(shifts) {
  console.log("\nPart 2: CLS for one property page visit on a phone");
  const windows = sessionWindows(shifts);
  for (const s of shifts) console.log(`  ${sec(s.at)}  ${s.value.toFixed(2)}  ${s.cause.padEnd(36)}${s.label}`);
  windows.forEach((w, i) => console.log(`  window ${i + 1} from ${sec(w.start).trim()} to ${sec(w.shifts.at(-1).at).trim()} adds up to ${w.total.toFixed(2)}`));
  const sum = round(shifts.reduce((t, s) => t + s.value, 0));
  const cls = Math.max(...windows.map((w) => w.total));
  console.log(`  every shift added together is ${sum.toFixed(2)} but CLS is the worst window: ${cls.toFixed(2)} ${rate("CLS", cls)}`);
}

const latency = (x) => x.input + x.processing + x.presentation;

function pickINP(title, interactions, printAll) {
  console.log(`\n  ${title}`);
  const sorted = [...interactions].sort((a, b) => latency(b) - latency(a));
  const shown = printAll ? interactions : sorted.slice(0, 3);
  for (const x of shown) {
    const name = `${x.type} ${x.target}`.padEnd(19);
    console.log(`    ${name}input ${String(x.input).padStart(3)} + processing ${String(x.processing).padStart(3)} + presentation ${String(x.presentation).padStart(2)} = ${String(latency(x)).padStart(3)} ms`);
  }
  if (!printAll) console.log(`    and ${interactions.length - shown.length} more taps between ${latency(sorted.at(-1))} and ${latency(sorted[3])} ms`);
  const skip = Math.floor(interactions.length / 50);
  const pick = sorted[Math.min(skip, sorted.length - 1)];
  const why = skip ? `${interactions.length} interactions so the ${skip} slowest are skipped` : `${interactions.length} interactions so the slowest one counts`;
  console.log(`    ${why}`);
  console.log(`    INP ${latency(pick)} ms ${rate("INP", latency(pick))} from ${pick.type} ${pick.target}`);
}

rateField(FIELD);
computeCLS(SHIFTS);
console.log("\nPart 3: INP for two visits to the search page on a phone");
pickINP("Visit A: a short visit", VISIT_A, true);
pickINP("Visit B: a long session", VISIT_B, false);
```

Save it as core_web_vitals.mjs and run `node core_web_vitals.mjs` in a terminal.

```plaintext
Part 1: p75 of real visits for each page and device (8 visits per row)
  page    device   LCP                     INP                       CLS                     verdict
  home    mobile   2.3 s good              152 ms good               0.05 good               passes
  home    desktop  1.5 s good              72 ms good                0.02 good               passes
  search  mobile   2.4 s good              328 ms needs improvement  0.04 good               fails on INP
  search  desktop  1.6 s good              104 ms good               0.03 good               passes
  detail  mobile   4.4 s poor              168 ms good               0.27 poor               fails on LCP and CLS
  detail  desktop  2.2 s good              88 ms good                0.08 good               passes
  detail on mobile: mean LCP 3.9 s looks like needs improvement but p75 4.4 s is poor

Part 2: CLS for one property page visit on a phone
   1.2 s  0.04  web font swaps in the title         window 1
   1.9 s  0.16  loan banner lands above the price   window 1
   2.6 s  0.07  gallery grows when the photo loads  window 1
   6.4 s  0.30  amenities open after a tap          ignored because it came right after a tap
   9.8 s  0.05  similar flats rail loads            window 2
  10.5 s  0.03  rail photos load without a size     window 2
  window 1 from 1.2 s to 2.6 s adds up to 0.27
  window 2 from 9.8 s to 10.5 s adds up to 0.08
  every shift added together is 0.65 but CLS is the worst window: 0.27 poor

Part 3: INP for two visits to the search page on a phone

  Visit A: a short visit
    tap Sort by price  input  24 + processing  70 + presentation 18 = 112 ms
    key locality box   input  16 + processing  38 + presentation 10 =  64 ms
    key locality box   input  12 + processing  36 + presentation 10 =  58 ms
    tap Shortlist      input   8 + processing  32 + presentation 12 =  52 ms
    tap Map view       input  40 + processing 250 + presentation 42 = 332 ms
    tap Next page      input  20 + processing  96 + presentation 30 = 146 ms
    6 interactions so the slowest one counts
    INP 332 ms needs improvement from tap Map view

  Visit B: a long session
    tap Open chat      input 180 + processing 380 + presentation 80 = 640 ms
    tap Map view       input  60 + processing 300 + presentation 50 = 410 ms
    tap Map view       input  40 + processing 262 + presentation 42 = 344 ms
    and 117 more taps between 44 and 88 ms
    120 interactions so the 2 slowest are skipped
    INP 344 ms needs improvement from tap Map view
```

Here is what each part does.

1. **FIELD.** Eight visits per page and device as the beacon might send them.
2. **p75 and rate.** Take the value three quarters of the way up and compare it with the two lines.
3. **sessionWindows.** Skips shifts after input and opens a new window after a one second gap or five seconds in all.
4. **pickINP.** Adds the three parts and skips one slow interaction in every 50.

In Part 1 the mean makes a poor LCP look better than it is. Part 2 gives 0.27 and not 0.65 and Part 3 skips the two slowest taps of a long session.

Try these changes yourself.

1. Move the gallery shift from 2600 to 3000 and watch window 1 split.
2. Change 117 to 147 in visit B and see INP turn good.

---

## 13. Common Mistakes

These hide what users really feel.

- Treating a laptop lab score as the verdict.
- Reading one p75 for the whole site instead of one per page and device.
- Using the average instead of the 75th percentile.
- Sending vitals at load and losing the CLS and INP that come later.
- Expecting Search Console to move the day after a fix.

---

## 14. Interview Questions

These check that you can explain and measure the vitals.

| Question | Short Answer |
|---|---|
| What are the three Core Web Vitals? | LCP for loading and INP for responsiveness and CLS for visual stability. |
| Where are the lines? | LCP 2.5 s and 4 s. INP 200 ms and 500 ms. CLS 0.1 and 0.25. |
| Why the 75th percentile? | Most visits including slow ones must be good. An average hides them. |
| How is INP picked? | Each interaction adds input delay and processing and presentation. The slowest counts with one skipped in every 50. |
| Which data does Google use? | CrUX field data over 28 days for mobile and desktop. |
| How do you find what made LCP poor? | RUM with the `web-vitals` attribution build split by page type. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- LCP is loading and good up to 2.5 s.
- INP is responsiveness over the visit and good up to 200 ms.
- CLS is visual stability and good up to 0.1.
- Each is judged at p75 of real visits on mobile and desktop.
- Field data decides and lab data debugs.
- Collect RUM with attribution and split it before you read it.
- Vitals serve users first and search second.

The next lesson **Measuring Performance with Lighthouse** shows how to run a lab test and read its report.
