# Cumulative Layout Shift Fixes

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/cumulative-layout-shift-fixes

A reader on a phone is about to tap Jump to recipe. An ad fills its empty slot above the button and the page drops by a hand's width. The tap lands on the ad. **Core Web Vitals** defined **Cumulative Layout Shift** and its 0.1 line. This lesson is about finding the element that moved and making it stay still.

![Six causes of layout shift on the left and the fix for each on the right](../images/cumulative-layout-shift-fixes/overview.png)

*Almost every fix is the same idea. Give the box its size before the content arrives.*

You will score one shift by hand and fix each common cause with code. You will learn which shifts do not count and how to name the moved element. A Chettinad recipe site in Karaikudi and a Node demo tie it together.

---

## 1. Understanding Layout Shifts

These words show up in every CLS fix.

- **Layout shift:** A visible element changes its start position between two frames without the user asking.
- **Unstable element:** An element whose top or left edge moved. One that only grows is stable but the elements it pushes are not.
- **Impact fraction:** The share of the viewport that unstable elements cover in the old and new frames together.
- **Distance fraction:** The farthest any unstable element moved divided by the larger side of the viewport.
- **Layout shift score:** Impact fraction times distance fraction.
- **Recent input:** A tap or click or key press in the last 500 ms. A shift right after one is expected.

> 💡 **Think of It Like This**
> 
> Think about the morning assembly at a school. Each class stands in a straight line. A late student squeezes in near the front and every child behind steps back.
> 
> The PT teacher notices how much of the line moved and how far each child stepped. A sensible monitor keeps a gap for the student still at the gate. When the teacher blows the whistle and calls step back nobody minds.
> 
> **The late student is content pushed in from above. How much of the line moved is the impact fraction and how far each child stepped is the distance fraction. The gap is reserved space and the whistle is a tap that makes a shift expected.**

---

## 2. Scoring One Shift by Hand

Take the hero photo from the demo on a 360 by 800 phone viewport. It has no size so it sits at y 270 with zero height until its file arrives.

![A photo lands 240 px tall at y 270 on a 360 by 800 screen. Impact 0.66 times distance 0.30 gives about 0.20](../images/cumulative-layout-shift-fixes/score.png)

*One unsized photo is already double the good line.*

1. **Impact.** The content below covers y 270 to 800 before and 510 to 800 after. Together that is 530 of 800 rows or 0.66.
2. **Distance.** It moved 240 px and the larger side is 800 so the fraction is 0.30.
3. **Score.** 0.66 times 0.30 is about 0.20.

Moves made with `transform` change no layout and score nothing. New content does not shift by itself and only what it pushes counts. **Core Web Vitals** showed how these scores group into session windows so this lesson works one shift at a time.

---

## 3. Images and Video With No Size

Give the browser a ratio and it reserves the box before the file arrives. Here is the hero as it shipped.

```html
<img src="/img/chicken-fry-800.webp" alt="Chettinad chicken fry in an iron pan">
```

Here it is with its size.

```html
<img src="/img/chicken-fry-800.webp"
     srcset="/img/chicken-fry-400.webp 400w, /img/chicken-fry-800.webp 800w"
     sizes="100vw" width="800" height="533"
     alt="Chettinad chicken fry in an iron pan">

<video src="/v/chicken-fry.mp4" poster="/img/chicken-fry-poster.webp"
       width="1280" height="720" controls></video>

<style>
  img, video { max-width: 100%; height: auto; }
  .step-carousel { aspect-ratio: 4 / 3; width: 100%; }
</style>
```

- **Attributes.** Browsers turn `width` and `height` into a ratio early. With `height: auto` the image still scales.
- **Boxes without attributes.** A carousel or a CSS background gets `aspect-ratio` instead.
- **Video.** A size and a poster hold the frame before the first frame decodes.

**Largest Contentful Paint Optimization** made the hero arrive early. Here it only needs to hold its space.

---

## 4. Ads and Embeds With No Reserved Space

Ads and iframes load late from another server and pick their own size. Here is the in content ad slot as it shipped.

```html
<div id="ad-incontent-1"></div>
```

Here it is with a reserved height for each screen size.

```html
<div class="ad-slot" id="ad-incontent-1" aria-label="Advertisement"></div>

<style>
  .ad-slot { min-height: 250px; display: grid; place-items: center; background: #f2f2f2; }
  @media (min-width: 768px) { .ad-slot { min-height: 90px; } }
</style>
```

- **Ads.** Reserve the most common size at each breakpoint. When no ad fills keep the box and show a house ad.
- **Video embeds.** Wrap a YouTube iframe in a full width box with `aspect-ratio: 16 / 9`.
- **Maps.** Use a fixed height such as 300 px with a static map image until the user taps.
- **Social posts.** Their script resizes the iframe later. Reserve the typical height and keep them off the first screen.

---

## 5. Content Pushed In Above the Reader

Anything inserted above what a person is reading pushes all of it down.

- **Cookie and promo banners.** Show them as a fixed bar at the bottom that covers a strip and moves nothing. One that must sit in the flow needs its space in the server HTML.
- **Late lists.** A related recipes row that loads near the top pushes the recipe down. Load it lower or hold its final height.
- **New posts bars.** Show a floating pill such as 12 new recipes and insert them only when it is tapped.

Here is the promo bar as an overlay that slides up from the bottom.

```css
.promo-bar {
  position: fixed;
  inset: auto 0 0 0;
  transform: translateY(100%);
  transition: transform 200ms ease-out;
}

.promo-bar.shown {
  transform: translateY(0);
}
```

---

## 6. Fonts and Late CSS and Moving Layout

Text can shift with nothing added at all. A web font that is wider or taller than the fallback rewraps lines when it swaps in.

```css
@font-face {
  font-family: "Lexend";
  src: url("/fonts/lexend-600.woff2") format("woff2");
  font-weight: 600;
  font-display: swap;
}

@font-face {
  font-family: "Lexend Fallback";
  src: local("Arial");
  size-adjust: 106%;
  ascent-override: 94%;
  descent-override: 24%;
  line-gap-override: 0%;
}

h1, .intro {
  font-family: "Lexend", "Lexend Fallback", sans-serif;
}
```

- **Glyph size.** `size-adjust` scales the fallback so each line holds about the same words.
- **Line height.** `ascent-override` and `descent-override` and `line-gap-override` match the height of each line.
- **The numbers.** Capsize and Fontaine and `next/font` work them out from the two fonts.
- **No swap at all.** `font-display: optional` keeps the fallback if the font misses about 100 ms. **Font Loading** covers the display values in full.

Late CSS does the same on a bigger scale. A stylesheet that lands after the first paint restyles content already laid out. Lazy component CSS and styles injected during hydration are the usual sources. Keep every rule that sizes the first screen in the head.

Animating `top` or `height` or `margin` moves layout on every frame and each frame can count. The promo bar above uses `transform` which leaves layout alone.

---

## 7. Shifts That Do Not Count

The browser skips a shift when a tap or click or key press came in the 500 ms before it. Scrolling and hovering do not earn that pass.

- **Accordions are fine.** Opening a recipe step on tap moves the content below at once and the user expected it.
- **Late data is not.** If Show reviews fetches and the list lands 900 ms later that push counts in full.
- **The fix.** Draw a skeleton of the final height on the tap and fill it when data lands.

![Without a placeholder the reviews land 900 ms later and the push counts. A skeleton drawn at once is skipped and the data fills the same box](../images/cumulative-layout-shift-fixes/tap.png)

*Move the layout inside the half second. Then fill the box.*

**Skeletons, Placeholders and Loading States** showed how to size a skeleton. **Interaction to Next Paint Optimization** showed how to paint the first response within a frame.

- **Back forward cache.** A restored page starts a fresh CLS that `web-vitals` reports separately.
- **Single page apps.** Soft navigations do not reset CLS. It keeps adding up across routes for the whole life of the page.

---

## 8. Finding the Element That Moved

Start in the field so you fix the shifts real readers see.

```js
import { onCLS } from "web-vitals/attribution";

onCLS(({ value, rating, navigationType, attribution: a }) => {
  navigator.sendBeacon("/rum/cls", JSON.stringify({
    value: Number(value.toFixed(3)),
    rating,
    navigationType,
    page: location.pathname.split("/")[1] || "home",
    target: a.largestShiftTarget,
    at: Math.round(a.largestShiftTime),
    largest: Number(a.largestShiftValue.toFixed(3)),
    loadState: a.loadState,
  }));
});
```

- **largestShiftTarget.** A selector for the element that moved most in the worst window.
- **largestShiftTime and largestShiftValue.** When that shift happened and what it scored.
- **loadState.** A shift at `complete` often points at a tap or a late fetch.

The target is the element that was pushed. The cause usually sits just above it.

![The field beacon names the moved element. The lab trace and the console observer show why it moved. Then you fix the cause above it](../images/cumulative-layout-shift-fixes/finder.png)

*Field data says where and the lab says why.*

In the lab record a throttled load in the Performance panel. The Layout shifts track marks each shift and older versions call it Experience. Select one to see the moved nodes and in newer versions likely root causes such as an unsized image. The Rendering tab option Layout Shift Regions flashes every shifted area as you use the page. For exact boxes paste this observer in the console.

```js
new PerformanceObserver((list) => {
  for (const entry of list.getEntries()) {
    if (entry.hadRecentInput) continue;
    for (const { node, previousRect, currentRect } of entry.sources) {
      console.log(entry.value.toFixed(3), node, `moved ${currentRect.y - previousRect.y}px`);
    }
  }
}).observe({ type: "layout-shift", buffered: true });
```

Each `layout-shift` entry carries a `value` and `hadRecentInput` and a `sources` list of up to five moved elements with both boxes.

---

## 9. Cause and Look and Fix

Keep this table next to the beacon data.

| Cause | How It Looks to the User | Fix |
|---|---|---|
| Image or video with no size | Text jumps down when the photo lands | `width` and `height` or `aspect-ratio` |
| Ad or embed with no space | A button moves as the thumb comes down | `min-height` per breakpoint and no collapse |
| Banner inserted at the top | The paragraph being read slides away | A bottom overlay |
| Late list or new posts | The feed jumps and the place is lost | Insert below or after a tap on a pill |
| Web font swap | Lines rewrap and the page twitches | Font metric overrides or `optional` |
| Late CSS | The page reshapes after it looked done | Size rules in the head |
| Layout property animation | Content below shakes while it plays | Animate `transform` |
| Data after a tap | A section jumps a second after the tap | A skeleton of the final size |

---

## 10. Design Rules for Teams

Most shifts are designed in before any code exists. A few rules stop them early.

- **Every async slot gets a size.** Photos and ads and embeds and lists have a box in the design file and the CSS.
- **Banners never push content.** Cookie notices and offers go in an overlay or a bottom bar.
- **Main content keeps its size after the first paint.** If it changes size by itself treat that as a bug.
- **Fresh items wait for a tap.** The user decides when a list moves.

- **Pushing Content**: The box starts at zero and grows when its content lands. Everything below jumps.
- **Holding Its Place**: The box has its final size from the first paint. Content fills it later and nothing moves.

> **Golden Rule**
> 
> Decide the size of every box before its content arrives. When the size is unknown reserve the likely one and keep it even if nothing fills it.

---

## 11. A Real Story: The Recipe Page That Moved Under the Thumb

Karaikudi in Tamil Nadu is the heart of the Chettinad region. Its cooking is known across India for black pepper and roasted spice pastes.

A recipe website there publishes Chettinad dishes in English and earns from display ads. Most readers cook with a phone propped on the counter. Founder Valliammai Alagappan kept getting emails from readers who tapped ads by mistake. Search Console marked mobile CLS poor at about 0.38. Frontend developer Sabari Nachiappan started with field data.

> 💡 **Step by Step**
> 
> - He shipped the CLS beacon and grouped poor visits by `largestShiftTarget` and `loadState`.
> - Most poor visits named the block under the hero photo. The CMS had dropped the photo size on resize so he wrote it back.
> - Next came the ingredients list under an ad slot that started empty. That slot now reserves 250 px on phones.
> - Reviews landed almost a second after the tap. A skeleton of the usual height now appears at once.
> - The app install promo moved from under the header to a bottom bar.
> - A fallback font with override descriptors stopped the title swap from rewrapping the intro.

![Each moved element with the cause above it and its fix. Phone p75 CLS went from 0.38 to 0.05](../images/cumulative-layout-shift-fixes/story.png)

*The beacon named what moved. The cause was always just above it.*

RUM moved within a week and Search Console about a month later. The emails stopped.

---

## 12. Model the Fixes in JavaScript

This demo stacks a recipe page as full width blocks on a 360 by 800 screen. Each event changes one block's height. The code scores each shift and groups the counted ones into session windows. It needs Node.js 18 or newer.

```js
const VIEWPORT = { width: 360, height: 800 };
const LARGEST_SIDE = Math.max(VIEWPORT.width, VIEWPORT.height);
const INPUT_GRACE = 500;
const WINDOW_GAP = 1000;
const WINDOW_CAP = 5000;

const BLOCKS = ["header", "banner", "title", "intro", "hero", "ad", "ingredients", "method", "reviewsButton", "reviews", "moreRecipes", "footer"];

const STEPS = [
  ["A. As shipped", {}],
  ["B. Width and height on the hero photo", { image: true }],
  ["C. Ad slot with min-height 250px", { image: true, ad: true }],
  ["D. Reviews skeleton of the same height", { image: true, ad: true, skeleton: true }],
  ["E. Promo banner as a bottom overlay", { image: true, ad: true, skeleton: true, overlay: true }],
  ["F. Fallback font with metric overrides", { image: true, ad: true, skeleton: true, overlay: true, font: true }],
];

function startHeights(fix) {
  return {
    header: 56,
    banner: 0,
    title: fix.font ? 100 : 72,
    intro: fix.font ? 112 : 96,
    hero: fix.image ? 240 : 0,
    ad: fix.ad ? 250 : 0,
    ingredients: 420,
    method: 60,
    reviewsButton: 56,
    reviews: 0,
    moreRecipes: 400,
    footer: 200,
  };
}

function timeline(fix) {
  const events = [
    { at: 700, cause: "web font swaps in title and intro", set: { title: 100, intro: 114 } },
    { at: 1100, cause: "hero photo loads", set: { hero: 240 } },
    { at: 1600, cause: "ad fills its slot", set: { ad: 250 } },
    { at: 2400, cause: "promo banner appears", set: { banner: fix.overlay ? 0 : 88 } },
    { at: 6000, scrollTo: "method", offset: -300 },
    { at: 8000, tap: "Method" },
    { at: 8016, cause: "method opens on the tap", set: { method: 360 } },
    { at: 9500, scrollTo: "method", offset: 120 },
    { at: 10000, tap: "Show reviews" },
  ];
  if (fix.skeleton) events.push({ at: 10016, cause: "reviews skeleton on the tap", set: { reviews: 240 } });
  events.push({ at: 10900, cause: "reviews land 900 ms after the tap", set: { reviews: 240 } });
  return events;
}

function layout(heights) {
  const tops = {};
  let y = 0;
  for (const name of BLOCKS) {
    tops[name] = y;
    y += heights[name];
  }
  return tops;
}

function visibleSpan(top, height, scroll) {
  const from = Math.max(top, scroll);
  const to = Math.min(top + height, scroll + VIEWPORT.height);
  return to > from ? [from, to] : null;
}

function unionLength(spans) {
  let total = 0;
  let end = -Infinity;
  for (const [from, to] of [...spans].sort((a, b) => a[0] - b[0])) {
    if (to <= end) continue;
    total += to - Math.max(from, end);
    end = to;
  }
  return total;
}

function scoreShift(before, after, scroll) {
  const oldTops = layout(before);
  const newTops = layout(after);
  const spans = [];
  let moved = 0;
  for (const name of BLOCKS) {
    const dy = newTops[name] - oldTops[name];
    if (dy === 0) continue;
    const was = visibleSpan(oldTops[name], before[name], scroll);
    const now = visibleSpan(newTops[name], after[name], scroll);
    if (!was && !now) continue;
    if (was) spans.push(was);
    if (now) spans.push(now);
    moved = Math.max(moved, Math.abs(dy));
  }
  const impact = (unionLength(spans) * VIEWPORT.width) / (VIEWPORT.width * VIEWPORT.height);
  const distance = moved / LARGEST_SIDE;
  return { impact, distance, value: impact * distance };
}

function runPage(fix) {
  let heights = startHeights(fix);
  let scroll = 0;
  let lastTap = -Infinity;
  const shifts = [];
  for (const e of timeline(fix)) {
    if ("scrollTo" in e) {
      scroll = layout(heights)[e.scrollTo] + e.offset;
      continue;
    }
    if ("tap" in e) {
      lastTap = e.at;
      continue;
    }
    const next = { ...heights, ...e.set };
    const s = scoreShift(heights, next, scroll);
    heights = next;
    if (s.value === 0) continue;
    const sinceTap = e.at - lastTap;
    shifts.push({ at: e.at, cause: e.cause, ...s, excluded: sinceTap <= INPUT_GRACE ? sinceTap : null });
  }
  return shifts;
}

function sessionWindows(shifts) {
  const windows = [];
  let current = null;
  for (const s of shifts) {
    if (s.excluded !== null) continue;
    const last = current?.shifts.at(-1);
    if (current && s.at - last.at < WINDOW_GAP && s.at - current.start < WINDOW_CAP) {
      current.shifts.push(s);
      current.total += s.value;
    } else {
      current = { start: s.at, shifts: [s], total: s.value };
      windows.push(current);
    }
    s.window = windows.length;
  }
  return windows;
}

const rate = (v) => (v <= 0.1 ? "good" : v <= 0.25 ? "needs improvement" : "poor");
const sec = (ms) => `${(ms / 1000).toFixed(1)} s`.padStart(6);

console.log(`Phone viewport ${VIEWPORT.width} x ${VIEWPORT.height}. Every block is full width.`);
console.log("score = impact fraction x distance fraction");

const summary = [];
for (const [title, fix] of STEPS) {
  const shifts = runPage(fix);
  const windows = sessionWindows(shifts);
  console.log(`\n${title}`);
  for (const s of shifts) {
    const maths = `${s.impact.toFixed(2)} x ${s.distance.toFixed(3)} = ${s.value.toFixed(3)}`;
    const counted = s.excluded !== null ? `not counted, ${s.excluded} ms after a tap` : `window ${s.window}`;
    console.log(`  ${sec(s.at)}  ${s.cause.padEnd(35)}${maths.padEnd(22)}${counted}`);
  }
  const totals = windows.map((w, i) => `window ${i + 1} = ${w.total.toFixed(3)}`);
  const cls = windows.length ? Math.max(...windows.map((w) => w.total)) : 0;
  console.log(`  ${totals.join(" and ") || "no counted shifts"}`);
  console.log(`  page CLS ${cls.toFixed(3)} ${rate(cls)}`);
  summary.push([title, cls]);
}

console.log("\nCLS after each step");
for (const [title, cls] of summary) console.log(`  ${title.padEnd(42)}${cls.toFixed(3)}  ${rate(cls)}`);
```

Save it as cls_fixes.mjs and run `node cls_fixes.mjs` in a terminal.

```plaintext
Phone viewport 360 x 800. Every block is full width.
score = impact fraction x distance fraction

A. As shipped
   0.7 s  web font swaps in title and intro  0.84 x 0.058 = 0.048  window 1
   1.1 s  hero photo loads                   0.66 x 0.300 = 0.199  window 1
   1.6 s  ad fills its slot                  0.36 x 0.313 = 0.113  window 1
   2.4 s  promo banner appears               0.93 x 0.110 = 0.102  window 1
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.9 s  reviews land 900 ms after the tap  0.63 x 0.300 = 0.189  window 2
  window 1 = 0.463 and window 2 = 0.189
  page CLS 0.463 poor

B. Width and height on the hero photo
   0.7 s  web font swaps in title and intro  0.84 x 0.058 = 0.048  window 1
   1.6 s  ad fills its slot                  0.36 x 0.313 = 0.113  window 1
   2.4 s  promo banner appears               0.93 x 0.110 = 0.102  window 1
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.9 s  reviews land 900 ms after the tap  0.63 x 0.300 = 0.189  window 2
  window 1 = 0.264 and window 2 = 0.189
  page CLS 0.264 poor

C. Ad slot with min-height 250px
   0.7 s  web font swaps in title and intro  0.84 x 0.058 = 0.048  window 1
   2.4 s  promo banner appears               0.93 x 0.110 = 0.102  window 2
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.9 s  reviews land 900 ms after the tap  0.63 x 0.300 = 0.189  window 3
  window 1 = 0.048 and window 2 = 0.102 and window 3 = 0.189
  page CLS 0.189 needs improvement

D. Reviews skeleton of the same height
   0.7 s  web font swaps in title and intro  0.84 x 0.058 = 0.048  window 1
   2.4 s  promo banner appears               0.93 x 0.110 = 0.102  window 2
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.0 s  reviews skeleton on the tap        0.63 x 0.300 = 0.189  not counted, 16 ms after a tap
  window 1 = 0.048 and window 2 = 0.102
  page CLS 0.102 needs improvement

E. Promo banner as a bottom overlay
   0.7 s  web font swaps in title and intro  0.84 x 0.058 = 0.048  window 1
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.0 s  reviews skeleton on the tap        0.63 x 0.300 = 0.189  not counted, 16 ms after a tap
  window 1 = 0.048
  page CLS 0.048 good

F. Fallback font with metric overrides
   0.7 s  web font swaps in title and intro  0.67 x 0.003 = 0.002  window 1
   8.0 s  method opens on the tap            0.55 x 0.375 = 0.206  not counted, 16 ms after a tap
  10.0 s  reviews skeleton on the tap        0.63 x 0.300 = 0.189  not counted, 16 ms after a tap
  window 1 = 0.002
  page CLS 0.002 good

CLS after each step
  A. As shipped                             0.463  poor
  B. Width and height on the hero photo     0.264  poor
  C. Ad slot with min-height 250px          0.189  needs improvement
  D. Reviews skeleton of the same height    0.102  needs improvement
  E. Promo banner as a bottom overlay       0.048  good
  F. Fallback font with metric overrides    0.002  good
```

Here is what each part does.

1. **startHeights.** Block heights at first paint. A fix reserves the final height.
2. **timeline.** Four load events and then two taps with a scroll before each.
3. **scoreShift.** Joins the visible spans of blocks whose top moved. That length over 800 is impact and the largest move over 800 is distance.
4. **sessionWindows.** Drops shifts that follow a tap and groups the rest.

Step C splits the load window because the gap is now over a second. The reviews window then holds CLS at 0.189 though every load shift is small. Step D draws the skeleton within 16 ms of the tap so that push is skipped. The font fix leaves 0.002 because the fallback is close but not exact.

Try these changes yourself.

1. Move the ad to 1900 ms and see step B split into two windows.
2. Land the reviews 400 ms after the tap and watch step A skip them.
3. Reserve 200 px for the ad and see what step C keeps.

---

## 13. Common Mistakes

These keep CLS poor after the obvious fixes.

- Fixing the lab load while real shifts happen after taps and scrolls.
- Reading `largestShiftTarget` as the cause and not the pushed element.
- Collapsing an empty ad slot to zero.
- Using `font-display: swap` with no fallback overrides.
- Animating height or top on a banner.

---

## 14. Interview Questions

These check that you can score a shift and fix its cause.

| Question | Short Answer |
|---|---|
| How is one layout shift scored? | Impact fraction times distance fraction. The viewport share the moved content covers times how far it moved over the larger side. |
| How do you stop an ad from shifting content? | Reserve its likely height per breakpoint and keep the box when empty. |
| Does opening an accordion on tap hurt CLS? | No. Shifts within 500 ms of input are skipped. Data that lands later counts. |
| How do you avoid a font swap shift? | Match the fallback with override descriptors or use `optional`. |
| How do you find what moved in the field? | `web-vitals` attribution with `largestShiftTarget` and `loadState`. |
| Why can an SPA show poor CLS after a clean load? | Soft navigations do not reset CLS so later routes add to it. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- One shift scores impact times distance.
- Give every image and video and embed its size.
- Reserve ad slots per breakpoint and keep them when empty.
- Put banners in an overlay and fresh items behind a tap.
- Match the fallback font with `size-adjust` and its friends.
- Animate `transform` and never top or height.
- A tap gives you 500 ms so change the layout inside it.
- Find the moved element with attribution and a `layout-shift` observer.

The next lesson **Perceived Performance** looks at why a page can feel faster or slower than its numbers say.
