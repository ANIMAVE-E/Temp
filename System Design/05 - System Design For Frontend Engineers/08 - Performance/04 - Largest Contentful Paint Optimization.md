# Largest Contentful Paint Optimization

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/largest-contentful-paint-optimization

LCP marks the moment the main content of a page shows up. **Core Web Vitals** covered what can be the LCP element and why the good line sits at 2.5 s. This lesson is about making it faster. A slow LCP is really four parts in a row and each part has its own fixes.

![TTFB comes first. Then load delay and load duration and render delay with the main fixes under each](../images/largest-contentful-paint-optimization/overview.png)

*Find the part that is too large and use the fixes under it.*

You will read the four parts in the field and in DevTools and fix each one. You will also see why the LCP element can change between devices. A resort site in Junagadh and a Node demo tie it together.

---

## 1. Understanding the LCP Breakdown

These terms come up in every LCP fix.

- **LCP resource:** The image file behind the LCP element. A text block has none.
- **Resource load delay:** From the first byte of the HTML until the request for the LCP resource starts.
- **Resource load duration:** From that request start until its last byte arrives.
- **Element render delay:** From that last byte until the element paints.
- **Preload scanner:** A light parser that reads ahead in the HTML and starts downloads early.
- **Fetch priority:** How the browser ranks a request against others. The `fetchpriority` attribute nudges it.

> 💡 **Think of It Like This**
> 
> Think about a Ganesh pandal in your colony on the first evening of the festival. People gather when the gates open and they have come to see the idol.
> 
> The idol can be late in three ways. First the committee calls the tempo only after the lights are up. Next the tempo crawls through traffic with an oversized idol. Then the idol waits behind a curtain for a late guest.
> 
> **Opening the gates is TTFB. Calling the tempo late is load delay and the slow drive is load duration. The curtain is render delay and seeing the idol is LCP.**

---

## 2. The Four Parts of LCP

With an image as the LCP element the time splits into four parts with no gaps between them.

![Time to first byte then resource load delay then resource load duration then element render delay with a rough share for each](../images/largest-contentful-paint-optimization/breakdown.png)

*Four parts in a row. The two delays should stay small.*

| Part | From | To | Rough Share |
|---|---|---|---|
| TTFB | Navigation start | First HTML byte | About 40 percent |
| Load delay | First HTML byte | Image request start | Under 10 percent |
| Load duration | Image request start | Last image byte | About 40 percent |
| Render delay | Last image byte | Element paints | Under 10 percent |

These shares are a guide from the Chrome team and not exact targets. Most time should go to getting the HTML and downloading the image because neither can reach zero. The two delays are pure waiting.

A text LCP has no file to fetch. Its two middle parts read zero and everything after TTFB counts as render delay.

---

## 3. Reading the Breakdown

Field data says which part is slow for real visitors. A lab trace shows why.

```js
import { onLCP } from "web-vitals/attribution";

function pageType() {
  const path = location.pathname;
  if (path === "/") return "home";
  if (path.startsWith("/trips/")) return "trip";
  if (path.startsWith("/resorts/")) return "resort";
  return "other";
}

onLCP(({ value, rating, navigationType, attribution: a }) => {
  const row = {
    value: Math.round(value),
    rating,
    navigationType,
    page: pageType(),
    device: matchMedia("(max-width: 767px)").matches ? "phone" : "desktop",
    target: a.target,
    url: a.url,
    ttfb: Math.round(a.timeToFirstByte),
    loadDelay: Math.round(a.resourceLoadDelay),
    loadDuration: Math.round(a.resourceLoadDuration),
    renderDelay: Math.round(a.elementRenderDelay),
  };
  navigator.sendBeacon("/rum", JSON.stringify(row));
});
```

- **Which element.** `target` is a CSS selector for the LCP element and `url` is its image.
- **Four numbers.** They add up to the LCP value. Take the p75 of each part per page type and device.
- **Another image origin.** It must send `Timing-Allow-Origin` or connection time lands in load duration.

In the lab open the Performance panel with slow phone throttling and record a reload. The Insights sidebar shows an LCP breakdown with the same four parts and older versions call it LCP by phase. The LCP request discovery insight checks that the image is in the first HTML with high priority and no lazy loading.

---

## 4. Fixing Resource Load Delay

Load delay is time when the browser does not know about the hero or has not asked for it yet. Aim for a few tens of milliseconds.

- **Put the URL in the HTML.** The preload scanner finds an `img` tag as soon as its bytes arrive. A CSS background waits for the stylesheet.
- **Add `fetchpriority="high"`.** Chrome starts most images at low priority and holds many back while files in the head load.
- **Never lazy load it.** A lazy image waits for layout and layout waits for the CSS.
- **Do not render it on the client.** The URL then waits for the bundle and its data.
- **Use the page origin.** A separate image host needs its own connection setup. Serve the image CDN under `/img` or add a `preconnect`.

The demo later in this lesson times when each kind of hero is found on a slow phone.

![An img tag in the HTML is found at 740 ms. A CSS background is found at 1159 ms. A hero set by JavaScript is found at 3191 ms](../images/largest-contentful-paint-optimization/discovery.png)

*Same image and same phone. Only where the URL lives changes.*

Here is the hero as it first shipped.

```html
<head>
  <style>.ab-hide { opacity: 0 !important; }</style>
  <script>
    document.documentElement.classList.add("ab-hide");
    setTimeout(() => document.documentElement.classList.remove("ab-hide"), 4000);
  </script>
  <script src="https://ab.vendor.example/ab.js" async></script>
  <link rel="stylesheet" href="/assets/app.css">
  <script src="/assets/app.js" defer></script>
</head>
<body>
  <header class="site-header">...</header>
  <div id="hero-carousel" data-source="/api/hero-slides"></div>
</body>
```

The carousel builds a lazy image from a vendor host after app.js fetches its slides. The inline snippet hides the page until the A/B script runs. Here is the fixed version.

```html
<head>
  <link rel="stylesheet" href="/assets/app.css">
  <script src="/assets/app.js" defer></script>
</head>
<body>
  <header class="site-header">...</header>
  <section class="hero-carousel">
    <img src="/img/gir-lion.jpg?w=640"
         srcset="/img/gir-lion.jpg?w=480 480w, /img/gir-lion.jpg?w=640 640w, /img/gir-lion.jpg?w=1200 1200w"
         sizes="(min-width: 1024px) 1200px, 100vw"
         width="1200" height="675" fetchpriority="high"
         alt="An Asiatic lion resting on a rock in Gir forest">
    <img src="/img/gir-safari.jpg?w=640" loading="lazy" width="1200" height="675" alt="A safari jeep on a forest track">
  </section>
</body>
```

The first slide is plain HTML on the page origin at high priority while later slides stay lazy. If the hero cannot be an `img` tag in the first HTML then preload it with the same responsive values.

```html
<link rel="preload" as="image" href="/img/gir-lion.jpg?w=640"
      imagesrcset="/img/gir-lion.jpg?w=480 480w, /img/gir-lion.jpg?w=640 640w, /img/gir-lion.jpg?w=1200 1200w"
      imagesizes="(min-width: 1024px) 1200px, 100vw"
      fetchpriority="high">
```

Values for `imagesrcset` and `imagesizes` that differ from the image can fetch two files. **Resource Hints** covers preload and preconnect.

> **Golden Rule**
> 
> Make the LCP image findable in the first HTML and ask for it at high priority. No later fix wins back time lost before the request starts.

---

## 5. Fixing Resource Load Duration

Once the request starts it is mostly bytes on a slow pipe.

- **Right size it.** Give `srcset` several widths and `sizes` the real layout width. A phone 360 pixels wide should never pull a 1600 pixel photo.
- **Use AVIF or WebP.** They are often far smaller than JPEG at similar quality.
- **Compress.** A lower quality setting often looks the same.
- **Use an image CDN.** It resizes and picks the format from the `Accept` header.
- **Cache it.** Versioned URLs with a long `Cache-Control` lifetime load from disk next time.

**Image Optimization** covers formats and quality in depth.

---

## 6. Fixing Element Render Delay

Render delay means the file is ready but something holds the paint back.

- **Blocking CSS and scripts.** Nothing paints until head stylesheets and sync scripts finish. **Critical CSS** shows how to inline what the first screen needs.
- **A heading waiting for a web font.** During a font block period the text stays invisible and invisible text does not count. **Font Loading** covers swap and preloading.
- **A/B and personalization snippets.** Many hide the page with `opacity: 0` and nothing at zero opacity can be LCP. Pick the variant on the server. **Third Party Script Impact** covers these scripts.
- **Hydration gates.** Some carousels hide every slide until their JavaScript starts. The first slide should show from HTML and CSS alone.
- **Long tasks.** A frame cannot paint while the main thread is busy with a long task.
- **Text or image.** A text LCP skips the download and needs only CSS and its font. Pick it when it serves users and not to please the metric.

---

## 7. When the LCP Element Changes

The LCP element is whatever is largest during that visit. It can change with the device and the page.

- **Carousels.** A later slide that paints larger before the first tap takes over.
- **Cookie banners.** On a narrow phone a long consent paragraph can be the largest text block. Drawn late by a script it becomes a slow LCP.
- **Headings on phones.** If the photo shrinks or hides on small screens the heading wins.
- **Blurry placeholders.** Chrome skips images with very little detail so LCP waits for the real photo.

Find it in field data by counting the `target` values from the beacon for each page type and device.

![On a laptop the home page LCP is the lion photo in 95 percent of visits. On a phone it is the photo or the cookie banner text. On a trip page on a phone it is mostly the heading](../images/largest-contentful-paint-optimization/lcp-varies.png)

*One page can crown a different LCP element on each device.*

Then make each template predictable.

- One clear hero that stays the largest thing at every width.
- The same element on every device with `picture` for art direction.
- The hero in the server HTML with its width and height given.
- A static first slide and banners smaller than the hero.
- No fade in from zero opacity on the hero.

LCP covers only the first load today so route changes inside a single page app report no new LCP.

---

## 8. Symptom and Cause and Fix

Use this table when one part of the breakdown stands out.

| Symptom | Likely Cause | Fix |
|---|---|---|
| Large load delay and the hero found late | URL set by a script or in CSS | An img tag in the HTML or a preload |
| Large load delay though found early | Low priority or lazy loading | fetchpriority high and no lazy |
| Load delay includes a connection | Image on another origin | A page origin path or preconnect |
| Large load duration | Oversized JPEG and no srcset | Right sized modern format from an image CDN |
| Render delay ends with the stylesheet | Blocking CSS or sync scripts | Inline critical CSS and defer scripts |
| Render delay equals a fixed timeout | A/B snippet hiding the page | Pick the variant on the server |
| Render delay lines up with a long task | Hydration or heavy script work | Show the hero first and split the task |

---

## 9. A Real Story: The Lion Photo That Showed Up Last

Junagadh sits at the foot of Girnar hill about ninety minutes by road from Sasan Gir. Gir is the last wild home of the Asiatic lion and opens to visitors in mid October.

A startup there books resorts and guided trips around Gir. Founder Rutvik Kotadiya runs ads that land on pages with a big lion photo on top. Growth lead Foram Dobariya saw phone visitors leave within seconds and Search Console marked the pages poor for LCP. Frontend developer Chirag Sojitra had built the hero as a client rendered carousel.

> 💡 **Step by Step**
> 
> - He shipped the LCP beacon with the four parts and the element selector.
> - A week later home page phone visits near the p75 took about 5.1 s. Load delay was 2.4 s of it because the carousel fetched its slides first.
> - On many first visits the LCP was the cookie banner text drawn late by the consent script.
> - He moved the first slide into the server HTML with high priority and no lazy loading. Images moved under `/img` as AVIF and WebP.
> - Render delay then jumped to about a second. An A/B test hid the page until its script loaded so the team moved it to the edge.
> - The banner became a short bar in the HTML. On trip pages the heading was the LCP and its font got swap and a preload.

![Home page LCP on phones fell from 5.1 s to 1.7 s as load delay fell from 2.4 s to 0.1 s](../images/largest-contentful-paint-optimization/story.png)

*Finding the hero early and sending fewer bytes did most of the work.*

Foram stopped seeing the lion pop in after the rest of the page.

---

## 10. Model the Fixes in JavaScript

This demo models the Junagadh home page on a slow phone. Downloads share the network by priority. A new origin costs three round trips and low priority requests wait while the stylesheet loads. It needs Node.js 18 or newer and no packages.

```js
const RTT = 150;
const KB_PER_MS = 0.2;
const TTFB = 700;
const SCAN_MS = 40;
const STYLE_MS = 20;
const LAYOUT_MS = 30;
const RENDER_MS = 20;
const PAINT_MS = 10;
const BUNDLE_RUN_MS = 600;
const AB_RUN_MS = 60;
const AB_TIMEOUT = 4000;
const WEIGHT = { high: 4, low: 1 };
const LINES = [2500, 4000];

const AS_SHIPPED = {
  found: "js",
  lazy: true,
  priority: "low",
  imageOrigin: "img.vendor.example",
  image: { label: "1600 px JPEG", kb: 420 },
  abHides: true,
};

const FIXES = [
  ["hero img in the HTML and not lazy", { found: "html", lazy: false }],
  ["fetchpriority high on the hero", { priority: "high" }],
  ["hero served from the same origin", { imageOrigin: "self" }],
  ["right sized AVIF from srcset", { image: { label: "640 px AVIF", kb: 48 } }],
  ["A/B test decided on the server", { abHides: false }],
];

function resources(page) {
  const list = [
    { name: "html", kb: 24, origin: "self", priority: "high", found: () => TTFB - RTT },
    { name: "app.css", kb: 50, origin: "self", priority: "high", found: () => TTFB + 5 },
    { name: "app.js", kb: 260, origin: "self", priority: "low", found: () => TTFB + 5 },
  ];
  if (page.abHides) list.push({ name: "ab.js", kb: 45, origin: "ab.vendor.example", priority: "low", found: () => TTFB + 5 });
  if (page.found === "js") list.push({ name: "api", kb: 3, origin: "self", priority: "high", found: (s) => s.bundleRan() });
  list.push({ name: "hero", kb: page.image.kb, origin: page.imageOrigin, priority: page.priority, found: (s) => heroFound(page, s) });
  return list.map((r) => ({ ...r, left: r.kb, foundAt: null, requestAt: null, doneAt: null }));
}

function heroFound(page, s) {
  const css = s.done("app.css");
  if (page.found === "css") return css === null ? null : css + STYLE_MS;
  if (page.found === "js") {
    const api = s.done("api");
    return api === null ? null : api + RENDER_MS + (page.lazy ? LAYOUT_MS : 0);
  }
  if (!page.lazy) return TTFB + SCAN_MS;
  return css === null ? null : css + LAYOUT_MS;
}

function simulate(page) {
  const list = resources(page);
  const byName = new Map(list.map((r) => [r.name, r]));
  const connReady = new Map([["self", 0]]);
  const done = (name) => byName.get(name)?.doneAt ?? null;
  const runStart = () => (done("app.js") === null || done("html") === null ? null : Math.max(done("app.js"), done("html")));
  const s = { done, bundleRan: () => (runStart() === null ? null : runStart() + BUNDLE_RUN_MS) };
  for (let t = 0; t < 20000 && list.some((r) => r.doneAt === null); t++) {
    const tight = done("app.css") === null;
    for (const r of list) {
      if (r.requestAt !== null) continue;
      const at = r.found(s);
      if (at === null || at > t) continue;
      r.foundAt = at;
      const inFlight = list.filter((x) => x !== r && x.requestAt !== null && x.doneAt === null).length;
      if (tight && r.priority === "low" && inFlight >= 2) continue;
      if (!connReady.has(r.origin)) connReady.set(r.origin, t + 3 * RTT);
      r.requestAt = Math.max(t, connReady.get(r.origin));
    }
    const active = list.filter((r) => r.requestAt !== null && r.doneAt === null && r.requestAt + RTT <= t);
    const total = active.reduce((sum, r) => sum + WEIGHT[r.priority], 0);
    for (const r of active) {
      r.left -= (KB_PER_MS * WEIGHT[r.priority]) / total;
      if (r.left <= 1e-9) r.doneAt = t + 1;
    }
  }
  const hero = byName.get("hero");
  const ab = done("ab.js");
  const unhide = page.abHides ? Math.min(ab + AB_RUN_MS, AB_TIMEOUT) : 0;
  const gates = [["nothing", hero.doneAt], ["app.css", done("app.css")], ["ab.js unhiding the page", unhide]];
  const [blocker, paint] = gates.reduce((a, b) => (b[1] > a[1] ? b : a));
  const lcp = paint + PAINT_MS;
  return {
    found: hero.foundAt,
    ttfb: TTFB,
    loadDelay: hero.requestAt - TTFB,
    loadTime: hero.doneAt - hero.requestAt,
    renderDelay: lcp - hero.doneAt,
    lcp,
    blocker,
  };
}

const rate = (v) => (v <= LINES[0] ? "good" : v <= LINES[1] ? "needs improvement" : "poor");
const num = (v, w = 6) => String(Math.round(v)).padStart(w);

function ladder() {
  let page = AS_SHIPPED;
  const rows = [["as shipped", page]];
  FIXES.forEach(([label, change], i) => {
    page = { ...page, ...change };
    rows.push([`${i + 1} ${label}`, page]);
  });
  return rows;
}

function partOne(finalPage) {
  console.log("Part 1: where the hero URL lives (everything else as in the final page)");
  console.log(`  ${"hero URL".padEnd(26)}${"found".padStart(6)}${"load delay".padStart(12)}${"LCP".padStart(7)}`);
  const ways = [["img tag in the HTML", { found: "html" }], ["CSS background image", { found: "css", priority: "low" }], ["set by JavaScript", { found: "js" }]];
  for (const [label, change] of ways) {
    const r = simulate({ ...finalPage, ...change });
    console.log(`  ${label.padEnd(26)}${num(r.found)}${num(r.loadDelay, 12)}${num(r.lcp, 7)}`);
  }
}

function partTwo(rows) {
  console.log("\nPart 2: the four parts of LCP after each fix (slow phone, times in ms)");
  console.log(`  ${"page".padEnd(38)}${"TTFB".padStart(6)}${"load delay".padStart(12)}${"load time".padStart(11)}${"render delay".padStart(14)}${"LCP".padStart(7)}  rating`);
  let last;
  for (const [label, page] of rows) {
    const r = simulate(page);
    console.log(`  ${label.padEnd(38)}${num(r.ttfb)}${num(r.loadDelay, 12)}${num(r.loadTime, 11)}${num(r.renderDelay, 14)}${num(r.lcp, 7)}  ${rate(r.lcp)}`);
    console.log(`      ${page.image.label} found at ${r.found} ms and the paint waited on ${r.blocker}`);
    last = r;
  }
  return last;
}

function partThree(r) {
  console.log(`\nPart 3: the final ${r.lcp} ms split against the rough guide`);
  const parts = [["TTFB", r.ttfb, "about 40"], ["load delay", r.loadDelay, "under 10"], ["load time", r.loadTime, "about 40"], ["render delay", r.renderDelay, "under 10"]];
  for (const [name, v, guide] of parts) console.log(`  ${name.padEnd(13)}${num(v)} ms ${num(Math.round((v / r.lcp) * 100), 4)} percent   guide ${guide} percent`);
}

const rows = ladder();
partOne(rows.at(-1)[1]);
partThree(partTwo(rows));
```

Save it as lcp_breakdown.mjs and run `node lcp_breakdown.mjs` in a terminal.

```plaintext
Part 1: where the hero URL lives (everything else as in the final page)
  hero URL                   found  load delay    LCP
  img tag in the HTML          740          40   1355
  CSS background image        1159         459   1799
  set by JavaScript           3191        2491   3591

Part 2: the four parts of LCP after each fix (slow phone, times in ms)
  page                                    TTFB  load delay  load time  render delay    LCP  rating
  as shipped                               700        3196       2250            10   6156  poor
      1600 px JPEG found at 3446 ms and the paint waited on nothing
  1 hero img in the HTML and not lazy      700         889       3142            10   4741  poor
      1600 px JPEG found at 740 ms and the paint waited on nothing
  2 fetchpriority high on the hero         700         490       3000            10   4200  poor
      1600 px JPEG found at 740 ms and the paint waited on nothing
  3 hero served from the same origin       700          40       3124            10   3874  needs improvement
      1600 px JPEG found at 740 ms and the paint waited on nothing
  4 right sized AVIF from srcset           700          40        605          1095   2440  good
      640 px AVIF found at 740 ms and the paint waited on ab.js unhiding the page
  5 A/B test decided on the server         700          40        605            10   1355  good
      640 px AVIF found at 740 ms and the paint waited on nothing

Part 3: the final 1355 ms split against the rough guide
  TTFB            700 ms   52 percent   guide about 40 percent
  load delay       40 ms    3 percent   guide under 10 percent
  load time       605 ms   45 percent   guide about 40 percent
  render delay     10 ms    1 percent   guide under 10 percent
```

Here is what each part does.

1. **AS_SHIPPED and FIXES.** The first page and five changes applied in order.
2. **heroFound.** When the hero URL becomes known for each kind of hero.
3. **simulate.** Steps one millisecond at a time and shares the network by weight.
4. **gates.** The paint waits for the image and the stylesheet and the unhide from ab.js.

Part 1 isolates discovery. The same AVIF paints at 1355 ms from an img tag and at 3591 ms when a script sets it. A CSS background cannot take `fetchpriority` so it loads at low priority.

In Part 2 three fixes cut load delay from 3196 ms to 40 ms. The AVIF then cuts the download and render delay jumps from 10 ms to 1095 ms because the hidden page was there all along. At the end TTFB is the largest part and **Time to First Byte and First Contentful Paint** covers it. Real browsers are smarter but the order of the bottlenecks holds.

Try these changes yourself.

1. Set AB_TIMEOUT to 1500 and watch render delay drop to 165 ms in step 4.
2. Add `priority: "low"` to the last fix and watch load delay climb to 439 ms.
3. Give app.css 150 KB and see the stylesheet become the render delay.

---

## 11. Common Mistakes

These keep LCP slow after a lot of work.

- Letting a plugin lazy load every image including the hero.
- Setting high fetch priority on many images so none stands out.
- Shrinking the image while the request still starts two seconds late.
- Reading one LCP for the whole site when each template has its own element.

> **Golden Rule**
> 
> Fix the largest part first and then read the breakdown again. A fix in one part often uncovers the next one.

---

## 12. Interview Questions

These check that you can split LCP and fix each part.

| Question | Short Answer |
|---|---|
| What are the four parts of LCP? | TTFB and resource load delay and resource load duration and element render delay. |
| What does a healthy split look like? | Roughly 40 percent each for TTFB and load duration and under 10 percent for each delay. It is a guide. |
| Why is a CSS background hero slow? | The browser finds it only after the stylesheet downloads and styles apply. |
| When do you preload the hero? | When it cannot be an img tag in the first HTML. Match imagesrcset and imagesizes to the image. |
| The image arrived early but LCP is late. What do you check? | Blocking CSS and scripts and page hiding snippets and hydration and long tasks. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- LCP is TTFB plus load delay plus load duration plus render delay.
- As a rough guide each delay stays under 10 percent.
- Read the parts with the `web-vitals` attribution build and the DevTools LCP breakdown.
- Cut load delay with an img tag in the HTML at high priority on the page origin and never lazy.
- Cut load duration with right sized AVIF or WebP and an image CDN and caching.
- Cut render delay by removing blocking CSS and hidden page snippets and long tasks.
- Find the LCP element per template and keep it predictable.

The next lesson **Interaction to Next Paint Optimization** moves from loading to how quickly the page answers a tap.
