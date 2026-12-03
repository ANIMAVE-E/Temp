# Critical CSS

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/critical-css

The browser will not paint until every stylesheet in the head has downloaded and parsed. A big site wide stylesheet blocks it even when the page uses a tenth of the rules. **Critical CSS** is the fix. You inline only the rules the first screen needs in a style tag and load the rest without blocking.

![One blocking sheet makes the first paint wait for 90 KB of CSS. With critical CSS inline the first screen paints at once and the full sheet follows](../images/critical-css/overview.png)

*The first screen stops waiting for styles it never uses.*

This lesson covers what counts as critical and how to load the rest and keep it small. A Saharanpur store shows the fix and a Node demo models the first paint. **CSSOM and Render Blocking CSS** already explained why stylesheets block.

---

## 1. Understanding Critical CSS

A few terms carry this whole topic.

- **Critical CSS:** The rules needed to style what the user sees before scrolling.
- **Above the fold:** What shows on first load at a given viewport size.
- **Inline style block:** CSS inside a `style` tag in the HTML.
- **Async stylesheet:** One that downloads without holding the first paint.
- **FCP:** First Contentful Paint. The moment the first text or image appears.

> 💡 **Think of It Like This**
> 
> Guests ring the doorbell on a Sunday evening and the house is a mess. You do not clean every room while they wait outside. You tidy the drawing room in two minutes and open the door. The rest waits until after tea.
> 
> Dumping every box into the drawing room would only slow you down. And that room needs tidying again before every visit.
> 
> **The drawing room is the first screen and tidying it is critical CSS. The other rooms are the full stylesheet. Tidying before every visit is inline CSS sent with every page.**

---

## 2. What Counts as Critical

Critical means the rules for content above the fold. The fold is fuzzy and moves with every screen size, so teams pick a few viewports and inline the union.

![A phone shows the header and hero and the top of one card. A laptop adds the nav bar and filter sidebar. Large desktops show two rows of cards](../images/critical-css/fold.png)

*One inline block serves every device, so it covers the union.*

| Inline Now | Load Later |
|---|---|
| Base styles and the reset | Footer and reviews |
| Header and navigation | Modals and the cart drawer |
| Hero layout with fixed sizes | Hover and animation rules |
| The first row of content | Styles for other routes |
| Font family names with fallbacks | Print styles and unused framework rules |

---

## 3. Loading the Rest Without Blocking

The full sheet must still arrive without holding the first paint. A common trick links it as print and switches it to all once it loads.

```html
<style>
  body { margin: 0; font-family: "Mukta", system-ui, sans-serif; }
  .hero { height: 420px; background: #f4ead8; }
</style>
<link rel="stylesheet" href="/css/site.4f2a.css" media="print" onload="this.media='all'; this.onload=null">
<noscript><link rel="stylesheet" href="/css/site.4f2a.css"></noscript>
```

![A print link downloads without blocking and then switches to all. A noscript link covers scripts being off](../images/critical-css/swap.png)

*The noscript link keeps the page styled without JavaScript.*

A second pattern uses `preload` and turns the link into a stylesheet when it lands. It fetches at high priority, so it can compete with the hero image.

```html
<link rel="preload" href="/css/site.4f2a.css" as="style" onload="this.onload=null; this.rel='stylesheet'">
<noscript><link rel="stylesheet" href="/css/site.4f2a.css"></noscript>
```

**Resource Hints** covered how `preload` and its `as` value work.

> **Golden Rule**
> 
> Inline only what the first screen needs and keep everything else off the critical path. Always keep the noscript fallback.

---

## 4. Keep the Inline Block Small

A new connection cannot send much at once. TCP starts with a small window that carries roughly 14 KB compressed in the first round trip. It is a rough guide.

![The critical set alone paints after one round trip. A 63.5 KB inline block needs three and a 90 KB sheet needs four after its request](../images/critical-css/rounds.png)

*Bytes before the fold set the number of round trips.*

- Inline CSS has no cache entry of its own. Every page view downloads it again.
- An external sheet is cached once and later pages get it free.

---

## 5. Tools That Extract It

Real sites extract critical rules with tools in one of two ways.

- **Build Time Extraction**: A headless browser opens each built page at chosen viewports and keeps rules that match visible elements. The `critical` package works this way.
- **Styles Collected per Page**: Server rendered CSS in JS gathers the styles of rendered components into a style tag. CSS Modules split CSS per route so each page links only its own file.

```js
import { generate } from "critical";

await generate({
  base: "dist/",
  src: "index.html",
  target: "index.html",
  inline: true,
  dimensions: [{ width: 360, height: 740 }, { width: 1366, height: 768 }],
});
```

---

## 6. Measuring the Win

Measure before and after on a throttled phone profile.

1. Record FCP in the lab and then at p75 from real users.
2. Reload with the Coverage panel open and do not scroll. Used bytes show the true critical share.
3. Check that the render blocking audit in Lighthouse no longer lists the sheet. **Measuring Performance with Lighthouse** explained that report.

---

## 7. A Real Story: The Carved Furniture Store That Painted Late

Saharanpur in western Uttar Pradesh is known for wood carving. A small store there sells carved sheesham tables and jharokha mirrors online. Most visits come from Instagram ads on phones.

Founder Rizwan Mirza saw many ad clicks leave before a single table appeared. Developer Gulnaz Parveen found a 90 KB theme sheet blocking every page with about 90 percent unused on the home page.

> 💡 **Step by Step**
> 
> - Her first try inlined 60 KB. FCP barely moved and every page got heavier.
> - The `critical` package at 360 and 1366 wide gave about 9 KB of rules.
> - The full sheet moved to the print swap with a noscript link.
> - The open phone menu flashed unstyled. Frontend lead Sapna Chauhan added its rule to the forced list.
> - Extraction now runs on every build so the rules never go stale.

Phone FCP at p75 fell from about 2.9 s to about 1.7 s.

---

## 8. Model the First Paint in JavaScript

This demo keeps the rules above the fold on phone or desktop and models FCP for three setups. It needs Node.js 18 or newer and no packages.

```js
const RTT = 150;
const KB_PER_MS = 0.2;
const ROUND_CAP = KB_PER_MS * RTT;
const FIRST_ROUND = 14;
const TTFB = 600;
const PARSE_MS_PER_KB = 0.5;
const PAINT_MS = 40;
const HTML_TO_FOLD = 3.5;

const RULES = [
  { name: "base and reset", kb: 1.2, phone: true, desktop: true },
  { name: "layout container", kb: 0.5, phone: true, desktop: true },
  { name: "header and logo", kb: 1.1, phone: true, desktop: true },
  { name: "phone menu button", kb: 0.6, phone: true, desktop: false },
  { name: "desktop nav bar", kb: 1.3, phone: false, desktop: true },
  { name: "hero banner", kb: 1.8, phone: true, desktop: true },
  { name: "first row of cards", kb: 1.5, phone: true, desktop: true },
  { name: "filter sidebar", kb: 1.2, phone: false, desktop: true },
  { name: "rest of the grid", kb: 2.6, phone: false, desktop: false },
  { name: "reviews", kb: 3.4, phone: false, desktop: false },
  { name: "footer", kb: 1.9, phone: false, desktop: false },
  { name: "cart drawer", kb: 4.2, phone: false, desktop: false },
  { name: "checkout pages", kb: 9.8, phone: false, desktop: false },
  { name: "account pages", kb: 7.5, phone: false, desktop: false },
  { name: "blog pages", kb: 6.1, phone: false, desktop: false },
  { name: "print styles", kb: 1.5, phone: false, desktop: false },
  { name: "unused framework", kb: 44.0, phone: false, desktop: false },
];

const sum = (list) => Math.round(list.reduce((s, r) => s + r.kb, 0) * 10) / 10;
const yn = (v) => (v ? "yes" : "no");

function deliver(kb, window) {
  let left = kb;
  let w = window;
  let ms = 0;
  while (left > 1e-9) {
    const send = Math.min(w, ROUND_CAP, left);
    left -= send;
    ms += left > 1e-9 ? RTT : send / KB_PER_MS;
    w *= 2;
  }
  return ms;
}

const fullKb = sum(RULES);
const phoneKb = sum(RULES.filter((r) => r.phone));
const desktopKb = sum(RULES.filter((r) => r.desktop));
const critical = RULES.filter((r) => r.phone || r.desktop);
const criticalKb = sum(critical);

console.log("CSS rules in KB after gzip");
console.log(`  ${"rule".padEnd(20)}${"KB".padStart(6)}${"phone".padStart(7)}${"desktop".padStart(9)}${"critical".padStart(10)}`);
for (const r of RULES) {
  console.log(`  ${r.name.padEnd(20)}${r.kb.toFixed(1).padStart(6)}${yn(r.phone).padStart(7)}${yn(r.desktop).padStart(9)}${yn(r.phone || r.desktop).padStart(10)}`);
}
console.log(`\nFull sheet ${fullKb} KB. Phone fold ${phoneKb} KB. Desktop fold ${desktopKb} KB.`);
console.log(`Critical set for both ${criticalKb} KB or ${Math.round((criticalKb / fullKb) * 100)} percent of the sheet`);
const first = Math.round((HTML_TO_FOLD + criticalKb) * 10) / 10;
console.log(`HTML to the fold ${HTML_TO_FOLD} KB plus inline CSS ${criticalKb} KB = ${first} KB against the 14 KB guide: ${first <= FIRST_ROUND ? "fits" : "too big"}`);

console.log(`\nRough model: 1.6 Mbps and ${RTT} ms RTT. HTML first byte at ${TTFB} ms.`);
console.log(`The first round carries ${FIRST_ROUND} KB and the window doubles up to ${ROUND_CAP} KB per round.`);
console.log(`CSS parse ${PARSE_MS_PER_KB} ms per KB and layout plus paint ${PAINT_MS} ms.`);

const CASES = [
  { label: "full blocking sheet", inline: 0, blocking: fullKb },
  { label: "critical inline plus async rest", inline: criticalKb, blocking: 0 },
  { label: "over inlined at 60 KB", inline: 60, blocking: 0 },
];

function fcp(c, cached) {
  const html = deliver(HTML_TO_FOLD + c.inline, FIRST_ROUND);
  let ready = TTFB + html;
  if (c.blocking && !cached) ready = Math.max(ready, TTFB + RTT + deliver(c.blocking, FIRST_ROUND * 2));
  return Math.round(ready + (c.inline + c.blocking) * PARSE_MS_PER_KB + PAINT_MS);
}

console.log(`\n  ${"case".padEnd(34)}${"inline KB".padStart(10)}${"first page".padStart(12)}${"next page".padStart(11)}`);
for (const c of CASES) {
  console.log(`  ${c.label.padEnd(34)}${c.inline.toFixed(1).padStart(10)}${`${fcp(c, false)} ms`.padStart(12)}${`${fcp(c, true)} ms`.padStart(11)}`);
}
```

Save it as critical_css.mjs and run `node critical_css.mjs` in a terminal.

```plaintext
CSS rules in KB after gzip
  rule                    KB  phone  desktop  critical
  base and reset         1.2    yes      yes       yes
  layout container       0.5    yes      yes       yes
  header and logo        1.1    yes      yes       yes
  phone menu button      0.6    yes       no       yes
  desktop nav bar        1.3     no      yes       yes
  hero banner            1.8    yes      yes       yes
  first row of cards     1.5    yes      yes       yes
  filter sidebar         1.2     no      yes       yes
  rest of the grid       2.6     no       no        no
  reviews                3.4     no       no        no
  footer                 1.9     no       no        no
  cart drawer            4.2     no       no        no
  checkout pages         9.8     no       no        no
  account pages          7.5     no       no        no
  blog pages             6.1     no       no        no
  print styles           1.5     no       no        no
  unused framework      44.0     no       no        no

Full sheet 90.2 KB. Phone fold 6.7 KB. Desktop fold 8.6 KB.
Critical set for both 9.2 KB or 10 percent of the sheet
HTML to the fold 3.5 KB plus inline CSS 9.2 KB = 12.7 KB against the 14 KB guide: fits

Rough model: 1.6 Mbps and 150 ms RTT. HTML first byte at 600 ms.
The first round carries 14 KB and the window doubles up to 30 KB per round.
CSS parse 0.5 ms per KB and layout plus paint 40 ms.

  case                               inline KB  first page  next page
  full blocking sheet                      0.0     1296 ms     703 ms
  critical inline plus async rest          9.2      708 ms     708 ms
  over inlined at 60 KB                   60.0     1078 ms    1078 ms
```

Here is what each part does.

1. **RULES.** Gzipped size and fold flags per rule.
2. **deliver.** Rounds that start at 14 KB and double up to the link speed.
3. **fcp.** Waits for the HTML and any blocking sheet then adds parse and paint.

The critical set is 10 percent of the sheet and fits the first round. FCP falls from 1296 ms to 708 ms. The 60 KB block costs 1078 ms on every page while the cached sheet nearly catches up on the next page. It is a rough model and not a browser.

---

## 9. Common Mistakes

Critical CSS fails in a few familiar ways.

- **A missed rule.** One element flashes as raw HTML and then jumps. That is a flash of unstyled content.
- **Layout shift when the full sheet arrives.** Inline sizes differ from the real ones. **Cumulative Layout Shift Fixes** covers reserving space.
- **Stale critical CSS.** After a redesign the old inline rules no longer match. Regenerate them in every build.
- **Duplicate rules.** The same rules ship inline and in the full sheet.
- **Order and specificity bugs.** Extraction can reorder rules or drop a media query wrapper. Put the style tag before the link so the full sheet wins ties.

---

## 10. Interview Questions

These check the trade offs.

| Question | Short Answer |
|---|---|
| What is critical CSS? | Rules for above the fold content inlined so the first paint needs no stylesheet request. |
| How do you load the rest? | The media print swap or a preload as style with a noscript fallback. |
| Why keep it near 14 KB? | The first round trip carries roughly that much. |
| Why not inline everything? | Inline CSS is not cached and repeats on every page. |
| How do you measure it? | FCP before and after plus Coverage and Lighthouse. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A big blocking sheet delays the first paint even when mostly unused.
- Inline the rules for above the fold content at a few chosen viewports.
- Load the full sheet with the print swap or a preload plus a noscript link.
- Keep the inline block small because it is never cached.
- Check FCP and Coverage and the render blocking audit.

The next lesson **Image Optimization** shrinks the heaviest bytes on most pages.
