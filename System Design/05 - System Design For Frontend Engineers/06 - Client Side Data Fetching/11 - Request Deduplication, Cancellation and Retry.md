# Request Deduplication, Cancellation and Retry

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/request-deduplication-cancellation-and-retry

Watch the Network panel while a busy product page loads. The same request for the same item often goes out five times. An old search reply lands after a newer one and paints the wrong list. One 503 on a weak link becomes a full page error when a second attempt would have worked. The fixes are small. Share the duplicate and cancel what nobody needs and retry only what can pass.

![Five components share one request. Aborting the old search keeps the list in step with the box. Growing random waits load the lot on the fourth attempt](../images/request-deduplication-cancellation-and-retry/overview.png)

*Three small rules for requests that repeat or go stale or fail.*

This lesson covers where duplicates come from and how one shared promise removes them. Then come AbortController and out of order replies and which failures deserve a retry with backoff and jitter. A ship salvage marketplace from Bhavnagar lives through all three.

---

## 1. Understanding Deduplication, Cancellation and Retry

These words come up whenever a screen talks to a busy or distant server.

- **Duplicate request:** The same request sent again while the first is still running.
- **Deduplication:** Callers asking for the same key while a request is in flight share it.
- **AbortController:** A browser object whose `signal` cancels a fetch.
- **Stale reply:** A reply to a question the user is no longer asking.
- **Retryable error:** A failure that may pass on its own such as a dropped signal or a busy server.
- **Exponential backoff:** Waiting longer before each new attempt. The ceiling usually doubles.
- **Jitter:** A random part of the wait so many clients do not retry at the same instant.

> 💡 **Think of It Like This**
> 
> A power cut hits your lane one summer evening. Five people at home want to call the electricity helpline but your father is already on the phone. Everyone waits for his answer.
> 
> The line is busy because the whole colony is calling. He waits one minute and then two and then four while each neighbour waits a slightly different time. When a recorded voice says to call after thirty minutes he waits thirty. When the operator says his consumer number is wrong he stops dialling.
> 
> The power returns before the lineman arrives so he calls off the visit. The lineman may already be halfway there.
> 
> **One call for five people is deduplication. Cancelling the visit is an abort and the lineman's ride is server work that already happened. Growing waits are backoff and different waits are jitter. The recorded voice is Retry-After and the wrong number is a 400 that no retry fixes.**

---

## 2. Where Duplicate Requests Come From

Duplicates rarely come from one bad line of code. They grow out of normal habits that each look harmless.

| Cause | What Happens |
|---|---|
| Several components need the same data | Title and gallery and price box each fetch the lot on mount |
| Double clicks | A Refresh button tapped twice sends two identical GETs |
| React StrictMode | In development every effect runs twice |
| Refetch on focus | Coming back from WhatsApp refetches every stale query on screen |
| A slow first reply | A second screen mounts before the reply lands and asks again |

StrictMode doubles effects only in development. It reminds you that every effect needs a cleanup and a fetch cleans up with an abort.

---

## 3. Sharing One Promise per Key

The fix is to remember each request while it runs. A second caller with the same key gets the same promise.

```js
const inFlight = new Map();

function getOnce(key, load) {
  if (!inFlight.has(key)) {
    inFlight.set(key, load().finally(() => inFlight.delete(key)));
  }
  return inFlight.get(key);
}

const loadLot = (id) => getOnce(`lot:${id}`, () => fetch(`/api/lots/${id}`).then((r) => r.json()));
```

All five components get the same parsed object. The `finally` line clears the entry when the reply lands so the next call fetches again.

![Five lot page components ask the in flight map for one key. Only the first caller sends a GET and one reply reaches all five](../images/request-deduplication-cancellation-and-retry/dedupe.png)

*Five callers and one request. The map forgets the key when the reply lands.*

That last detail separates two ideas that people often mix up.

- **Deduplication**: Shares a request that is still running. It lasts until the reply lands and never serves an old answer.
- **Caching**: Keeps the answer after it lands. It lasts seconds or minutes and decides when an answer is too old.

Query libraries do both. In TanStack Query every component that asks for `["lot", id]` during a fetch joins it and `staleTime` decides what happens after. SWR also ignores repeats of a key for `dedupingInterval` which is two seconds unless you change it.

```js
const lotQuery = (id) => ({
  queryKey: ["lot", id],
  queryFn: ({ signal }) => fetch(`/api/lots/${id}`, { signal }).then((r) => r.json()),
  staleTime: 60_000,
});

export const useLot = (id) => useQuery(lotQuery(id));
```

Five components can now call `useLot(id)` and the Network panel shows one request.

---

## 4. Cancelling a Request With AbortController

A request should stop once nobody needs its answer. That means on unmount and on route change and when a newer request replaces it.

```js
function BidHistory({ lotId }) {
  const [bids, setBids] = useState([]);
  const [error, setError] = useState(null);

  useEffect(() => {
    const controller = new AbortController();
    fetch(`/api/lots/${lotId}/bids`, { signal: controller.signal })
      .then((r) => r.json())
      .then(setBids)
      .catch((err) => {
        if (err.name !== "AbortError") setError(err);
      });
    return () => controller.abort();
  }, [lotId]);

  return <BidList bids={bids} error={error} />;
}
```

The cleanup runs on unmount and before the effect runs for a new id. The aborted fetch rejects with an `AbortError` which is normal and should never reach the screen. Under StrictMode the first run is aborted by its own cleanup so the duplicate shows as a cancelled row.

TanStack Query passes a signal to every `queryFn`. If you hand it to fetch the request is aborted once no component uses that query. React Router aborts a loader's `request.signal` when the user moves to another route first.

`AbortSignal.timeout(8000)` gives up after eight seconds with a `TimeoutError` so the screen can say the network is slow. Picking the number per network type belongs to the lesson on slow and flaky networks.

```js
try {
  const res = await fetch("/api/lots?ship=coral-star", { signal: AbortSignal.timeout(8000) });
  showLots(await res.json());
} catch (err) {
  if (err.name === "TimeoutError") showSlowNetworkNote();
  else if (err.name !== "AbortError") showError(err);
}
```

> **Golden Rule**
> 
> Aborting only stops the browser from waiting. The server may still run the search or reserve the lot or take the payment. Never treat an abort as an undo.

---

## 5. Out of Order Replies in Search

Search as you type is where cancellation matters most. Replies come back in the order the server finishes them and not the order the keys were pressed.

![Searches for t and te and tea and teak go out 120 ms apart. The reply for t lands last and stays on screen without abort. With abort only teak is drawn](../images/request-deduplication-cancellation-and-retry/race.png)

*The oldest text had the slowest reply and the last word.*

Debounce cuts the number of requests but two can still overlap after a pause. Aborting the previous request on every new one fixes the order.

```js
let controller = null;

async function search(text) {
  controller?.abort();
  controller = new AbortController();
  try {
    const res = await fetch(`/api/search?q=${encodeURIComponent(text)}`, { signal: controller.signal });
    setResults(await res.json());
  } catch (err) {
    if (err.name !== "AbortError") setError(err);
  }
}
```

Some requests cannot be aborted such as a plain promise from an SDK. Number each one and drop any reply that is not the latest.

```js
let latest = 0;

async function search(text) {
  const id = ++latest;
  const items = await searchSdk.query(text);
  if (id !== latest) return;
  setResults(items);
}
```

In TanStack Query put the text in the query key and pass the signal. When the text changes the old query loses its component and gets aborted.

---

## 6. Which Failures Deserve a Retry

A retry helps only when the same request can pass a moment later. Ask whether the failure came from the moment or from the request.

| Failure | Retry? | Why |
|---|---|---|
| Network error or your own timeout | Yes | The signal dropped or the link was slow |
| 408 Request Timeout | Yes | The server gave up waiting |
| 429 Too Many Requests | Yes after Retry-After | The client must slow down |
| 502 and 503 and 504 | Yes | A gateway or server is busy or restarting |
| 400 and 422 | Never | The request is wrong and fails the same way |
| 401 and 403 | Never | The user must log in or get access |
| 404 | Never | A retry will not make the item appear |

A plain 500 is often a bug that fails the same way each time. Many teams allow one retry for a read and none for a write.

![Failures a retry cannot fix show at once. Retryable ones wait for Retry-After or a random backoff and go again until the tries run out](../images/request-deduplication-cancellation-and-retry/retry-rules.png)

*Check the kind of failure first and the clock second.*

`Retry-After` holds seconds or an HTTP date. If it asks for more time than a user will wait show the error instead.

---

## 7. Backoff With Jitter

Instant retries hit a busy server while it is still busy. Exponential backoff doubles the ceiling of each wait. Full jitter then picks a random wait between zero and that ceiling so phones that failed together do not come back together.

With a base of 500 ms the second attempt waits up to 500 ms and the third up to 1,000 ms and the fourth up to 2,000 ms. A cap of 8 s stops the growth.

```js
const RETRYABLE = new Set([408, 429, 502, 503, 504]);
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function retryAfterMs(res) {
  const value = res.headers.get("Retry-After");
  if (!value) return null;
  const seconds = Number(value);
  return Number.isNaN(seconds) ? Math.max(0, Date.parse(value) - Date.now()) : seconds * 1000;
}

export async function fetchWithRetry(url, { tries = 4, baseMs = 500, capMs = 8000, timeoutMs = 8000, signal, ...init } = {}) {
  for (let attempt = 1; ; attempt++) {
    const last = attempt === tries;
    let wait = null;
    try {
      const timeout = AbortSignal.timeout(timeoutMs);
      const res = await fetch(url, { ...init, signal: signal ? AbortSignal.any([signal, timeout]) : timeout });
      if (res.ok || last || !RETRYABLE.has(res.status)) return res;
      wait = retryAfterMs(res);
      if (wait > capMs) return res;
    } catch (err) {
      if (last || signal?.aborted) throw err;
    }
    await sleep(wait ?? Math.random() * Math.min(capMs, baseMs * 2 ** (attempt - 1)));
  }
}
```

Four tries means one request and three retries. A response no retry can fix goes straight back to the caller. The loop also stops when the caller aborts and each attempt gets its own timeout.

TanStack Query already retries a failed query three times in the browser. The wait doubles from one second to a cap of thirty with no jitter and a 404 your `queryFn` throws is retried as well. Give it rules.

```js
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: (failures, err) => failures < 3 && (!err.status || RETRYABLE.has(err.status)),
      retryDelay: (attempt) => Math.random() * Math.min(8000, 500 * 2 ** attempt),
    },
  },
});
```

Its mutations do not retry unless you ask. Keep it that way for writes with no idempotency key.

> **Golden Rule**
> 
> Retry only what can pass. Wait longer each time and add jitter and stop after a few attempts.

---

## 8. Retrying a POST Safely

A GET only reads so sending it twice is harmless. A POST that reserves a lot or takes a payment is different because a timeout does not say whether the server did the work.

The idempotency key from the lesson on the client and server contract fixes that. Create one key per user action and send it on every retry of that action.

```js
function openReserveSheet(lotId) {
  const key = crypto.randomUUID();
  showSheet({
    onConfirm: () => fetchWithRetry(`/api/lots/${lotId}/reserve`, {
      method: "POST",
      headers: { "Content-Type": "application/json", "Idempotency-Key": key },
      body: JSON.stringify({ tokenRupees: 5000 }),
    }),
  });
}
```

The key is made when the sheet opens so a double tap and every retry share it. The server returns the first reservation instead of making a second.

---

## 9. A Real Story: The Lot Drop That Fed on Its Own Retries

Alang near Bhavnagar in Gujarat is one of the largest ship breaking yards in the world. Shops along its road sell teak deck chairs and brass lamps and steering consoles taken out of old ships.

A startup in Bhavnagar put those shops online. Founder Mehul Pandya listed each ship's goods as lots that went live at 11 AM and buyers reserved them with a ₹5,000 token.

In October a cruise ship's furniture went live and the lot pages hung. Frontend developer Nirali Rathod found each lot view sending the same GET five times. Buyers kept sending photos to their carpenters on WhatsApp and each trip back fired five more. The gateway began answering 429 and the shared fetch helper retried every failure three times with no wait.

![Five GETs per lot view met a 429 and then a 503. Each failure was retried three times at once and became four requests](../images/request-deduplication-cancellation-and-retry/storm.png)

*Each failure made more traffic and more traffic made more failures.*

The servers started answering 503 and the helper retried those too. It also retried the reserve POST after a timeout and three buyers paid the token twice.

> 💡 **Step by Step**
> 
> - Nirali moved the lot into one query keyed by its id.
> - A staleTime of 60 seconds stopped the refetch after every trip to WhatsApp.
> - The search box and the filter chips passed the query signal so old requests were aborted.
> - Only network errors and 408 and 429 and 502 and 503 and 504 were retried and at most three times.
> - Waits doubled from 500 ms with full jitter and the helper obeyed Retry-After.
> - The reserve sheet created an idempotency key when it opened.

At the next drop a lot view sent one request in its first minute instead of about fifteen. The share of 429 replies fell from 31 percent to under 1 percent and no buyer paid twice.

---

## 10. Deduplication, Cancellation and Retry in Code

This demo replays the lot page and the search box and the retry loop on a simulated clock. A seeded random function makes the jitter repeat on every run. You need Node.js 18 or newer and no packages.

```js
const clock = { now: 0, tasks: [] };
const later = (ms, fn) => clock.tasks.push({ at: clock.now + ms, fn });
const sleep = (ms) => new Promise((resolve) => later(ms, resolve));
const settle = async () => {
  for (let i = 0; i < 100; i++) await null;
};

async function run(start) {
  clock.now = 0;
  clock.tasks = [];
  let outcome = null;
  start().then((value) => (outcome = { value, at: clock.now }), (error) => (outcome = { error, at: clock.now }));
  await settle();
  while (clock.tasks.length) {
    clock.tasks.sort((a, b) => a.at - b.at);
    const task = clock.tasks.shift();
    clock.now = task.at;
    task.fn();
    await settle();
  }
  return outcome;
}

function createNetwork(handler) {
  const log = [];
  const fetch = (url, { signal } = {}) => new Promise((resolve, reject) => {
    const entry = { url, start: clock.now, try: log.filter((e) => e.url === url).length + 1 };
    log.push(entry);
    const { ms, status = 200, body, headers = {} } = handler(entry);
    let settled = false;
    signal?.addEventListener("abort", () => {
      if (settled) return;
      settled = true;
      entry.aborted = clock.now;
      reject(signal.reason);
    });
    later(ms, () => {
      entry.end = clock.now;
      if (settled) return;
      settled = true;
      if (status === 0) return reject(new TypeError("Failed to fetch"));
      resolve({ ok: status < 300, status, headers: new Map(Object.entries(headers)), json: async () => body });
    });
  });
  return { fetch, log };
}

const timeoutSignal = (ms) => {
  const controller = new AbortController();
  later(ms, () => controller.abort(new DOMException("signal timed out", "TimeoutError")));
  return controller.signal;
};

const t = (ms) => `${ms.toLocaleString("en-IN")} ms`.padStart(9);

const LOT = { id: "L-4471", title: "Teak deck chairs from MV Coral Star", pieces: 24, price: 3800 };
const COMPONENTS = ["LotTitle", "PhotoGallery", "PriceBox", "ShippingQuote", "SellerCard"];

const plain = (fetch) => (key, url) => fetch(url).then((r) => r.json());

function shareInFlight(fetch) {
  const inFlight = new Map();
  return (key, url) => {
    if (!inFlight.has(key)) inFlight.set(key, fetch(url).then((r) => r.json()).finally(() => inFlight.delete(key)));
    return inFlight.get(key);
  };
}

function shareAndKeep(fetch, freshMs) {
  const share = shareInFlight(fetch);
  const cache = new Map();
  return (key, url) => {
    const hit = cache.get(key);
    if (hit && clock.now - hit.at < freshMs) return Promise.resolve(hit.data);
    return share(key, url).then((data) => {
      cache.set(key, { data, at: clock.now });
      return data;
    });
  };
}

async function lotPage(load) {
  const ask = () => Promise.all(COMPONENTS.map(() => load(`lot:${LOT.id}`, `/api/lots/${LOT.id}`)));
  const first = await ask();
  await sleep(20000);
  await ask();
  return first.every((data) => data === first[0]);
}

console.log(`1. Five components on the lot page need lot ${LOT.id}`);
console.log("   way                          on open   back from WhatsApp at 20 s   total   one shared object");
for (const [label, make] of [["fetch in every component", plain], ["share the request in flight", shareInFlight], ["share and keep for 60 s", (f) => shareAndKeep(f, 60000)]]) {
  const { fetch, log } = createNetwork(() => ({ ms: 600, body: { ...LOT } }));
  const out = await run(() => lotPage(make(fetch)));
  const open = log.filter((e) => e.start < 20000).length;
  console.log(`   ${label.padEnd(28)} ${String(open).padEnd(9)} ${String(log.length - open).padEnd(28)} ${String(log.length).padEnd(7)} ${out.value ? "yes" : "no"}`);
}

const CATALOGUE = ["Teak deck chair", "Teak bunk bed", "Tea trolley", "Steel tea urn", "Steering console", "Brass table lamp", "Twin porthole", "Life jacket", "Ship wheel"];
const SEARCH_MS = { t: 900, te: 700, tea: 300, teak: 400 };
const searchNetwork = () => createNetwork(({ url }) => {
  const q = url.split("q=")[1];
  return { ms: SEARCH_MS[q], body: CATALOGUE.filter((name) => name.toLowerCase().includes(q)) };
});

function naiveBox(fetch, say) {
  return (q) => fetch(`/api/search?q=${q}`).then((r) => r.json()).then((items) => say(q, `draws "${q}" with ${items.length} results`));
}

function latestOnlyBox(fetch, say) {
  let latest = 0;
  return (q) => {
    const id = ++latest;
    fetch(`/api/search?q=${q}`).then((r) => r.json()).then((items) => {
      if (id !== latest) return say(null, `drops "${q}" because reply ${id} is older than ${latest}`);
      say(q, `draws "${q}" with ${items.length} results`);
    });
  };
}

function abortingBox(fetch, say) {
  let controller = null;
  return (q) => {
    controller?.abort();
    controller = new AbortController();
    fetch(`/api/search?q=${q}`, { signal: controller.signal })
      .then((r) => r.json())
      .then((items) => say(q, `draws "${q}" with ${items.length} results`))
      .catch((error) => {
        if (error.name === "AbortError") say(null, `aborted "${q}"`);
      });
  };
}

console.log("\n2. Typing teak with one key every 120 ms");
for (const [label, make] of [["no abort", naiveBox], ["drop stale replies by request id", latestOnlyBox], ["abort the previous request", abortingBox]]) {
  const { fetch, log } = searchNetwork();
  let screen = "";
  const say = (q, line) => {
    if (q) screen = q;
    console.log(`   ${t(clock.now)}  ${line}`);
  };
  console.log(`   ${label}`);
  await run(async () => {
    const onInput = make(fetch, say);
    for (const q of ["t", "te", "tea", "teak"]) {
      onInput(q);
      await sleep(120);
    }
  });
  console.log(`   box says "teak" and the list shows "${screen}"`);
  console.log(`   searches run on the server ${log.filter((e) => e.end).length}   replies that reached the page ${log.filter((e) => !e.aborted).length}\n`);
}

const RETRYABLE = new Set([408, 429, 502, 503, 504]);
const TRIES = 4;

function seeded(seed) {
  return () => {
    seed = (seed + 0x6d2b79f5) | 0;
    let x = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    x = (x + Math.imul(x ^ (x >>> 7), 61 | x)) ^ x;
    return ((x ^ (x >>> 14)) >>> 0) / 4294967296;
  };
}

const backoff = (attempt, random, baseMs = 500, capMs = 8000) => Math.round(random() * Math.min(capMs, baseMs * 2 ** (attempt - 1)));

class HttpError extends Error {}

async function fetchWithRetry(fetch, url, { tries = TRIES, timeoutMs = 3000, random, say }) {
  for (let attempt = 1; ; attempt++) {
    const last = attempt === tries;
    say(`try ${attempt} sent`);
    let wait = null;
    let what;
    try {
      const res = await fetch(url, { signal: timeoutSignal(timeoutMs) });
      if (res.ok) {
        say(`try ${attempt} got ${res.status}`);
        return res.json();
      }
      if (last || !RETRYABLE.has(res.status)) {
        say(`try ${attempt} got ${res.status} and stops because ${last ? "no tries are left" : "a retry cannot fix it"}`);
        throw new HttpError(`HTTP ${res.status}`);
      }
      const after = res.headers.get("retry-after");
      if (after) wait = Number(after) * 1000;
      what = `got ${res.status}`;
    } catch (error) {
      if (error instanceof HttpError) throw error;
      what = `failed with ${error.name}`;
      if (last) {
        say(`try ${attempt} ${what} and stops because no tries are left`);
        throw error;
      }
    }
    const reason = wait === null ? "backoff with jitter" : "Retry-After";
    wait ??= backoff(attempt, random);
    say(`try ${attempt} ${what} and waits ${wait.toLocaleString("en-IN")} ms from ${reason}`);
    await sleep(wait);
  }
}

const LOT_TRIES = {
  1: { ms: 9000 },
  2: { ms: 180, status: 503 },
  3: { ms: 120, status: 429, headers: { "retry-after": "2" } },
  4: { ms: 200, body: { ...LOT } },
};

console.log(`3. Loading lot ${LOT.id} on a weak link with at most ${TRIES} tries and a 3 s timeout`);
{
  const { fetch } = createNetwork((e) => (e.url.endsWith("L-9999") ? { ms: 150, status: 404 } : LOT_TRIES[e.try]));
  const say = (line) => console.log(`   ${t(clock.now)}  ${line}`);
  const out = await run(() => fetchWithRetry(fetch, `/api/lots/${LOT.id}`, { random: seeded(11), say }));
  console.log(`   screen shows "${out.value?.title ?? "Could not load this lot"}" at ${t(out.at).trim()}\n`);
  console.log("   lot L-9999 that sold yesterday");
  const gone = await run(() => fetchWithRetry(fetch, "/api/lots/L-9999", { random: seeded(11), say }));
  console.log(`   screen shows "This lot is no longer listed" at ${t(gone.at).trim()}`);
}

console.log("\n4. 200 buyers get a 503 at the same moment. When does each first retry land?");
const slots = (waits) => [0, 1, 2, 3, 4, 5].map((s) => String(waits.filter((w) => Math.floor(w / 100) === s).length).padStart(9));
const random = seeded(2026);
console.log(`   ${"slot starts at".padEnd(16)}${[0, 100, 200, 300, 400, 500].map((s) => `${s} ms`.padStart(9)).join("")}`);
console.log(`   ${"fixed 500 ms".padEnd(16)}${slots(Array(200).fill(500)).join("")}`);
console.log(`   ${"full jitter".padEnd(16)}${slots(Array.from({ length: 200 }, () => backoff(1, random))).join("")}`);
```

Save the file as dedupe_abort_retry.mjs and run `node dedupe_abort_retry.mjs` in a terminal.

```plaintext
1. Five components on the lot page need lot L-4471
   way                          on open   back from WhatsApp at 20 s   total   one shared object
   fetch in every component     5         5                            10      no
   share the request in flight  1         1                            2       yes
   share and keep for 60 s      1         0                            1       yes

2. Typing teak with one key every 120 ms
   no abort
      540 ms  draws "tea" with 4 results
      760 ms  draws "teak" with 2 results
      820 ms  draws "te" with 5 results
      900 ms  draws "t" with 8 results
   box says "teak" and the list shows "t"
   searches run on the server 4   replies that reached the page 4

   drop stale replies by request id
      540 ms  drops "tea" because reply 3 is older than 4
      760 ms  draws "teak" with 2 results
      820 ms  drops "te" because reply 2 is older than 4
      900 ms  drops "t" because reply 1 is older than 4
   box says "teak" and the list shows "teak"
   searches run on the server 4   replies that reached the page 4

   abort the previous request
      120 ms  aborted "t"
      240 ms  aborted "te"
      360 ms  aborted "tea"
      760 ms  draws "teak" with 2 results
   box says "teak" and the list shows "teak"
   searches run on the server 4   replies that reached the page 1

3. Loading lot L-4471 on a weak link with at most 4 tries and a 3 s timeout
        0 ms  try 1 sent
    3,000 ms  try 1 failed with TimeoutError and waits 256 ms from backoff with jitter
    3,256 ms  try 2 sent
    3,436 ms  try 2 got 503 and waits 530 ms from backoff with jitter
    3,966 ms  try 3 sent
    4,086 ms  try 3 got 429 and waits 2,000 ms from Retry-After
    6,086 ms  try 4 sent
    6,286 ms  try 4 got 200
   screen shows "Teak deck chairs from MV Coral Star" at 6,286 ms

   lot L-9999 that sold yesterday
        0 ms  try 1 sent
      150 ms  try 1 got 404 and stops because a retry cannot fix it
   screen shows "This lot is no longer listed" at 150 ms

4. 200 buyers get a 503 at the same moment. When does each first retry land?
   slot starts at       0 ms   100 ms   200 ms   300 ms   400 ms   500 ms
   fixed 500 ms            0        0        0        0        0      200
   full jitter            47       42       33       33       45        0
```

Here is what each part of the code does.

1. **createNetwork and timeoutSignal.** A fake fetch that honours an abort signal while the server still finishes.
2. **shareInFlight and shareAndKeep.** One promise per key with and without a 60 second cache.
3. **naiveBox and latestOnlyBox and abortingBox.** Three search boxes typing teak.
4. **fetchWithRetry.** Retries only retryable codes with full jitter and obeys Retry-After.

In part 1 five requests become one and the cache removes the second wave. In part 2 only abort spares the page three useless replies while the server still runs four searches. Part 3 stops at once on the 404. Part 4 puts all 200 retries in one slot without jitter.

Try these changes yourself.

1. Set TRIES to 3 and watch the 429 end the load with an error.
2. Give the search for t a delay of 100 ms and see which box still needs a fix.

---

## 11. Common Mistakes

These habits turn a healthy server into a busy one and a correct screen into a wrong one.

- Fetching the same data in five components because each request is small.
- Expecting deduplication to stop refetches after the reply lands.
- Showing an AbortError to the user as a failure.
- Believing an abort undoes the work on the server.
- Retrying a 400 or 401 or 404 that can never pass.
- Using a fixed wait with no jitter or ignoring Retry-After.
- Running retries in a fetch wrapper and again in the query library so four tries become sixteen.
- Sending a POST through automatic retries with no idempotency key.

---

## 12. Interview Questions

These questions check whether you can control requests that repeat or go stale or fail.

| Question | Short Answer |
|---|---|
| How do you dedupe in flight requests? | Keep a map from key to promise and clear the entry when it settles. |
| How is dedupe different from caching? | Dedupe shares a running request. A cache keeps the answer and decides when it is too old. |
| How do you stop an old search reply from winning? | Abort the old request. If you cannot abort then drop replies whose id is not the latest. |
| Does aborting stop the work on the server? | No. It only stops the browser from waiting. |
| Which errors should a client retry? | Network errors and 408 and 429 and 502 and 503 and 504. Never 400 or 401 or 403 or 404 or 422. |
| Why add jitter to backoff? | Clients that failed together would retry together and knock the server over again. |
| How do you retry a payment safely? | Send one idempotency key per action and reuse it on every retry. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- One in flight promise per key turns five requests into one.
- Dedupe covers the running request and a cache covers the time after.
- Abort on unmount and route change and when a newer request starts.
- Drop stale replies by id when abort is not possible.
- Retry only failures that can pass with growing random waits and a cap.
- Retry a POST only with an idempotency key.

The next lesson **Batching Requests** shows how to fold many small requests into one when a screen needs data for many items at once.
