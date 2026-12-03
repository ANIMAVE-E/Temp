# Resource Hints

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/resource-hints

A browser can only fetch a file once it knows the file exists. Many important files show up late. The web font is named inside the CSS so it waits for the stylesheet. A route chunk is imported by the entry script so it waits for that script. The offers API lives on another origin so its first call also pays for a fresh connection. **Resource hints** tell the browser about this work early. Each one is also a promise of a cost. It spends a socket or bandwidth or a cache slot and a wrong hint spends them on nothing.

![A font inside CSS gets a font preload. A chunk behind a script gets modulepreload. An API on another origin gets preconnect](../images/resource-hints/overview.png)

*Three files the browser finds late and the hint that tells it early.*

This lesson covers every hint with when to use it and what it costs. Then come the three ways to send a hint and how to check hints in DevTools. A litchi store in Muzaffarpur shows what too many hints do and a Node demo times four versions of one page load.

---

## 1. Understanding Resource Hints

These words come up whenever a team adds hints to a page.

- **Resource hint:** A link tag such as `preconnect` or `preload` that asks the browser to start some work early.
- **Origin:** The scheme and host and port of a URL. `api.litchi.example` and `www.litchi.example` are different origins.
- **Connection setup:** The DNS lookup and TCP and TLS handshakes a new origin needs before its first request.
- **Fetch mode:** Whether a request uses CORS. The `crossorigin` attribute sets it on a hint.
- **Early Hints:** A 103 response sent before the real page so the browser can act on hints sooner.

> 💡 **Think of It Like This**
> 
> Think about a mother getting two children ready for a school bus at 7:15. The moment the alarm rings she puts the tawa on the flame. Heating it takes time and that time is out of the way when the dough is ready. If no roti gets made the tawa cools and the gas was wasted.
> 
> She takes the milk packet out of the fridge before anyone asks. Tomorrow's uniform gets ironed at night once today's work is done. She never lights all four burners on a guess because the milk needed right now would wait behind pots nobody wanted.
> 
> **Heating the tawa early is preconnect. Taking out the milk is preload. Ironing tomorrow's uniform is prefetch. Lighting every burner is over hinting and the gas is your user's bandwidth.**

---

## 2. Warming Up Connections

A new origin needs a DNS lookup and two handshakes before the first byte of any request. With a 100 ms round trip on 4G that is often 250 ms or more. Two hints move that work earlier.

```html
<link rel="preconnect" href="https://fonts.litchi.example" crossorigin>
<link rel="preconnect" href="https://api.litchi.example" crossorigin>
<link rel="dns-prefetch" href="https://pay.litchi.example">
```

- **`dns-prefetch`** only looks up the address. It costs almost nothing so use it for an origin needed later such as a payment host.
- **`preconnect`** does the lookup and both handshakes. It costs a socket and some CPU on both ends.
- **Match the fetch mode.** Browsers keep separate connections for requests with and without credentials. Fonts always use CORS so a font origin needs `crossorigin` or the font opens a second connection. The offers call sends no cookies so its preconnect has it too.
- **Keep it to two or three origins.** Each handshake competes with the HTML and CSS for the first round trips.
- **Use it soon.** Chrome closes a preconnected socket that stays idle for about 10 seconds.

---

## 3. Fetching a File Early With preload

A `preload` link downloads one file the current page will need and holds it until the page asks. It suits late files such as a font named in CSS or a background image. **HTML Parsing and the Preload Scanner** showed that plain tags in the HTML are found early anyway.

```html
<link rel="preload" href="https://fonts.litchi.example/brand-400.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="/img/orchard-banner.avif" as="image">
```

- **`as` is required.** It sets the priority and headers and lets the browser match the preload to the real request. Chrome warns in the Console when it is missing or wrong.
- **Fonts need `crossorigin`** even on your own host because font requests always use CORS. The `type` lets a browser skip a format it cannot use.
- **Responsive images need `imagesrcset` and `imagesizes`** matching the image. **Largest Contentful Paint Optimization** preloaded its hero this way with `fetchpriority`.
- **Skip files the parser sees anyway.** A stylesheet in the head gains little. The next lesson goes further and puts the first screen's CSS inside the HTML.

![Without crossorigin the preload runs in no cors mode while the CSS asks in cors mode so the font downloads twice. With it the CSS reuses the preload](../images/resource-hints/crossorigin.png)

*The preload and the real request must agree on the fetch mode.*

ES module chunks get `modulepreload`. It fetches a module and lets the browser parse and compile it early. A browser may fetch its imports too but do not count on that so list each one. Vite writes these links for the entry's imports. **Code Splitting, Lazy Loading and Tree Shaking** showed how the chunks are cut.

```html
<link rel="modulepreload" href="/assets/home-4f2a.js">
<link rel="modulepreload" href="/assets/vendor-91c0.js">
```

---

## 4. Getting Ready for the Next Page

Two tools look one step ahead. They help the next navigation and do nothing for the current one.

```html
<link rel="prefetch" href="/assets/checkout-7b3e.js">

<script type="speculationrules">
{
  "prefetch": [{ "where": { "href_matches": "/boxes/*" }, "eagerness": "moderate" }],
  "prerender": [{ "urls": ["/boxes/shahi-litchi-2kg"], "eagerness": "moderate" }]
}
</script>
```

- **`prefetch`** downloads one file at the lowest priority into the HTTP cache and the browser may skip it. **Route and Data Prefetching** showed how to fetch the next route on hover.
- **Speculation rules** ask the browser to prefetch the HTML of whole pages or prerender them hidden with scripts running. Eagerness sets how strong a signal it needs. Chromium based browsers support them today and support elsewhere varies. A browser that does not know the block ignores it. **Prerendering and Speculation Rules** covers them in depth.

---

## 5. Every Hint Side by Side

Each hint moves a different amount of work ahead of time.

![A DNS prefetch link does the lookup early. preconnect adds TCP and TLS. preload adds the download. prefetch does all three at the lowest priority for a later page](../images/resource-hints/ladder.png)

*More work done early means more waste when the guess is wrong.*

| Hint | What It Does | Priority | When to Use It | Cost If Wrong |
|---|---|---|---|---|
| `dns-prefetch` | Looks up the address | No download | An origin used later on this page | Almost nothing |
| `preconnect` | DNS plus TCP plus TLS | No download | An origin needed in the next few seconds | A socket and CPU |
| `preload` | Downloads one file for this page | Set by `as` and `fetchpriority` | Fonts and CSS images | Bandwidth taken from critical files |
| `modulepreload` | Downloads and prepares a module | Like a module script | Chunks this page runs at once | Bandwidth and parse work |
| `prefetch` | Downloads a file for a later page | Lowest | The next likely navigation | User data on a file never used |
| Speculation prefetch | Fetches the next page's HTML | Browser decides | Links users usually open | One HTML response |
| Speculation prerender | Renders the next page hidden | Browser decides | The page most users open next | A full page load |

> **Golden Rule**
> 
> A hint is a promise that something will be used soon. Hint only what the page needs early and check that each hint gets used.

---

## 6. Three Ways to Send a Hint

The same hint can reach the browser at three moments. Earlier helps only when the hint is right.

![The server sends a 103 at once so the browser gets the CSS and opens sockets while the HTML is built. Then the 200 brings a Link header and the parser reads the link tags](../images/resource-hints/delivery.png)

*Early Hints use the time the server spends building the page.*

1. **Link tags in the head.** The usual way. Put them near the top before scripts and stylesheets.
2. **The HTTP Link header.** It arrives with the response headers before any HTML is parsed. A CDN rule can add it without touching templates.
3. **103 Early Hints.** An interim response sent the moment the request arrives while the server keeps building the page.

```plaintext
HTTP/2 200
content-type: text/html; charset=utf-8
link: <https://fonts.litchi.example>; rel=preconnect; crossorigin
link: <https://fonts.litchi.example/brand-400.woff2>; rel=preload; as=font; type="font/woff2"; crossorigin
```

With Early Hints one request gets two responses.

```plaintext
HTTP/2 103
link: </assets/app.css>; rel=preload; as=style
link: <https://fonts.litchi.example>; rel=preconnect; crossorigin

HTTP/2 200
content-type: text/html; charset=utf-8
link: </assets/app.css>; rel=preload; as=style
```

Chrome acts on `preconnect` and `preload` lines in a 103 for page navigations over HTTP/2 or HTTP/3. Node 18.11 added `res.writeEarlyHints()` and several CDNs can send a 103 for you. The page is not built yet so hint only files every version of it needs.

---

## 7. fetchpriority as a Companion

A hint decides when a request starts. `fetchpriority` nudges how it ranks against other requests. It takes `high` or `low` or `auto` on `img` and `link` and `script` tags.

```html
<link rel="preload" href="/img/orchard-banner.avif" as="image" fetchpriority="high">
<img src="/img/slide-2.avif" fetchpriority="low" alt="Litchi boxes packed in straw">
<script src="/assets/chat.js" async fetchpriority="low"></script>
```

Use `low` for files that must load but can wait such as a hidden carousel slide. Ten high values cancel each other out.

---

## 8. Checking That Hints Worked

A hint nobody checks can quietly cost more than it saves.

1. Open the Network panel with a 4G throttle and add the Priority and Connection ID columns next to Initiator.
2. In Initiator a preloaded file points to its link tag. Two rows for one font with different initiators mean a double download.
3. Priority shows both the first and the final priority when large request rows are on.
4. The Timing tab of the first request to a preconnected origin should show no DNS or initial connection or SSL time.
5. Two connection IDs for one font host point to a `crossorigin` mismatch.
6. Chrome warns in the Console when a preloaded file goes unused for a few seconds after the load event.

---

## 9. A Real Story: The Litchi Sale That Hinted Too Much

Muzaffarpur in north Bihar is known for Shahi litchi and its season lasts only a few weeks from late May. A startup there flies orchard fresh boxes to buyers in Delhi and Mumbai and Bengaluru. Most orders arrive from phones in the first days.

Founder Prabhat Sahni wanted a fast opening day page. Developer Kundan Bharti pasted advice from a blog post into the head. It held preconnects to eight origins including chat and analytics. It held nine preloads for five font weights and two slides and the checkout chunk and a 1200 pixel hero with no `imagesrcset`. The font preload had no `crossorigin`.

On opening morning phone LCP at p75 went from about 2.4 s to about 3.1 s. Frontend lead Juhi Shandilya opened the Network panel on a throttled phone profile.

> 💡 **Step by Step**
> 
> - The brand font had two rows with two connection IDs. Adding `crossorigin` to its preload removed the second download.
> - Phones pulled the 1200 pixel preload and then the 640 pixel file from `srcset`. The img tag already sat in the HTML at high priority so she deleted the preload.
> - Four font weights and both slides showed up as unused preload warnings and went back to normal requests.
> - Chat and analytics load only after cookie consent. Their preconnects wasted sockets and reached those servers before the buyer agreed so she removed them.
> - The payment host got a `dns-prefetch` and the checkout chunk became a prefetch.
> - The server spends about 300 ms reading stock so it now sends the CSS preload and both preconnects as 103 Early Hints.
> - A CI check fails the build when a hint names a file or origin the page no longer uses.

![Before the cleanup there were 8 preconnects and 9 preloads with the font fetched twice. After it there were 2 preconnects and 1 font preload. Phone LCP went from about 3.1 s to about 2.0 s](../images/resource-hints/story.png)

*Fewer hints and each one used.*

By the second week phone LCP sat near 2.0 s and a first visit sent about 430 KB less.

---

## 10. Model a Page Load in JavaScript

This demo models the opening day page with fixed costs. The font is found only after the CSS parses and the offers call only after app.js runs. It needs Node.js 18 or newer and no packages.

```js
const RTT = 100;
const DNS = 50;
const SETUP = DNS + RTT + RTT;
const KB_PER_MS = 0.2;
const HEAD_AT = 450;
const BODY_AT = 500;
const STYLE_MS = 20;
const RUN_MS = 60;
const WEIGHT = { high: 2, low: 1 };

const BASE = [
  { name: "app.css", origin: "page", kb: 28, priority: "high", how: "link tag", found: () => HEAD_AT },
  { name: "app.js", origin: "page", kb: 80, priority: "low", how: "script tag", found: () => HEAD_AT },
  { name: "hero-640.avif", origin: "page", kb: 56, priority: "high", how: "img tag", found: () => BODY_AT },
  { name: "brand-400.woff2", origin: "fonts", kb: 22, priority: "high", how: "inside CSS", found: (s) => s.after(["app.css"], STYLE_MS) },
  { name: "GET /api/offers", origin: "api", kb: 6, priority: "high", serverMs: 120, how: "app.js runs", found: (s) => s.after(["app.css", "app.js"], RUN_MS) },
];

const EXTRA = [
  { name: "brand-300.woff2", origin: "fonts", kb: 22, priority: "high" },
  { name: "brand-500.woff2", origin: "fonts", kb: 22, priority: "high" },
  { name: "brand-600.woff2", origin: "fonts", kb: 22, priority: "high" },
  { name: "brand-700.woff2", origin: "fonts", kb: 22, priority: "high" },
  { name: "slide-2.avif", origin: "page", kb: 70, priority: "low" },
  { name: "slide-3.avif", origin: "page", kb: 70, priority: "low" },
  { name: "checkout.js", origin: "page", kb: 60, priority: "low" },
  { name: "hero-1200.avif", origin: "page", kb: 140, priority: "low" },
];

const CASES = [
  { label: "1 no hints", preconnect: [], preload: [] },
  { label: "2 preconnect fonts and api", preconnect: ["fonts", "api"], preload: [] },
  { label: "3 plus a font preload", preconnect: ["fonts", "api"], preload: ["brand-400.woff2"] },
  { label: "4 over hinted with 9 preloads", preconnect: ["fonts", "api"], preload: ["brand-400.woff2", ...EXTRA.map((r) => r.name)], extra: true },
];

function simulate(c) {
  const list = [...BASE, ...(c.extra ? EXTRA : [])].map((r) => ({
    serverMs: 0,
    ...r,
    used: Boolean(r.found),
    hinted: c.preload.includes(r.name),
    left: r.kb,
    foundAt: null,
    sentAt: null,
    doneAt: null,
  }));
  const byName = new Map(list.map((r) => [r.name, r]));
  const ready = new Map([["page", 0]]);
  for (const origin of c.preconnect) ready.set(origin, HEAD_AT + SETUP);
  const s = {
    after: (names, ms) => {
      const ends = names.map((n) => byName.get(n).doneAt);
      return ends.includes(null) ? null : Math.max(...ends) + ms;
    },
  };
  for (let t = 0; t < 20000 && list.some((r) => r.doneAt === null); t++) {
    for (const r of list) {
      if (r.sentAt !== null) continue;
      const at = r.hinted ? HEAD_AT : r.found(s);
      if (at === null || at > t) continue;
      r.foundAt = at;
      if (!ready.has(r.origin)) ready.set(r.origin, t + SETUP);
      r.sentAt = Math.max(t, ready.get(r.origin));
    }
    const active = list.filter((r) => r.sentAt !== null && r.doneAt === null && r.sentAt + RTT + r.serverMs <= t);
    const total = active.reduce((sum, r) => sum + WEIGHT[r.priority], 0);
    for (const r of active) {
      r.left -= (KB_PER_MS * WEIGHT[r.priority]) / total;
      if (r.left <= 1e-9) r.doneAt = t + 1;
    }
  }
  return list;
}

const num = (v, w) => String(v).padStart(w);

function printCase(c, list) {
  console.log(`\nCase ${c.label}`);
  console.log(`  ${"resource".padEnd(17)}${"origin".padEnd(7)}${"found by".padEnd(12)}${"found".padStart(6)}${"sent".padStart(6)}${"done".padStart(6)}`);
  for (const r of list) {
    const how = r.hinted ? "preload" : r.how;
    console.log(`  ${r.name.padEnd(17)}${r.origin.padEnd(7)}${how.padEnd(12)}${num(r.foundAt, 6)}${num(r.sentAt, 6)}${num(r.doneAt, 6)}`);
  }
  const unused = list.filter((r) => !r.used);
  if (unused.length) {
    const kb = unused.reduce((sum, r) => sum + r.kb, 0);
    console.log(`  ${unused.length} preloaded files and ${kb} KB are not used by the first screen`);
  }
}

console.log("A rough model: a 1.6 Mbps link where CSS, fonts, the hero and the API get twice the share of other files");
console.log(`Round trip ${RTT} ms. A new origin costs DNS ${DNS} + TCP ${RTT} + TLS ${RTT} = ${SETUP} ms`);
console.log(`HTML head read at ${HEAD_AT} ms and the hero img tag seen at ${BODY_AT} ms`);

const rows = [];
for (const c of CASES) {
  const list = simulate(c);
  printCase(c, list);
  const at = (n) => list.find((r) => r.name === n).doneAt;
  rows.push([c.label, at("hero-640.avif"), at("brand-400.woff2"), at("GET /api/offers"), list.reduce((sum, r) => sum + r.kb, 0)]);
}

console.log("\nSummary in ms (rough model)");
console.log(`  ${"case".padEnd(31)}${"hero".padStart(6)}${"font".padStart(6)}${"offers".padStart(8)}${"KB".padStart(6)}`);
for (const [label, hero, font, api, kb] of rows) {
  console.log(`  ${label.padEnd(31)}${num(hero, 6)}${num(font, 6)}${num(api, 8)}${num(kb, 6)}`);
}
```

Save it as hint_timeline.mjs and run `node hint_timeline.mjs` in a terminal.

```plaintext
A rough model: a 1.6 Mbps link where CSS, fonts, the hero and the API get twice the share of other files
Round trip 100 ms. A new origin costs DNS 50 + TCP 100 + TLS 100 = 250 ms
HTML head read at 450 ms and the hero img tag seen at 500 ms

Case 1 no hints
  resource         origin found by     found  sent  done
  app.css          page   link tag       450   450   867
  app.js           page   script tag     450   450  1481
  hero-640.avif    page   img tag        500   500  1127
  brand-400.woff2  fonts  inside CSS     887  1137  1402
  GET /api/offers  api    app.js runs   1541  1791  2041

Case 2 preconnect fonts and api
  resource         origin found by     found  sent  done
  app.css          page   link tag       450   450   867
  app.js           page   script tag     450   450  1481
  hero-640.avif    page   img tag        500   500  1220
  brand-400.woff2  fonts  inside CSS     887   887  1246
  GET /api/offers  api    app.js runs   1541  1541  1791

Case 3 plus a font preload
  resource         origin found by     found  sent  done
  app.css          page   link tag       450   450   894
  app.js           page   script tag     450   450  1481
  hero-640.avif    page   img tag        500   500  1237
  brand-400.woff2  fonts  preload        450   700  1102
  GET /api/offers  api    app.js runs   1541  1541  1791

Case 4 over hinted with 9 preloads
  resource         origin found by     found  sent  done
  app.css          page   link tag       450   450  1573
  app.js           page   script tag     450   450  3321
  hero-640.avif    page   img tag        500   500  2257
  brand-400.woff2  fonts  preload        450   700  1817
  GET /api/offers  api    app.js runs   3381  3381  3646
  brand-300.woff2  fonts  preload        450   700  1817
  brand-500.woff2  fonts  preload        450   700  1817
  brand-600.woff2  fonts  preload        450   700  1817
  brand-700.woff2  fonts  preload        450   700  1817
  slide-2.avif     page   preload        450   450  3221
  slide-3.avif     page   preload        450   450  3221
  checkout.js      page   preload        450   450  3021
  hero-1200.avif   page   preload        450   450  3651
  8 preloaded files and 428 KB are not used by the first screen

Summary in ms (rough model)
  case                             hero  font  offers    KB
  1 no hints                       1127  1402    2041   192
  2 preconnect fonts and api       1220  1246    1791   192
  3 plus a font preload            1237  1102    1791   192
  4 over hinted with 9 preloads    2257  1817    3646   620
```

Here is what each part does.

1. **BASE and EXTRA.** The five files the page needs and the eight extra preloads.
2. **CASES.** Which origins get a preconnect and which files get a preload.
3. **simulate.** Steps one millisecond at a time and shares the link by weight.

Preconnect moves the offers call from 2,041 ms to 1,791 ms because its 250 ms of setup already happened. The font preload brings the font from 1,402 ms to 1,102 ms. The hero pays about 110 ms because the font now shares the link. A right hint still costs something.

Case 4 is the opening morning. The hero lands at 2,257 ms which is twice case 1 and the font is later than with no hints. All of these times come from a rough model and not a browser.

Try these changes yourself.

1. Remove the four extra font weights from EXTRA and see the hero move from 2,257 ms to 1,816 ms.
2. Drop api from the preconnect list in case 3 and watch the offers call slip by 250 ms.

---

## 11. Common Mistakes

These failures show up soon after a team discovers hints.

- Preloading everything so the critical file competes with ten others.
- Preconnecting to eight origins when the first screen calls two.
- A font preload without `crossorigin` that downloads twice. **Font Loading** covers the rest of the font story.
- Preloading a responsive image without `imagesrcset` so phones get the wrong size.
- Stale hints left after a redesign that still name old files and hosts.
- Hints for third party origins that load only after consent. **Third Party Script Impact** covers those scripts.

---

## 12. Interview Questions

These check that you can pick a hint and defend its cost.

| Question | Short Answer |
|---|---|
| How do preconnect and preload differ? | Preconnect sets up a connection. Preload downloads one named file. |
| Why does a font preload need crossorigin? | Fonts use CORS. Without it the modes differ and the font downloads twice. |
| When is `dns-prefetch` enough? | For origins used later since it costs only a lookup. |
| How do preload and prefetch differ? | Preload serves this page. Prefetch serves a later page at the lowest priority. |
| What are 103 Early Hints? | An interim response that lets the browser preload and preconnect while the server builds the page. |
| How do you spot a wasted preload? | Chrome warns in the Console when it goes unused a few seconds after load. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Hints tell the browser about late work early and every hint has a cost.
- `dns-prefetch` looks up a name while `preconnect` also does TCP and TLS.
- A preload needs `as` and a font preload needs `crossorigin`.
- Module chunks for this page get `modulepreload`.
- Prefetch and speculation rules prepare the next page.
- Send hints as link tags or a Link header or 103 Early Hints.
- Check Initiator and Priority and the unused preload warning.

The next lesson **Critical CSS** shows how to inline the styles the first screen needs so it can paint without waiting for a stylesheet.
