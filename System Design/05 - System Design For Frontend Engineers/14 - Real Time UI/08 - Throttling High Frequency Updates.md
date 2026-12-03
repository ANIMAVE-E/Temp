# Throttling High Frequency Updates

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/throttling-high-frequency-updates

A stock feed can push 200 price ticks every second. The screen paints about 60 frames in that second. If every tick writes to the store and renders the table then most of that work is never seen.

![Socket ticks at 200 per second go into a plain buffer that keeps the latest value per symbol and a flush once per frame or tick makes one store write and one render](../images/throttling-high-frequency-updates/overview.png)

*Receive at the network rate and render at the screen rate.*

This lesson covers receive rate versus render rate and conflation. It also covers asking the server for less and hidden tabs and workers. A Node script measures three strategies on one fake feed.

---

## 1. Understanding the Terms

Learn these words first.

- **Receive rate:** How often messages arrive from the socket.
- **Render rate:** How often the UI actually commits a new picture.
- **Buffer:** A plain mutable object outside React state that holds incoming values.
- **Flush:** Moving everything in the buffer into the store in one write.
- **Conflation:** Keeping only the newest value per key and dropping older ones.
- **Staleness:** How long a received value waits before it reaches the screen.

> 💡 **Think of It Like This**
> 
> Picture a traffic constable at a busy junction on Durga Puja night. Volunteers on each road call him on the radio every few seconds about the queue.
> 
> He does not repaint the signboard for every call. Every two minutes he writes the newest queue length for each road. An older call about the same road is simply replaced.
> 
> **The radio calls are socket messages and his notepad is the buffer. Writing the board every two minutes is the flush and replacing old calls per road is conflation.**

---

## 2. Why Rendering Every Message Fails

Each message looks cheap on its own.

![Two columns compare rendering on every message which keeps the main thread busy against buffering and flushing which makes one write per frame](../images/throttling-high-frequency-updates/rates.png)

*The same feed with two very different costs.*

A store write wakes every subscribed component and React diffs the table. At 200 ticks a second that cycle never stops. **The Main Thread and Long Tasks** showed what happens next. A tap on the Buy button waits behind queued renders and INP climbs.

**Debounce and Throttle** wrapped events the user fires. Here the source is the server and it does not slow down for you. **Memoization and Avoiding Re-renders** trims the cost of each render. It cannot fix the count.

---

## 3. Separate Receive Rate From Render Rate

The socket handler should only record the value.

Keep a plain `Map` outside React state. The message handler writes into it and schedules one flush. The flush copies the whole map into the store in a single write. With `requestAnimationFrame` you get at most one render per painted frame. For a big table a fixed interval such as 250 ms is calmer and still feels live.

```js
const pending = new Map();
let scheduled = false;

socket.onmessage = (event) => {
  const tick = JSON.parse(event.data);
  pending.set(tick.symbol, tick);
  if (!scheduled) {
    scheduled = true;
    requestAnimationFrame(flush);
  }
};

function flush() {
  scheduled = false;
  if (pending.size === 0) return;
  const batch = Object.fromEntries(pending);
  pending.clear();
  usePriceStore.setState((state) => ({
    prices: { ...state.prices, ...batch },
    updatedAt: Date.now(),
  }));
}
```

Because the map is keyed by symbol this is conflation as well as batching. Ten ticks for RELIANCE inside one frame become one value. Use a queue only when every message matters such as chat lines or trade history. Prices and scores and sensor readings need nothing older.

> **Golden Rule**
> 
> Golden Rule: The socket decides how fast data arrives. The screen decides how fast you render. Never let the first one set the second.

---

## 4. Ask the Server to Send Less

The cheapest message is the one never sent.

![Two columns list server side levers such as visible row subscriptions and per subscription frequency against client side levers such as workers and hidden tab pauses and virtualization](../images/throttling-high-frequency-updates/levers.png)

*Cut volume at the source before shaping it in the browser.*

Subscribe only to rows on screen and unsubscribe as they scroll away. Ask for a frequency per subscription. The order book you are trading needs every tick while a watchlist sidebar is fine with one update a second. Many feeds can also throttle on the server or send snapshots instead of deltas.

When the tab is hidden the Page Visibility API fires `visibilitychange`. Pause or unsubscribe then. On return fetch a snapshot and resume. **Syncing Real Time Data with the Client Store** explains how that snapshot merges safely.

---

## 5. Workers, Visible Rows and Freshness

Some feeds stay heavy even after trimming.

![A worker parses raw frames and posts one batch per interval to the main thread which merges it into the store and renders visible rows with a last updated time](../images/throttling-high-frequency-updates/pipeline.png)

*Parsing moves off the main thread and rendering stays small.*

Parsing large binary frames is slow. Move it into a worker as in **Web Workers and OffscreenCanvas**. The worker keeps its own conflated map and posts one batch per interval. Then render only visible rows with **List Virtualization**.

A last updated label keeps trust when you render slower. A brief colour flash on changed cells helps and **Animation Performance** keeps it cheap. Check results in **Browser DevTools Performance Panel** and watch long animation frames in the field. **Live Cursors** and **Real Time Charts and Tickers** apply these ideas later.

| Feed | Sensible render rate |
|---|---|
| Order book you trade from | Every frame |
| Large watchlist table | Every 250 ms |
| Factory sensor dashboard | Once a second |
| Hidden tab | Nothing until it is visible |

---

## 6. A Real Story: The Trading Terminal That Froze at 9:15

A small brokerage in Hazaribagh in Jharkhand runs a web terminal where clients watch live prices and place orders.

Frontend lead Anupriya Oraon owned the terminal. Rajeshwar Munda ran the price socket and support head Sushmita Soren handled client calls.

> 💡 **Step by Step**
> 
> - Clients told Sushmita the Buy button lagged for seconds after the market opened.
> - Anupriya recorded a profile and saw a store write and a full table render for every tick.
> - She added a map keyed by symbol and one flush per animation frame. Input lag vanished.
> - Rajeshwar noticed hidden tabs still parsing ticks and draining laptop batteries. Hidden tabs now unsubscribe and fetch a snapshot when shown again.
> - The watchlist moved to visible row subscriptions with a 250 ms flush and a last updated label.

![Three bugs on the Hazaribagh trading terminal with the root cause and the fix for each](../images/throttling-high-frequency-updates/story.png)

*Three changes made the terminal feel fast at market open.*

---

## 7. Measuring Three Strategies in Node

This Node.js 18 script uses no packages and a fake clock. It plays two seconds of 200 ticks a second across 20 symbols.

```js
const SYMBOLS = [
  "RELIANCE", "TCS", "INFY", "HDFCBANK", "ICICIBANK", "SBIN", "ITC", "LT", "AXISBANK", "WIPRO",
  "MARUTI", "TITAN", "ONGC", "NTPC", "BHARTIARTL", "HCLTECH", "SUNPHARMA", "ASIANPAINT", "KOTAKBANK", "TATASTEEL",
];
const DURATION_MS = 2000;
const GAP_MS = 5;

function makeFeed() {
  let seed = 42;
  const next = () => {
    seed = (seed * 1103515245 + 12345) % 2147483648;
    return seed / 2147483648;
  };
  const prices = new Map(SYMBOLS.map((s, i) => [s, 1000 + i * 50]));
  const feed = [];
  for (let t = 0; t < DURATION_MS; t += GAP_MS) {
    const hot = next() < 0.6;
    const symbol = hot ? SYMBOLS[Math.floor(next() * 4)] : SYMBOLS[4 + Math.floor(next() * 16)];
    const price = Math.round((prices.get(symbol) + (next() - 0.5) * 4) * 100) / 100;
    prices.set(symbol, price);
    feed.push({ t, symbol, price });
  }
  return feed;
}

function renderEveryMessage(feed) {
  const store = new Map();
  let writes = 0;
  for (const msg of feed) {
    store.set(msg.symbol, msg.price);
    writes++;
  }
  return { store, writes, dropped: 0, worstStale: 0 };
}

function conflateAndFlush(feed, intervalMs) {
  const store = new Map();
  const buffer = new Map();
  let writes = 0;
  let dropped = 0;
  let worstStale = 0;
  let oldestPending = null;
  let cursor = 0;
  const flush = (now) => {
    if (buffer.size === 0) return;
    for (const [symbol, price] of buffer) store.set(symbol, price);
    buffer.clear();
    writes++;
    worstStale = Math.max(worstStale, now - oldestPending);
    oldestPending = null;
  };
  for (let now = 0; now <= DURATION_MS; now++) {
    while (cursor < feed.length && feed[cursor].t === now) {
      const msg = feed[cursor++];
      if (buffer.has(msg.symbol)) dropped++;
      buffer.set(msg.symbol, msg.price);
      if (oldestPending === null) oldestPending = now;
    }
    if (now > 0 && now % intervalMs === 0) flush(now);
  }
  flush(DURATION_MS);
  return { store, writes, dropped, worstStale };
}

const feed = makeFeed();
console.log(`Feed: ${feed.length} messages over ${DURATION_MS} ms across ${SYMBOLS.length} symbols`);
console.log(`Rate: ${feed.length / (DURATION_MS / 1000)} messages per second`);
console.log("");

const runs = [
  ["A render every message", renderEveryMessage(feed)],
  ["B conflate, flush 16 ms", conflateAndFlush(feed, 16)],
  ["C conflate, flush 250 ms", conflateAndFlush(feed, 250)],
];

console.log("Strategy                  Writes  Renders  Dropped  Worst stale");
for (const [name, r] of runs) {
  console.log(
    name.padEnd(26) +
      String(r.writes).padStart(6) +
      String(r.writes).padStart(9) +
      String(r.dropped).padStart(9) +
      `${r.worstStale} ms`.padStart(13)
  );
}
console.log("");

const reference = runs[0][1].store;
for (const [name, r] of runs.slice(1)) {
  const same = SYMBOLS.every((s) => r.store.get(s) === reference.get(s));
  console.log(`${name.split(" ")[0]} final prices match A: ${same}`);
}
console.log(`Sample RELIANCE ${reference.get("RELIANCE")} and TATASTEEL ${reference.get("TATASTEEL")}`);
```

Save it as feed.mjs and run `node feed.mjs` to see this output.

```plaintext
Feed: 400 messages over 2000 ms across 20 symbols
Rate: 200 messages per second

Strategy                  Writes  Renders  Dropped  Worst stale
A render every message       400      400        0         0 ms
B conflate, flush 16 ms      125      125       46        16 ms
C conflate, flush 250 ms       8        8      277       250 ms

B final prices match A: true
C final prices match A: true
Sample RELIANCE 993.06 and TATASTEEL 1945.81
```

Rendering every message cost 400 writes. A 16 ms flush cut that to 125 and no value waited more than one frame. A 250 ms flush needed only 8 writes and dropped 277 values nobody would have seen. All three ended on the same prices.

---

## 8. Common Mistakes

These show up in most live dashboards.

- **Store write per message.** Render count follows the network instead of the screen.
- **Buffer inside React state.** Writing to the buffer itself triggers renders.
- **Queue where latest wins.** Old prices pile up and get replayed for nothing.
- **Busy hidden tabs.** Battery and CPU go to a screen nobody sees.
- **No freshness hint.** Users cannot tell slow rendering from a dead feed.

---

## 9. Interview Questions

Expect these in any trading or live score design round.

| Question | Short Answer |
|---|---|
| Why not render every message? | Renders pile up on the main thread and input lags. |
| Where do incoming ticks go first? | Into a plain map outside React state. |
| What is conflation? | Keeping only the latest value per key before a flush. |
| Frame flush or fixed interval? | Frame for fast visuals and an interval for big tables. |
| What do you do with a hidden tab? | Pause or unsubscribe and load a snapshot on return. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Receive at the network rate and render at the screen rate.
- Buffer ticks in a plain map keyed by id and flush once per frame or interval.
- Conflate where only the newest value matters and queue only when every message counts.
- Ask the server for visible rows and a sensible frequency per view.
- Pause hidden tabs and move heavy parsing into a worker.
- Show a last updated time and measure with the Performance panel.

The next lesson is **Optimistic UI with Conflicts**.
