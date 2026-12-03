# Real Time Charts and Tickers

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/real-time-charts-and-tickers

In **Live Feeds and New Content Banners** new items waited politely behind a pill. Prices and sensor readings cannot wait. A trading screen may get fifty ticks a second. The chart must stay smooth for hours and the numbers readable.

![Ticks go into a ring buffer and are downsampled to pixel columns then drawn once per frame while ticker rows flash with an arrow and sign](../images/real-time-charts-and-tickers/overview.png)

*One pipeline feeds both the live chart and the ticker.*

This lesson covers the choice of renderer and ring buffers and downsampling. Then come tickers and accessibility and libraries. A Node script proves the main ideas.

---

## 1. Understanding the Terms

Learn these words first.

- **Tick:** One new value from the feed with its timestamp.
- **Time window:** The last few minutes of data the chart shows.
- **Ring buffer:** A fixed size array that overwrites its oldest slot when full.
- **Downsampling:** Reducing many points to fewer for drawing only.
- **Ticker:** A row or table of prices that changes in place.
- **Stale data:** Values shown after the feed has stopped sending.

> 💡 **Think of It Like This**
> 
> Picture the ECG monitor beside a bed in a taluka hospital ward. A bright line sweeps across the screen and draws each heartbeat.
> 
> The screen never grows wider. When the line reaches the right edge it starts again on the left and wipes the oldest trace.
> 
> The machine also stays quiet for normal beats. It beeps only when something needs the nurse.
> 
> **The fixed screen is the ring buffer. The quiet machine is a ticker that does not announce every change.**

---

## 2. SVG or Canvas or WebGL

The renderer decides how many points you can draw before the page stutters.

SVG makes each point a DOM node. That is easy to style and accessible but slows past a few thousand points. Canvas paints pixels on one bitmap and scales to many thousands. WebGL uses the graphics card for millions.

![SVG uses one DOM node per point and slows past a few thousand while Canvas draws pixels fast and WebGL handles millions but is hard to write](../images/real-time-charts-and-tickers/renderers.png)

*Canvas is the usual default for live charts.*

---

## 3. Ring Buffers and Sliding Windows

A growing array is the most common memory leak in live charts.

After a full day a growing array holds millions of objects and garbage collection pauses the chart. A ring buffer allocates its slots once. When full the next point overwrites the oldest one.

![A new point is written at the end position and when the buffer is full the start moves forward so the oldest point is overwritten](../images/real-time-charts-and-tickers/ring.png)

*Capacity is fixed so memory never grows.*

A five minute window at ten ticks a second needs 3000 slots. Use a time based x axis that slides to end at the current time.

Redraw only what changed. Some charts shift the bitmap left with `drawImage` and paint only the new strip.

---

## 4. Downsampling Without Losing Spikes

A chart 600 pixels wide cannot show 3000 points anyway.

Naive sampling keeps every fifth point and drops short spikes. Keep the lowest and highest value of every pixel column instead so spikes survive. The LTTB algorithm is another choice that keeps the points which best preserve the shape.

![Every fifth point skips short spikes and makes the chart look calm while min and max per column keeps the spike as the column high](../images/real-time-charts-and-tickers/downsample.png)

*Downsample for display only and keep raw data in the buffer.*

> **Golden Rule**
> 
> Golden Rule: Downsample only what you draw. The buffer keeps raw values so tooltips and exports stay exact.

---

## 5. Drawing Once per Frame

Ticks arrive faster than the screen refreshes.

Mark the chart dirty and draw in `requestAnimationFrame` at most once per frame. Skip drawing when the tab is hidden. This is conflation from **Throttling High Frequency Updates** applied to pixels.

```js
let dirty = false;

socket.onmessage = (e) => {
  ring.push(JSON.parse(e.data));
  dirty = true;
};

function frame(now) {
  if (dirty && !document.hidden) {
    const visible = ring.since(now - WINDOW_MS);
    drawLine(ctx, minMaxBuckets(visible, canvas.width));
    dirty = false;
  }
  requestAnimationFrame(frame);
}

requestAnimationFrame(frame);
```

For heavy charts move the drawing into a worker with OffscreenCanvas as shown in **Web Workers and OffscreenCanvas**.

---

## 6. Building a Price Ticker

A ticker is a list of numbers that change in place.

| Need | How to build it |
|---|---|
| Show direction | Flash green or red with an up or down arrow and a plus or minus sign |
| Stop digit jitter | Use `font-variant-numeric: tabular-nums` so every digit takes the same width |
| Format prices | Intl.NumberFormat with the user locale and currency |
| Feed stopped | Grey the row and show a stale badge with the last update time |

Colour alone fails for colour blind users as **Color Contrast and Visual Accessibility** explained. The arrow and the sign carry the meaning. **Date, Time and Number Formatting** covered Intl.NumberFormat for rupees and grouping. Fade the flash on the compositor as in **Animation Performance**.

```css
.price {
  font-variant-numeric: tabular-nums;
  text-align: right;
}

.flash-up { background: #dcfce7; }
.flash-down { background: #fee2e2; }

@media (prefers-reduced-motion: reduce) {
  .ticker-track { animation: none; overflow-x: auto; }
}
```

---

## 7. Accessibility and Libraries

A canvas is a picture to a screen reader.

Give every chart a text summary and a table view. Keep `aria-live` off for tickers because fifty announcements a second is noise. Add a button that reads the current summary on demand through a region from **Live Regions for Dynamic Content**. A scrolling ticker should stop under reduced motion.

| Library | Best for |
|---|---|
| uPlot | Very fast canvas time series with small bundle size |
| Lightweight canvas chart libraries | Financial candles and price lines |
| Chart.js and ECharts | General dashboards with many chart types |
| D3 | Fully custom charts where you control every mark |

---

## 8. A Real Story: The Cashew Price Board

A small agritech startup in Vengurla on the Konkan coast runs a web app with live cashew prices for traders.

Frontend engineer Rujuta Sabnis owned the price screen. Mandar Malvankar ran the price feed and Ninad Redkar handled trader support.

> 💡 **Step by Step**
> 
> - Traders told Ninad their laptops froze by evening. Rujuta found an SVG chart adding one node per tick.
> - She moved to Canvas with a ring buffer of 3000 slots.
> - A trader missed a sudden price jump. Every fifth point was drawn so she kept the column highs and lows instead.
> - When the feed dropped old prices looked live. Mandar added tick times and Rujuta showed a stale badge after five quiet seconds.
> - She added arrows and signs beside the colours and a summary button.

![Three bugs in the Vengurla cashew price app with the root cause and the fix for each](../images/real-time-charts-and-tickers/story.png)

*Canvas and min max downsampling and a stale badge fixed the price board.*

---

## 9. Simulating Charts and Tickers in Node

This Node.js 18 script uses no packages and a seeded random generator.

```js
function seeded(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

class RingBuffer {
  constructor(capacity) {
    this.capacity = capacity;
    this.data = new Array(capacity);
    this.start = 0;
    this.size = 0;
  }
  push(point) {
    const end = (this.start + this.size) % this.capacity;
    this.data[end] = point;
    if (this.size < this.capacity) this.size++;
    else this.start = (this.start + 1) % this.capacity;
  }
  at(i) {
    return this.data[(this.start + i) % this.capacity];
  }
  toArray() {
    return Array.from({ length: this.size }, (_, i) => this.at(i));
  }
}

const rand = seeded(42);
const ring = new RingBuffer(300);
let value = 100;
for (let i = 0; i < 1000; i++) {
  value += (rand() - 0.5) * 2;
  const y = i === 837 ? value + 80 : value;
  ring.push({ t: i * 100, y: Math.round(y * 100) / 100 });
  if (i === 99 || i === 299 || i === 599 || i === 999) {
    console.log(`pushed ${String(i + 1).padStart(4)} points  stored ${ring.size}  slots ${ring.data.length}`);
  }
}
const points = ring.toArray();
console.log(`window ${points[0].t} ms to ${points[points.length - 1].t} ms`);
console.log("");

function minMaxBuckets(pts, columns) {
  const per = pts.length / columns;
  const out = [];
  for (let c = 0; c < columns; c++) {
    const slice = pts.slice(Math.floor(c * per), Math.floor((c + 1) * per));
    let min = slice[0];
    let max = slice[0];
    for (const p of slice) {
      if (p.y < min.y) min = p;
      if (p.y > max.y) max = p;
    }
    out.push(min.t <= max.t ? [min, max] : [max, min]);
  }
  return out.flat();
}

const everyFifth = points.filter((_, i) => i % 5 === 0);
const minMax = minMaxBuckets(points, 60);
const peak = (pts) => pts.reduce((a, b) => (b.y > a.y ? b : a));
const truePeak = peak(points);
console.log(`raw points        ${points.length}  peak ${truePeak.y.toFixed(2)} at ${truePeak.t} ms`);
console.log(`every 5th point   ${everyFifth.length}   peak ${peak(everyFifth).y.toFixed(2)}  spike kept ${peak(everyFifth).t === truePeak.t}`);
console.log(`min max per col   ${minMax.length}  peak ${peak(minMax).y.toFixed(2)} spike kept ${peak(minMax).t === truePeak.t}`);
console.log("");

const money = new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", minimumFractionDigits: 2, maximumFractionDigits: 2 });
const change = new Intl.NumberFormat("en-IN", { signDisplay: "exceptZero", minimumFractionDigits: 2, maximumFractionDigits: 2 });
const pct = new Intl.NumberFormat("en-IN", { style: "percent", signDisplay: "exceptZero", minimumFractionDigits: 2, maximumFractionDigits: 2 });

function tickerRow(name, oldPrice, newPrice, lastTickAt, now) {
  const diff = newPrice - oldPrice;
  const arrow = diff > 0 ? "▲" : diff < 0 ? "▼" : "■";
  const flash = diff > 0 ? "up" : diff < 0 ? "down" : "flat";
  const stale = now - lastTickAt > 5000 ? "STALE" : "live";
  return [
    name.padEnd(6),
    money.format(oldPrice).padStart(10),
    money.format(newPrice).padStart(10),
    arrow,
    change.format(diff).padStart(7),
    pct.format(diff / oldPrice).padStart(7),
    flash.padEnd(4),
    stale,
  ].join("  ");
}

const now = 60000;
console.log("grade    old price   new price      change      pct  flash state");
console.log(tickerRow("W180", 1012.5, 1024.75, 59200, now));
console.log(tickerRow("W240", 865.4, 851.1, 58800, now));
console.log(tickerRow("W320", 742, 742, 59900, now));
console.log(tickerRow("SPLIT", 1240.0, 1236.6, 51000, now));
```

Save it as charts.mjs and run `node charts.mjs` to see this output.

```plaintext
pushed  100 points  stored 100  slots 300
pushed  300 points  stored 300  slots 300
pushed  600 points  stored 300  slots 300
pushed 1000 points  stored 300  slots 300
window 70000 ms to 99900 ms

raw points        300  peak 200.21 at 83700 ms
every 5th point   60   peak 125.57  spike kept false
min max per col   120  peak 200.21 spike kept true

grade    old price   new price      change      pct  flash state
W180     ₹1,012.50   ₹1,024.75  ▲   +12.25   +1.21%  up    live
W240       ₹865.40     ₹851.10  ▼   -14.30   -1.65%  down  live
W320       ₹742.00     ₹742.00  ■     0.00    0.00%  flat  live
SPLIT    ₹1,240.00   ₹1,236.60  ▼    -3.40   -0.27%  down  STALE
```

After 1000 pushes the buffer holds 300 points. Every fifth point missed the spike while column highs kept 200.21. The ticker rows show arrows and signs with aligned digits and SPLIT is stale.

---

## 10. Common Mistakes

These show up in many live dashboards.

- **Growing an array forever.** Memory climbs until the tab freezes.
- **Drawing on every tick.** The main thread spends all its time painting.
- **Sampling every nth point.** Short spikes vanish from the chart.
- **Colour as the only signal.** Many users cannot tell red from green.

---

## 11. Interview Questions

Expect these in stock dashboard and monitoring tool rounds.

| Question | Short Answer |
|---|---|
| Canvas or SVG for a live chart? | Canvas for thousands of points and SVG for small charts. |
| How do you keep memory flat? | A fixed size ring buffer for the visible time window. |
| How do you draw 3000 points on 600 pixels? | Keep the min and max of each pixel column. |
| How often should the chart redraw? | At most once per animation frame and never when hidden. |
| How do you make a ticker accessible? | Arrows and signs plus an on demand summary with live regions off. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Use Canvas for live charts and WebGL only for millions of points.
- Keep ticks in a ring buffer sized from the window and the tick rate.
- Keep the highs and lows of each pixel column so spikes stay visible.
- Draw once per frame and pause when the tab is hidden.
- Tickers need arrows and signs and tabular digits and a stale state.

The next lesson is **WebRTC Basics for the Frontend**.
