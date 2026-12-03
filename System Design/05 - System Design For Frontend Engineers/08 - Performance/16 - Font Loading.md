# Font Loading

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/font-loading

Text is usually the first thing a reader needs. A web font can hide that text for seconds while its file downloads. **Font loading** is about showing readable text at once and bringing in the brand font without hiding or jumping the page.

![The browser finds the font in the CSS and starts downloading it. Text then waits or shows in a fallback font until the web font arrives and swaps in](../images/font-loading/overview.png)

*The font is found late because it lives inside the CSS.*

This lesson covers font display and file formats and subsetting and preload and self hosting. A Tirunelveli news site shows the fix and a Node demo models when text appears. **Cumulative Layout Shift Fixes** already covered fallback metric overrides.

---

## 1. Understanding Font Loading

Two old names describe the two bad outcomes.

- **FOIT:** Flash of invisible text. The browser hides text while the font downloads.
- **FOUT:** Flash of unstyled text. Text shows in a fallback and then swaps to the web font.
- **WOFF2:** The compressed font format every current browser supports.
- **Subset:** A font file cut down to only the characters a page uses.
- **Variable font:** One file that holds many weights along an axis.

> 💡 **Think of It Like This**
> 
> A shop opens in the morning but the painted signboard is still at the painter. One owner keeps the shutter down until the board arrives. Customers walk past.
> 
> A smarter owner hangs a plain printed banner and opens at once. When the painted board comes he swaps it in quietly at the same size.
> 
> **The shutter down is invisible text. The printed banner is the fallback font. Swapping at the same size is a fallback with matched metrics.**

---

## 2. Choose a font display Value

The `font-display` descriptor in `@font-face` decides what text does while the font is on its way.

![block hides text for about 3 seconds and swaps whenever the font arrives. swap shows the fallback at once and swaps later. fallback blocks for about 100 ms and gives up swapping after about 3 seconds. optional blocks briefly and never swaps](../images/font-loading/display.png)

*Times are rough and browsers differ.*

```css
@font-face {
  font-family: "Mukta Malar";
  src: url("/fonts/mukta-malar-tamil-600.woff2") format("woff2");
  font-weight: 600;
  font-display: swap;
  unicode-range: U+0B80-0BFF;
}
```

| Use It For | Pick |
|---|---|
| Body text where reading comes first | swap or optional |
| Brand headlines that must look right | swap with a matched fallback |
| Slow networks where a late swap annoys | optional |
| Icon fonts where a fallback shows junk | block or better use SVG |

---

## 3. Send Fewer Font Bytes

Every weight and style is a separate file. Four weights of a script font can outweigh the whole page.

![Four TTF weights are about 640 KB and four WOFF2 weights about 248 KB. Two WOFF2 subsets are about 48 KB and one variable subset about 38 KB](../images/font-loading/bytes.png)

*Format and subsetting and fewer weights stack.*

- Serve only WOFF2. Older formats are rarely needed now.
- Use two weights instead of five. Regular and bold cover most pages.
- Subset by script with `unicode-range` so a Tamil page does not download Devanagari glyphs.
- A variable font helps when you need three or more weights.
- A system font stack costs zero bytes and suits app screens and dashboards.

---

## 4. Get the Font Early

The browser only finds a font after the CSS is parsed and a matching element appears. That is late.

```html
<link rel="preload" href="/fonts/mukta-malar-tamil-600.woff2" as="font" type="font/woff2" crossorigin>
```

- **Self Hosted**: The font comes from your own origin with your cache rules. No extra connection and no third party.
- **Font Host**: Easy to add but needs a connection to another origin and the CSS file first. Preconnect helps.

Preload only the one or two fonts used on the first screen. The `crossorigin` attribute is required even on your own origin or the font downloads twice. **Resource Hints** explained why.

> **Golden Rule**
> 
> Show text at once in a fallback and make the swap invisible. Preload only the fonts the first screen uses.

---

## 5. A Real Story: The Headlines That Stayed Blank

Tirunelveli in south Tamil Nadu has a busy local news scene. A small digital paper there publishes Tamil news for readers in nearby towns and villages. Most read on cheap phones over patchy 3G.

Editor Vasuki Raman got calls that headlines showed as blank boxes for a few seconds. Developer Kathir Velan found four weights of a Tamil font loading from a font host with the default block behaviour.

> 💡 **Step by Step**
> 
> - He self hosted the fonts as WOFF2 and cut them to two weights.
> - He split Tamil and Latin into subsets with `unicode-range`.
> - Body text moved to `font-display: optional` and headlines to swap.
> - He preloaded only the headline font with `crossorigin`.
> - Lead Bharathi Senthil added metric overrides to the fallback so the swap did not shift lines.

![Before the fix fonts were about 640 KB from a font host and headlines were invisible for about 3 seconds on 3G and lines jumped on swap. After it fonts were about 48 KB self hosted and text showed at once and lines stayed still](../images/font-loading/story.png)

*Readers see the news first and the font second.*

---

## 6. Model When Text Appears in JavaScript

This demo models each font display value on three networks. It needs Node.js 18 or newer and no packages.

```js
const PAINT_READY = 600;
const BLOCK = { block: 3000, swap: 0, fallback: 100, optional: 100 };
const SWAP_WINDOW = { block: Infinity, swap: Infinity, fallback: 3000, optional: 0 };

const NETWORKS = [
  { name: "office fibre", fontAt: 450 },
  { name: "city 4G", fontAt: 1300 },
  { name: "village 3G", fontAt: 4200 },
];

function render(mode, fontAt) {
  const blockEnd = PAINT_READY + BLOCK[mode];
  if (fontAt <= blockEnd) return { visible: Math.max(PAINT_READY, fontAt), swap: "no", final: "web font" };
  const inWindow = fontAt <= blockEnd + SWAP_WINDOW[mode];
  return { visible: blockEnd, swap: inWindow ? `yes at ${fontAt} ms` : "no", final: inWindow ? "web font" : "fallback" };
}

const pad = (v, n) => String(v).padEnd(n);
console.log(`text is ready to paint at ${PAINT_READY} ms`);
for (const n of NETWORKS) {
  console.log(`\n${n.name}: font file arrives at ${n.fontAt} ms`);
  console.log(`  ${pad("font-display", 14)}${pad("text visible", 15)}${pad("swap later", 16)}final font`);
  for (const mode of Object.keys(BLOCK)) {
    const r = render(mode, n.fontAt);
    console.log(`  ${pad(mode, 14)}${pad(`${r.visible} ms`, 15)}${pad(r.swap, 16)}${r.final}`);
  }
}

const FILES = [
  { label: "4 weights as TTF", kb: 4 * 160 },
  { label: "4 weights as WOFF2", kb: 4 * 62 },
  { label: "2 weights WOFF2 subset", kb: 2 * 24 },
  { label: "1 variable WOFF2 subset", kb: 38 },
];
console.log("\nfont bytes for a Tamil and Latin page");
for (const f of FILES) console.log(`  ${pad(f.label, 26)}${f.kb} KB`);
console.log("\nrough model: browsers differ in the exact block and swap times");
```

Save it as font_loading.mjs and run `node font_loading.mjs` in a terminal.

```plaintext
text is ready to paint at 600 ms

office fibre: font file arrives at 450 ms
  font-display  text visible   swap later      final font
  block         600 ms         no              web font
  swap          600 ms         no              web font
  fallback      600 ms         no              web font
  optional      600 ms         no              web font

city 4G: font file arrives at 1300 ms
  font-display  text visible   swap later      final font
  block         1300 ms        no              web font
  swap          600 ms         yes at 1300 ms  web font
  fallback      700 ms         yes at 1300 ms  web font
  optional      700 ms         no              fallback

village 3G: font file arrives at 4200 ms
  font-display  text visible   swap later      final font
  block         3600 ms        yes at 4200 ms  web font
  swap          600 ms         yes at 4200 ms  web font
  fallback      700 ms         no              fallback
  optional      700 ms         no              fallback

font bytes for a Tamil and Latin page
  4 weights as TTF          640 KB
  4 weights as WOFF2        248 KB
  2 weights WOFF2 subset    48 KB
  1 variable WOFF2 subset   38 KB

rough model: browsers differ in the exact block and swap times
```

On fast fibre every value looks the same. On village 3G block hides text until 3600 ms while swap shows it at 600 ms. Fallback and optional stay on the fallback font and never jump late. It is a rough model and browsers differ.

---

## 7. Common Mistakes

Fonts go wrong quietly.

- **No font display value at all.** Many browsers hide text for up to 3 seconds.
- **Preload without crossorigin.** The font downloads twice.
- **Preloading every weight.** Fonts fight the hero image for bandwidth.
- **Full character sets.** A Latin page downloads glyphs for scripts it never shows.
- **A swap with no matched fallback.** Lines rewrap and the page shifts.

---

## 8. Interview Questions

These check whether you put reading before branding.

| Question | Short Answer |
|---|---|
| What is FOIT and how do you avoid it? | Invisible text while a font loads. Use swap or optional. |
| When is optional better than swap? | On slow networks where a late swap would shift text the reader is already on. |
| Why preload a font? | The browser finds it late inside the CSS. |
| Why does preload need crossorigin? | Fonts are fetched in CORS mode so the preload must match or it is wasted. |
| How do you cut font bytes? | WOFF2 and fewer weights and subsets by unicode range. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Never hide text while a font loads.
- Pick swap or optional for body text.
- Serve WOFF2 in two weights with script subsets.
- Self host and preload only first screen fonts with crossorigin.
- Match the fallback metrics so the swap does not shift lines.

Fonts are not the only outside files that slow a page. The next lesson **Third Party Script Impact** covers chat widgets and analytics and ads.
