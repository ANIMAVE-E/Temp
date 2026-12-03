# Interaction to Next Paint Optimization

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/interaction-to-next-paint-optimization

A page can load fast and still feel broken. A shop owner taps a button and nothing changes for half a second so she taps again. **Interaction to Next Paint** catches that moment. **Core Web Vitals** covered what INP measures and where its lines sit. This lesson makes it smaller. Every slow interaction splits into three phases and each has its own fixes.

![A tap starts the clock. Input delay and processing and presentation delay follow with the main fixes under each](../images/interaction-to-next-paint-optimization/overview.png)

*Measure first. Then fix the phase that is largest.*

You will read the phases in the field and in DevTools and fix each one. You will name the script behind a slow tap and see why quick feedback matters. A jeans wholesale app in Ballari and a Node demo tie it together.

---

## 1. Understanding the Phases of an Interaction

You will meet these words in every INP investigation.

- **Interaction:** A tap or click or key press. The `pointerdown` and `pointerup` and `click` of one tap count as one interaction.
- **Input delay:** From the tap until the first event handler starts.
- **Processing duration:** From the first handler start until the last handler ends.
- **Presentation delay:** From the end of the handlers until the next frame is on screen.
- **Long animation frame:** A frame that took over 50 ms from its first task until paint. The browser lists the scripts inside it.

> 💡 **Think of It Like This**
> 
> Think about a sugarcane juice cart outside a bus stand on a hot afternoon. You ask for one glass.
> 
> If the vendor is still crushing the last customer's canes you wait. Then he crushes yours with ginger. Then he strains the juice over ice and hands it over.
> 
> A smart vendor sets an empty glass in front of you the moment you ask. If he then serves three other people first the glass meant nothing.
> 
> **The busy crusher is input delay and crushing your canes is processing. Straining and pouring is presentation delay. The empty glass is quick feedback and it is honest only when your juice comes next.**

---

## 2. The Three Phases of One Interaction

Here is one tap on the jeans catalogue from the story as the demo models it on a budget phone.

![Sort by price at 410 ms waits 390 ms for hydration and runs 420 ms of handlers. Presentation takes 165 ms so the tap counts 975 ms](../images/interaction-to-next-paint-optimization/timeline.png)

*Three phases in a row. Each has a different owner.*

| Phase | Ends When | What Runs Inside |
|---|---|---|
| Input delay | The first handler starts | Whatever task already holds the main thread |
| Processing duration | The last handler ends | Every listener for that interaction |
| Presentation delay | The next frame is on screen | requestAnimationFrame and ResizeObserver callbacks then style and layout and paint |

High input delay means something else was busy. Slow processing means your handlers are slow. A large presentation delay means the frame after them is expensive.

---

## 3. Reading the Phases From Real Users

Field data names the slow interaction and its slow phase. The attribution build of `web-vitals` gives you both.

```js
import { onINP } from "web-vitals/attribution";

function pageType() {
  const path = location.pathname;
  if (path.startsWith("/catalogue")) return "catalogue";
  if (path.startsWith("/style/")) return "style";
  if (path.startsWith("/order")) return "order";
  return "other";
}

function longestScript(frames) {
  let top = null;
  for (const frame of frames) {
    for (const script of frame.scripts) {
      if (!top || script.duration > top.duration) top = script;
    }
  }
  if (!top) return null;
  return {
    type: top.invokerType,
    invoker: top.invoker,
    source: top.sourceURL,
    fn: top.sourceFunctionName,
    ms: Math.round(top.duration),
  };
}

onINP(({ value, rating, attribution: a }) => {
  navigator.sendBeacon("/rum/inp", JSON.stringify({
    value: Math.round(value),
    rating,
    page: pageType(),
    device: matchMedia("(pointer: coarse)").matches ? "phone" : "desktop",
    target: a.interactionTarget,
    type: a.interactionType,
    loadState: a.loadState,
    inputDelay: Math.round(a.inputDelay),
    processing: Math.round(a.processingDuration),
    presentation: Math.round(a.presentationDelay),
    script: longestScript(a.longAnimationFrameEntries),
  }));
});
```

- **Target and type.** `interactionTarget` names the element and `interactionType` says pointer or keyboard.
- **Load state.** `loadState` marks taps that came while the page was loading. High input delay there points at hydration.
- **Frames.** `longAnimationFrameEntries` holds the long frames that overlapped the tap.

In the lab turn on CPU throttling at 4x or 6x in the Performance panel. Its live metrics view logs each interaction with its three phases. In a recorded trace the Interactions track draws each tap as a bar. The left whisker is input delay and the solid part is processing and the right whisker is presentation delay.

---

## 4. Finding the Script With Long Animation Frames

A phase number says where the time went but not whose code ran. The Long Animation Frames API answers that in the field.

- **Entries.** Each long frame has a `duration` and a `renderStart` that marks when rendering began.
- **Scripts.** The `scripts` list names each script over 5 ms with `invokerType` and `sourceURL` and `sourceFunctionName` and `duration`. Its `forcedStyleAndLayoutDuration` shows layout the script forced.
- **Support.** Only Chromium based browsers have it for now.

Match the scripts to the phase that was large.

![A slow INP beacon and its long frames. Input delay points at scripts that started before the tap. Processing points at event listeners on the target. Presentation points at the time after renderStart](../images/interaction-to-next-paint-optimization/loaf.png)

*Each phase sends you to a different part of the frame.*

Then group the beacons by page type and `interactionTarget` and split them by device and `loadState`. Take the p75 of each phase per group and rank groups by their count of poor interactions. Give key controls stable ids so a selector like `button#sort-newest` stays readable.

> **Golden Rule**
> 
> Fix the slowest target on your busiest page first. A button thousands of people tap matters more than a rare slow tap in settings.

---

## 5. Fixing Input Delay

Input delay means the main thread was busy when the tap came. **The Main Thread and Long Tasks** showed why. Here you find the task.

- **Hydration.** A server rendered page looks ready before its handlers exist. Suspense boundaries let React hydrate in pieces and do the part the user touched first.
- **Third party scripts.** Chat widgets and tag managers run long tasks too. Load a chat widget when its bubble is tapped. **Third Party Script Impact** goes further.
- **Large bundles.** A big startup bundle blocks the first taps. Split it by route.
- **Timers.** A `setInterval` that parses a big reply every few seconds lands on random taps. Keep each tick small and stop it while the tab is hidden.
- **The previous interaction.** Leftover work from the last tap delays the next one. Step C of the demo shows it.
- **Chores at likely tap moments.** People tap as soon as a page or route looks ready. Push analytics to idle time.

---

## 6. Fixing Processing Duration

Processing is your own code. Change what the user sees first and then get out of the way. Here is the catalogue sort handler before the fix.

```js
sortNewest.addEventListener("click", () => {
  const sorted = [...styles].sort((a, b) => new Date(b.addedOn) - new Date(a.addedOn));
  grid.replaceChildren(...sorted.map(renderCard));
  sortNewest.setAttribute("aria-pressed", "true");
  localStorage.setItem("catalogue-sort", "newest");
  track("sort", { by: "newest", ids: sorted.map((s) => s.id) });
});
```

It parses two dates per comparison and builds 6000 cards and writes to storage before anything can paint. Here it is after the fix.

```js
const sorter = new Worker("/sort-worker.js");
sorter.postMessage({ type: "load", styles });

function afterNextPaint() {
  return new Promise((resolve) => requestAnimationFrame(() => setTimeout(resolve, 0)));
}

sortNewest.addEventListener("click", async () => {
  sortNewest.setAttribute("aria-pressed", "true");
  sortStatus.textContent = "Sorting by newest";
  await afterNextPaint();
  sorter.postMessage({ type: "sort", by: "newest" });
});

sorter.addEventListener("message", ({ data }) => {
  showStyles(data.ids);
  sortStatus.textContent = "";
  setTimeout(() => {
    localStorage.setItem("catalogue-sort", data.by);
    track("sort", { by: data.by });
  }, 0);
});
```

The worker gets the catalogue once and parses each date one time.

```js
let styles = [];

addEventListener("message", ({ data }) => {
  if (data.type === "load") {
    styles = data.styles.map((s) => ({ id: s.id, price: s.price, added: Date.parse(s.addedOn) }));
    return;
  }
  const key = data.by === "newest" ? (s) => -s.added : (s) => s.price;
  const ids = [...styles].sort((a, b) => key(a) - key(b)).map((s) => s.id);
  postMessage({ by: data.by, ids });
});
```

- **Visual change first.** Set the pressed state and a status message. Then wait with `requestAnimationFrame` (rAF) plus `setTimeout` so the rest runs just after the paint.
- **scheduler.yield.** Where supported `scheduler.yield()` yields and resumes your code ahead of other tasks. Support varies so keep the fallback.
- **No heavy synchronous work.** Big sorts and big `JSON.parse` calls and storage writes all block. Move them to a worker or after the paint.
- **Key presses.** Heavy work per key should wait for a pause. **Debounce and Throttle** covers it.

Yielding moves work but does not shrink it. **Breaking Up Long Tasks** goes deeper. In React two hooks keep typing and chips responsive.

```js
import { memo, useDeferredValue, useState, useTransition } from "react";

function Catalogue({ styles }) {
  const [text, setText] = useState("");
  const [fit, setFit] = useState("all");
  const [gridFit, setGridFit] = useState("all");
  const [isPending, startTransition] = useTransition();
  const query = useDeferredValue(text);

  function chooseFit(next) {
    setFit(next);
    startTransition(() => setGridFit(next));
  }

  return (
    <>
      <input value={text} onChange={(e) => setText(e.target.value)} aria-label="Search styles" />
      <FitChips active={fit} onChoose={chooseFit} />
      <p role="status">{isPending || query !== text ? "Updating styles" : ""}</p>
      <StyleGrid styles={styles} query={query} fit={gridFit} />
    </>
  );
}

const StyleGrid = memo(function StyleGrid({ styles, query, fit }) {
  const q = query.toLowerCase();
  const shown = styles.filter((s) => (fit === "all" || s.fit === fit) && s.name.toLowerCase().includes(q));
  return <VirtualGrid items={shown} />;
});
```

- **useDeferredValue.** The input shows the new text at once. The memoized grid renders with the deferred text in the background and React drops that render when a newer key arrives.
- **useTransition.** The chip shows as selected at once and the grid change waits until React has time.
- **Smaller renders.** Keep fast changing state near its controls and not in a context at the top. The lessons on memoization and the React Profiler go deeper.

---

## 7. Fixing Presentation Delay

Presentation delay is the frame after your handlers. A tiny change can still be slow on a huge page.

- **DOM size.** Style and layout work grows with the elements they touch. Six thousand cards of ten elements each make 60000.
- **Style recalculation.** A class toggled on `body` rechecks styles for every element below it. Put classes on the smallest element that needs them.
- **Forced layout.** Reading `offsetHeight` after a change forces layout inside the handler. **Reflow vs Repaint and Layout Thrashing** shows how to batch reads and writes.
- **Off screen sections.** `content-visibility: auto` skips rendering work for sections far below the fold.
- **Huge lists.** Render only the rows on screen plus a few more. **List Virtualization** covers how.
- **Work before the frame.** Heavy rAF and `ResizeObserver` callbacks run before paint and count here too.

---

## 8. Phase and Cause and Fix

Use this table once the beacon shows which phase is high.

| Phase That Is High | Common Cause | Fix |
|---|---|---|
| Input delay during load | One long hydration task | Hydrate in pieces and split bundles |
| Input delay after load | A timer or third party script | Small ticks and widgets on demand |
| Input delay on quick taps | Leftover work from the last tap | Shrink it or move it to a worker |
| Processing on a click | Sorting or parsing in the handler | Feedback first then yield or a worker |
| Processing on key presses | A big tree rendered on every key | useDeferredValue and a memoized list |
| Presentation delay | A huge DOM or forced layout | Virtualize and use `content-visibility` |

---

## 9. Feedback Within One Frame

INP stops the clock at the next paint and not when your work ends. A tap that paints a pressed state after 40 ms scores 40 ms.

![The old handler paints the sorted grid after about 577 ms. The new one paints a pressed button after about 41 ms and the grid follows from the worker](../images/interaction-to-next-paint-optimization/feedback.png)

*Same work. A visible answer after 41 ms instead of 577 ms.*

This is the most useful INP fix and the easiest to abuse.

- **Real Feedback**: The button shows pressed and a status says Sorting. The real work starts at once and the result follows soon.
- **Gaming the Metric**: The handler wraps everything in a timer and paints nothing on screen. INP looks good while the user waits with no sign the tap worked.

The metric cannot tell a useful paint from an empty one but your users can. Feedback must match the real work and the result must still come soon.

> **Golden Rule**
> 
> Paint a real response to every tap within a frame or two. Then finish the work without blocking the next tap.

---

## 10. A Real Story: The Jeans Catalogue That Ignored Shop Owners

Ballari in Karnataka is one of the largest jeans making towns in India. A startup there runs a wholesale web app where garment shop owners across South India order jeans in size sets. The catalogue has about 6000 styles and most owners use budget phones at the counter.

Founder Mallikarjun Bellad kept getting calls that the sort buttons did nothing. Some owners tapped Add to order twice and got two size sets. Search Console marked mobile INP on the catalogue poor at about 610 ms. Frontend developer Savitha Kotresh started with field data.

> 💡 **Step by Step**
> 
> - She shipped the INP beacon and grouped it by page and target and load state.
> - Sort by newest was worst at 720 ms and mostly processing. The handler parsed dates in every comparison and rendered all 6000 cards.
> - Add to order had high input delay. Early taps waited for hydration and later ones overlapped a chat widget poll script.
> - She hydrated the page in pieces behind Suspense boundaries and loaded the chat widget only on tap.
> - Sort buttons now paint their pressed state first and a worker sorts with dates parsed once. The search box got `useDeferredValue` and a memoized grid.
> - A virtualized grid now keeps about 30 cards in the DOM instead of 6000.

![Sort by newest fell from 720 ms to 140 ms and Add to order from 380 ms to 90 ms. Page INP on phones went from 610 ms to 170 ms](../images/interaction-to-next-paint-optimization/story.png)

*Each target had its own slow phase and its own fix.*

Within a month the calls about double size sets stopped.

---

## 11. Model the Phases in JavaScript

This demo runs the catalogue on one main thread with a virtual clock. Four taps arrive at fixed times and each step adds one fix. It needs Node.js 18 or newer and no packages.

```js
const FRAME = 16;
const STYLES = 6000;
const VISIBLE = 30;
const CARD_NODES = 10;
const PAGE_NODES = 400;
const HYDRATE = 800;
const SLICE = 40;
const SORT = 300;
const CARD_JS = 0.02;
const LAYOUT_PER_NODE = 0.0005;
const PAINT_PER_NODE = 0.002;
const FRAME_BASE = 3;
const BUTTON_NODES = 10;

const TAPS = [
  { at: 410, name: "Sort by price", kind: "sort" },
  { at: 3000, name: "Sort by newest", kind: "sort" },
  { at: 3150, name: "Add style 1182", kind: "add" },
  { at: 3400, name: "Add style 1190", kind: "add" },
];

const CHANGES = [
  ["A. As shipped", {}],
  ["B. Hydrate in 40 ms slices", { slices: true }],
  ["C. Paint the pressed button first and then yield", { feedbackFirst: true }],
  ["D. Sort in a Web Worker", { worker: true }],
  ["E. Render only the visible cards", { virtual: true }],
];

function simulate(fix) {
  const cards = fix.virtual ? VISIBLE : STYLES;
  const domNodes = PAGE_NODES + cards * CARD_NODES;
  const t = { now: 0, seq: 0, queue: [], raf: [], dirtyNodes: 0, changed: false, longest: 0, workerFreeAt: 0 };
  const taps = TAPS.map((tap) => ({ ...tap }));
  const post = (at, run) => t.queue.push({ at, run, seq: t.seq++ });
  const work = (ms) => { t.now += ms; };
  const change = (nodes) => { t.changed = true; t.dirtyNodes += nodes; };
  const renderGrid = () => { work(cards * CARD_JS); change(cards * CARD_NODES); };

  const sortAndRender = () => {
    if (!fix.worker) {
      work(SORT);
      renderGrid();
      return;
    }
    work(1);
    t.workerFreeAt = Math.max(t.now, t.workerFreeAt) + SORT;
    post(t.workerFreeAt, () => { work(2); renderGrid(); });
  };

  const handler = (tap) => () => {
    tap.start = t.now;
    if (tap.kind === "add") {
      work(3);
      change(BUTTON_NODES);
    } else if (fix.feedbackFirst) {
      work(2);
      change(BUTTON_NODES);
      t.raf.push(() => post(t.now, sortAndRender));
    } else {
      sortAndRender();
      change(BUTTON_NODES);
    }
    tap.end = t.now;
  };

  const frame = () => {
    t.now = Math.ceil(t.now / FRAME) * FRAME;
    for (const callback of t.raf.splice(0)) callback();
    work(FRAME_BASE + domNodes * LAYOUT_PER_NODE + t.dirtyNodes * PAINT_PER_NODE);
    t.dirtyNodes = 0;
    t.changed = false;
    for (const tap of taps) if (tap.end !== undefined && tap.paint === undefined) tap.paint = t.now;
  };

  if (fix.slices) {
    let left = HYDRATE;
    const slice = () => {
      const ms = Math.min(SLICE, left);
      work(ms);
      left -= ms;
      if (left > 0) post(t.now, slice);
    };
    post(0, slice);
  } else {
    post(0, () => work(HYDRATE));
  }
  for (const tap of taps) post(tap.at, handler(tap));

  while (t.queue.length || t.changed) {
    if (t.changed) {
      frame();
      continue;
    }
    const next = t.queue.reduce((a, b) => (b.at < a.at || (b.at === a.at && b.seq < a.seq) ? b : a));
    t.queue.splice(t.queue.indexOf(next), 1);
    t.now = Math.max(t.now, next.at);
    const start = t.now;
    next.run();
    t.longest = Math.max(t.longest, t.now - start);
  }

  for (const tap of taps) {
    tap.input = tap.start - tap.at;
    tap.processing = tap.end - tap.start;
    tap.presentation = tap.paint - tap.end;
    tap.total = tap.paint - tap.at;
  }
  return { taps, domNodes, longest: t.longest };
}

const ms = (x) => `${Math.round(x)} ms`;
const PHASES = ["input", "processing", "presentation"];
const PHASE_NAMES = { input: "input delay", processing: "processing", presentation: "presentation delay" };

console.log(`Budget phone model with ${STYLES} styles in the catalogue and a frame every ${FRAME} ms.`);
console.log(`Taps: ${TAPS.map((tap) => `${tap.name} at ${tap.at} ms`).join(" and ")}.\n`);

const summary = [];
let fix = {};
for (const [title, changes] of CHANGES) {
  fix = { ...fix, ...changes };
  const run = simulate(fix);
  console.log(title);
  console.log(`   ${"interaction".padEnd(16)}${"input".padStart(8)}${"processing".padStart(12)}${"presentation".padStart(14)}${"total".padStart(9)}`);
  for (const tap of run.taps) {
    console.log(`   ${tap.name.padEnd(16)}${ms(tap.input).padStart(8)}${ms(tap.processing).padStart(12)}${ms(tap.presentation).padStart(14)}${ms(tap.total).padStart(9)}`);
  }
  const worst = run.taps.reduce((a, b) => (b.total > a.total ? b : a));
  const phase = PHASES.reduce((a, b) => (worst[b] > worst[a] ? b : a));
  console.log(`   DOM elements ${run.domNodes}   longest task ${ms(run.longest)}`);
  console.log(`   INP ${ms(worst.total)} from ${worst.name} where ${PHASE_NAMES[phase]} is the largest phase\n`);
  summary.push(`${title.slice(0, 1)} ${ms(worst.total)}`);
}
console.log(`INP after each step: ${summary.join("   ")}`);
```

Save it as inp_phases.mjs and run `node inp_phases.mjs` in a terminal.

```plaintext
Budget phone model with 6000 styles in the catalogue and a frame every 16 ms.
Taps: Sort by price at 410 ms and Sort by newest at 3000 ms and Add style 1182 at 3150 ms and Add style 1190 at 3400 ms.

A. As shipped
   interaction        input  processing  presentation    total
   Sort by price     390 ms      420 ms        165 ms   975 ms
   Sort by newest      0 ms      420 ms        157 ms   577 ms
   Add style 1182    427 ms        3 ms         37 ms   467 ms
   Add style 1190    217 ms        3 ms         45 ms   265 ms
   DOM elements 60400   longest task 800 ms
   INP 975 ms from Sort by price where processing is the largest phase

B. Hydrate in 40 ms slices
   interaction        input  processing  presentation    total
   Sort by price      30 ms      420 ms        157 ms   607 ms
   Sort by newest      0 ms      420 ms        157 ms   577 ms
   Add style 1182    427 ms        3 ms         37 ms   467 ms
   Add style 1190    217 ms        3 ms         45 ms   265 ms
   DOM elements 60400   longest task 420 ms
   INP 607 ms from Sort by price where processing is the largest phase

C. Paint the pressed button first and then yield
   interaction        input  processing  presentation    total
   Sort by price      30 ms        2 ms         39 ms    71 ms
   Sort by newest      0 ms        2 ms         39 ms    41 ms
   Add style 1182    475 ms        3 ms         37 ms   515 ms
   Add style 1190    265 ms        3 ms         45 ms   313 ms
   DOM elements 60400   longest task 420 ms
   INP 515 ms from Add style 1182 where input delay is the largest phase

D. Sort in a Web Worker
   interaction        input  processing  presentation    total
   Sort by price      30 ms        2 ms         39 ms    71 ms
   Sort by newest      0 ms        2 ms         39 ms    41 ms
   Add style 1182      0 ms        3 ms         48 ms    51 ms
   Add style 1190    225 ms        3 ms         37 ms   265 ms
   DOM elements 60400   longest task 122 ms
   INP 265 ms from Add style 1190 where input delay is the largest phase

E. Render only the visible cards
   interaction        input  processing  presentation    total
   Sort by price      30 ms        2 ms          9 ms    41 ms
   Sort by newest      0 ms        2 ms          9 ms    11 ms
   Add style 1182      0 ms        3 ms         18 ms    21 ms
   Add style 1190      0 ms        3 ms          8 ms    11 ms
   DOM elements 700   longest task 40 ms
   INP 41 ms from Sort by price where input delay is the largest phase

INP after each step: A 975 ms   B 607 ms   C 515 ms   D 265 ms   E 41 ms
```

Here is what each part does.

1. **handler.** Runs a tap. A sort tap does all its work at once or paints the button and posts the rest from rAF.
2. **sortAndRender.** Sorts on the main thread or in the worker and then renders the grid.
3. **frame.** Runs rAF callbacks at the next frame boundary. It charges layout for every element and paint for every changed one.
4. **simulate.** Runs the oldest ready task and renders after any change.

Step B cuts the first tap's wait to 30 ms. Step C makes both sort taps good but INP only drops to 515 ms because the deferred sort blocks Add style 1182 for 475 ms. In step D the grid render and its heavy frame become the new blocker. Step E keeps 700 elements instead of 60400 and every phase becomes small. The costs are assumptions but real traces show the same order of bottlenecks.

Try these changes yourself.

1. Set SLICE to 120 and watch step E rise to 89 ms.
2. Move the last tap to 3700 ms. Step D drops to 71 ms only because the tap missed the big render.
3. Raise STYLES to 12000. Step A climbs to 1237 ms while step E stays at 41 ms.

---

## 12. Common Mistakes

These keep INP poor after weeks of work.

- Reading one INP for the whole site instead of per page and target.
- Testing taps on a fast laptop with no CPU throttling.
- Yielding without shrinking the work so the next tap pays for it.
- Painting nothing in the handler so the metric looks good.
- Keeping thousands of rows in the DOM and blaming React for slow frames.

---

## 13. Interview Questions

These check that you can split INP and fix each phase.

| Question | Short Answer |
|---|---|
| What are the three phases of an interaction? | Input delay and processing duration and presentation delay up to the next paint. |
| How do you find the slow phase in the field? | The `web-vitals` attribution build grouped by page and interaction target. |
| What does the Long Animation Frames API add? | The scripts in a slow frame with their source file and function and duration. |
| How do you cut processing for a sort button? | Paint the pressed state and yield. Then sort in a worker with precomputed keys. |
| Is showing a spinner cheating INP? | Not if it is real feedback and the work follows at once. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- INP is input delay plus processing plus presentation delay.
- Read the phases with `web-vitals` attribution and the DevTools Interactions track.
- Long Animation Frames names the scripts behind a slow frame.
- Group INP by page and target and load state before fixing.
- Hydrate in pieces and trim startup and third party scripts.
- Paint feedback first and move heavy work to a worker.
- Keep the DOM small and virtualize long lists.

The next lesson **Cumulative Layout Shift Fixes** deals with pages that jump around while people read and tap.
