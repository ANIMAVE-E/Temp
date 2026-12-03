# Batching Requests

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/batching-requests

Open a product grid in the Network panel and read the requests. One call fetches 50 items. Then every card wakes up and asks for its own price and its own author. Each request is tiny and looks harmless in the code. Together they fill the queue and the last card paints seconds late. **Batching** collects many small requests made at about the same moment and sends them as one call.

![With one GET per card 50 requests go six at a time and the last price lands at 2,718 ms. A batcher sends 2 bulk calls of 25 and finishes by 350 ms](../images/batching-requests/overview.png)

*Same 50 cards. Two calls instead of fifty on an HTTP/1.1 link.*

This lesson covers N plus 1 on the client and a small DataLoader style batcher. Then come bulk endpoints and GraphQL and analytics queues and batched writes and the cases where batching is a bad idea. A Malayalam bookshop from Kottayam runs through it and the demo replays its home grid.

---

## 1. Understanding Batching

These words come up whenever a screen asks for many small things at once.

- **N plus 1:** One call fetches a list and then each of the N items makes its own call.
- **Bulk endpoint:** An endpoint that takes many ids and returns many items such as `/api/prices?ids=B-1,B-2`.
- **Batch window:** How long the client collects keys before it sends them.
- **Max batch size:** The most keys one call may carry. Extra keys go in the next call.
- **DataLoader:** A small library from Facebook that made this collect and split pattern popular.

> 💡 **Think of It Like This**
> 
> Share autos line up outside a small town railway station. A driver does not leave for one passenger. He waits until six seats fill or until five minutes pass. Then he drops everyone along one route.
> 
> Two sisters going to the same house need only one stop. One passenger bound for the far colony makes the whole auto late. A flat tyre strands all six at once. At midnight on an empty road a private auto is simply faster.
> 
> **Six seats is the max batch size and five minutes is the window. The same house is dedupe of one key. The far colony is one slow item and the flat tyre is a failed batch. The empty road is when you skip batching.**

---

## 2. The N Plus 1 Problem on the Client

Good component habits create this problem on their own. A card that fetches its own data is easy to reuse and easy to test. The trouble starts when a page renders fifty of them.

```js
function BookCard({ book }) {
  const price = useQuery({
    queryKey: ["price", book.id],
    queryFn: () => getJson(`/api/prices/${book.id}`),
  });
  const author = useQuery({
    queryKey: ["author", book.authorId],
    queryFn: () => getJson(`/api/authors/${book.authorId}`),
  });
  return <Card title={book.title} author={author.data?.name} price={price.data?.amount} />;
}
```

A grid of 50 cards now makes one list call and then 100 more.

![One call fetches 50 books. The 50 cards then make 50 price calls and 50 author calls for a total of 101](../images/batching-requests/n-plus-one.png)

*Each card is fine alone. The screen is what pays.*

You will find the same shape on many screens.

| Screen | The N | The Small Call |
|---|---|---|
| Product grid | Cards | Price or stock for each card |
| Comment thread | Comments | Profile of each author |
| Chat list | Conversations | Online status for each person |

Try the simple fix first. If the list reply can carry the data then send it there or join it in the BFF from the earlier lesson. Batching is for when it cannot. Prices may change faster than the list or the data may belong to another service.

---

## 3. Building a DataLoader Style Batcher

The component still asks for one key and still receives one promise. Only the data layer knows the calls were merged.

![A new key joins a queue and a repeated key shares its promise. Chunks go out as bulk calls and the reply is matched by id](../images/batching-requests/batcher.png)

*Many callers go in and one call goes out. Each caller still gets its own answer.*

```js
export function createBatcher(loadMany, { maxBatchSize = 25, waitMs = 0 } = {}) {
  let queue = [];
  const inFlight = new Map();

  function dispatch() {
    const jobs = queue;
    queue = [];
    for (let i = 0; i < jobs.length; i += maxBatchSize) {
      const chunk = jobs.slice(i, i + maxBatchSize);
      loadMany(chunk.map((job) => job.key))
        .then((results) => chunk.forEach((job, j) => {
          if (results[j] instanceof Error) job.reject(results[j]);
          else job.resolve(results[j]);
        }))
        .catch((error) => chunk.forEach((job) => job.reject(error)))
        .finally(() => chunk.forEach((job) => inFlight.delete(job.key)));
    }
  }

  return function load(key) {
    if (inFlight.has(key)) return inFlight.get(key);
    const promise = new Promise((resolve, reject) => {
      if (queue.length === 0) {
        if (waitMs > 0) setTimeout(dispatch, waitMs);
        else queueMicrotask(dispatch);
      }
      queue.push({ key, resolve, reject });
    });
    inFlight.set(key, promise);
    return promise;
  };
}
```

`loadMany` must return one result per key in the same order as the keys. A bulk endpoint may sort its reply its own way and may leave out ids it cannot find.

```json
{
  "items": [
    { "id": "B-1016", "price": 149 },
    { "id": "B-1013", "price": 174 }
  ],
  "errors": { "B-1044": "PRICE_TIMEOUT" }
}
```

So the loader matches by id and never by position.

```js
const loadPrice = createBatcher(async (ids) => {
  const res = await fetch(`/api/prices?ids=${ids.join(",")}`);
  if (!res.ok) throw new Error(`prices failed with ${res.status}`);
  const { items, errors = {} } = await res.json();
  const byId = new Map(items.map((item) => [item.id, item]));
  return ids.map((id) => (errors[id] ? new Error(errors[id]) : byId.get(id) ?? null));
});
```

Each outcome stays on its own card.

| What Came Back | What the Caller Receives | What the Card Shows |
|---|---|---|
| Item in the reply | Resolves with the item | The price |
| Id left out of the reply | Resolves with null | Price not available |
| Id listed in errors | Rejects for that key only | A small retry link |
| The whole call failed | Every key in the chunk rejects | A retry link on those cards |

The card changes by one line. Its `queryFn` now calls `loadPrice(book.id)`. The query library still caches each key and the batcher merges the network calls.

> **Golden Rule**
> 
> One result per key in the same order as the keys. Break that rule and a card shows another book's price with no error anywhere.

---

## 4. Window, Max Size and Dedupe

Three small choices decide how a batcher behaves. The first is how long to wait.

- **Wait for a Microtask**: Adds no real delay and catches every caller in the same tick such as all cards in one render. Callers after an await or in a later render start a new batch.
- **Wait a Few Milliseconds**: Five to ten ms also catches lazy cards and chained hooks. Every request pays that wait even when it is alone.

The second choice is the max size. It protects the server and the URL because many servers and proxies reject URLs over about 8 KB. Smaller chunks also run side by side. In the demo two calls of 25 finish at 350 ms and one call of 50 at 400 ms.

The third is dedupe. It is the shared promise from the lesson on deduplication. In the demo 50 cards ask for 36 authors and only 36 ids leave the page.

The DataLoader library also remembers results for its whole life. A browser tab stays open for hours so clear each key once its reply lands and let your query library decide freshness.

---

## 5. Other Batching Forms You Will Meet

The same idea appears in more places than card grids.

| Form | What It Looks Like | Watch Out For |
|---|---|---|
| Bulk REST read | GET with a list of ids | URL length and a cap on ids |
| GraphQL query batching | Many operations in one HTTP request | Server support and one slow operation |
| Analytics events | A queue flushed in groups | Events lost when the tab closes |
| Debounced autosave | Many edits become one PATCH | Unsaved text on close |
| Bulk action | One POST with many ids | Reporting which items failed |

GraphQL offers two options that people mix up. Query batching sends an array of separate operations in one HTTP request. Apollo does this with `BatchHttpLink` and some servers leave it switched off. One query with many fields is usually better because the server plans it as one operation and the client needs no window. Fragments already compose a screen into one query that way.

Analytics is the easiest win because nobody waits on the answer. The danger is the last few events. A reader switches to WhatsApp and the phone may kill the tab so the flush must run on the way out.

![Each event joins a queue. A full queue or a timer sends it with fetch and keepalive. A hidden page sends it with sendBeacon](../images/batching-requests/event-queue.png)

*Two triggers during the visit and one last chance at the end.*

```js
const queue = [];

function send(transport) {
  if (queue.length === 0) return;
  transport(JSON.stringify(queue.splice(0)));
}

const byFetch = (body) => fetch("/api/events", { method: "POST", body, keepalive: true });
const byBeacon = (body) => navigator.sendBeacon("/api/events", body);

export function track(event) {
  queue.push(event);
  if (queue.length >= 20) send(byFetch);
}

setInterval(() => send(byFetch), 5000);
document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "hidden") send(byBeacon);
});
window.addEventListener("pagehide", () => send(byBeacon));
```

`sendBeacon` hands the data to the browser so the send survives the page closing. It always sends a POST with no custom headers and data in flight is capped at about 64 KB.

Writes can batch too but they need more care. A debounced autosave turns many edits to one draft into one PATCH. A bulk action turns edits to many rows into one POST. Its reply must say which items failed so those rows can roll back on screen.

```js
const markRead = createBatcher(async (ids) => {
  const { failed = [] } = await postJson("/api/notifications/read", { ids });
  return ids.map((id) => (failed.includes(id) ? new Error("not saved") : true));
}, { maxBatchSize: 100, waitMs: 300 });
```

---

## 6. What Batching Costs

A batch trades many small costs for a few larger risks.

| Cost | What Happens | How to Soften It |
|---|---|---|
| Added wait | The first caller waits for the window | A microtask or a few ms |
| One slow item | The reply waits for the slowest id | Smaller chunks or a separate path |
| Failed batch | One 500 fails every card in the chunk | Small chunks and a chunk retry |
| Weaker HTTP caching | POST replies are not cached and each mix of ids is a new URL | Sort the ids and cache per key on the client |

The slow item is the cost people forget. Here one imported book takes 900 ms longer than the rest.

![With one GET per card 49 cards are priced by 400 ms. With a max of 25 only 25 are and with a max of 100 none are](../images/batching-requests/slow-item.png)

*A batch is only as fast as its slowest id.*

HTTP/2 also changed the maths. Over HTTP/1.1 a browser sends about six requests at a time per host so 50 GETs queue in nine waves. HTTP/2 sends them together on one connection with compressed headers. In the demo plain GETs finish at 302 ms on HTTP/2 and beat the batch at 350 ms. The batch still means fewer requests through auth and logging and fewer rate limit hits. It no longer wins on speed alone.

So skip batching in these cases.

- The API runs on HTTP/2 and the page makes only a handful of small GETs.
- The list reply or a BFF can simply carry the data.
- A CDN can serve each id from its cache.
- Items differ a lot in speed and the fast ones must paint first.

> **Golden Rule**
> 
> Batch to remove a cost you measured. Count the calls on the real protocol before you add a window.

---

## 7. A Real Story: The Bookshop Grid That Asked 101 Times

Kottayam in Kerala calls itself the city of letters. It was the first town in India to reach full literacy and many Malayalam publishers grew up there.

A startup there sells Malayalam books online to readers across Kerala and to families working in the Gulf. Founder Anna Kuruvilla asked for a New This Week grid of 50 books on the home page. Frontend developer Jithin Cherian built a tidy BookCard that fetched its own price and its own author.

On office WiFi the grid looked fine. During the Onam sale readers on 4G watched cards fill in for about five seconds. The API sat behind an old load balancer that spoke only HTTP/1.1. So 101 calls queued six at a time and a POST for every card seen joined the same line.

> 💡 **Step by Step**
> 
> - Jithin counted 101 calls for the grid and 38 impression POSTs in one scroll.
> - The backend team added bulk price and author endpoints with a limit of 25 ids.
> - He put one batcher behind each hook so no BookCard had to change.
> - Impressions moved to a queue flushed at 20 events or every 5 seconds.
> - Reports then fell by 16 percent because the last events of each visit vanished. A sendBeacon flush on hidden brought them back.
> - One imported title took 900 ms longer and held up 24 other cards. Imported books moved to their own single calls.

![Before the fix 101 calls took about 5 seconds on 4G and one scroll sent 38 POSTs. After it 6 calls put 49 prices on screen within half a second and 3 sends lose nothing](../images/batching-requests/story.png)

*No card was redesigned. Only the data layer changed.*

Months later the team moved the API to HTTP/2. Plain GETs would now be fast enough but they kept the batcher because the API handled far fewer requests on sale days.

---

## 8. Batching in Code

This demo replays the grid and the scroll on a simulated clock so the numbers repeat on every run. Each call costs a 280 ms trip plus 20 ms and 2 ms per id. You need Node.js 18 or newer and no packages.

```js
const clock = { now: 0, tasks: [] };
const later = (ms, fn) => clock.tasks.push({ at: clock.now + ms, fn });
const settle = async () => {
  for (let i = 0; i < 50; i++) await null;
};

async function run(start) {
  clock.now = 0;
  clock.tasks = [];
  let result;
  start().then((value) => (result = value));
  await settle();
  while (clock.tasks.length) {
    clock.tasks.sort((a, b) => a.at - b.at);
    const task = clock.tasks.shift();
    clock.now = task.at;
    task.fn();
    await settle();
  }
  return result;
}

const ms = (n) => `${n.toLocaleString("en-IN")} ms`;

const BOOKS = Array.from({ length: 50 }, (_, i) => {
  const n = i + 1;
  return { id: `B-${1000 + n}`, authorId: `A-${200 + ((n * 7) % 36)}`, price: 149 + ((n * 37) % 16) * 25 };
});
const PRICE_OF = new Map(BOOKS.map((book) => [book.id, book.price]));
const WITHDRAWN = new Set(["B-1041"]);
const TIMED_OUT = new Set(["B-1044"]);

function serverPrices(ids) {
  const found = ids.filter((id) => !WITHDRAWN.has(id) && !TIMED_OUT.has(id));
  const items = found.map((id) => ({ id, price: PRICE_OF.get(id) }));
  items.sort((a, b) => a.price - b.price || a.id.localeCompare(b.id));
  const errors = Object.fromEntries(ids.filter((id) => TIMED_OUT.has(id)).map((id) => [id, "PRICE_TIMEOUT"]));
  return { items, errors };
}

function createApi({ connections = Infinity, slowMs = {} } = {}) {
  const log = [];
  const waiting = [];
  let open = 0;
  const pump = () => {
    while (open < connections && waiting.length) {
      const job = waiting.shift();
      open++;
      const extra = Math.max(0, ...job.ids.map((id) => slowMs[id] ?? 0));
      later(280 + 20 + 2 * job.ids.length + extra, () => {
        open--;
        job.resolve(job.reply());
        pump();
      });
    }
  };
  const call = (url, ids, reply) => new Promise((resolve) => {
    log.push({ url, ids });
    waiting.push({ ids, reply, resolve });
    pump();
  });
  return { call, log };
}

function createBatcher(loadMany, { maxBatchSize = 25, waitMs = 0 } = {}) {
  let queue = [];
  const inFlight = new Map();
  const dispatch = () => {
    const jobs = queue;
    queue = [];
    for (let i = 0; i < jobs.length; i += maxBatchSize) {
      const chunk = jobs.slice(i, i + maxBatchSize);
      loadMany(chunk.map((job) => job.key))
        .then((results) => chunk.forEach((job, j) => (results[j] instanceof Error ? job.reject(results[j]) : job.resolve(results[j]))))
        .catch((error) => chunk.forEach((job) => job.reject(error)))
        .finally(() => chunk.forEach((job) => inFlight.delete(job.key)));
    }
  };
  return (key) => {
    if (inFlight.has(key)) return inFlight.get(key);
    const promise = new Promise((resolve, reject) => {
      if (queue.length === 0) {
        if (waitMs > 0) later(waitMs, dispatch);
        else queueMicrotask(dispatch);
      }
      queue.push({ key, resolve, reject });
    });
    inFlight.set(key, promise);
    return promise;
  };
}

const onePrice = (api) => async (id) => {
  const { items, errors } = await api.call(`/api/prices/${id}`, [id], () => serverPrices([id]));
  if (errors[id]) throw new Error(errors[id]);
  return items[0] ?? null;
};

const batchedPrices = (api, maxBatchSize, onReply = () => {}) => createBatcher(async (ids) => {
  const reply = await api.call(`/api/prices?ids=${ids.join(",")}`, ids, () => serverPrices(ids));
  onReply(ids, reply);
  const byId = new Map(reply.items.map((item) => [item.id, item]));
  return ids.map((id) => (reply.errors[id] ? new Error(reply.errors[id]) : byId.get(id) ?? null));
}, { maxBatchSize });

const renderGrid = (loadPrice) => Promise.all(BOOKS.map((book) => loadPrice(book.id).then(
  (item) => ({ id: book.id, at: clock.now, item, text: item ? `₹${item.price}` : "Price not available" }),
  (error) => ({ id: book.id, at: clock.now, item: null, text: `Could not load (${error.message})` }),
)));

console.log("1. Prices for 50 book cards on a link with a 280 ms round trip");
console.log("   way                         calls   last price on HTTP/1.1   last price on HTTP/2");
for (const [label, make] of [
  ["one GET per card", onePrice],
  ["batcher with max 25 ids", (api) => batchedPrices(api, 25)],
  ["batcher with max 100 ids", (api) => batchedPrices(api, 100)],
]) {
  const finish = [];
  let calls = 0;
  for (const connections of [6, Infinity]) {
    const api = createApi({ connections });
    const cards = await run(() => renderGrid(make(api)));
    finish.push(Math.max(...cards.map((card) => card.at)));
    calls = api.log.length;
  }
  console.log(`   ${label.padEnd(27)} ${String(calls).padEnd(7)} ${ms(finish[0]).padEnd(24)} ${ms(finish[1])}`);
}

console.log("\n2. Two bulk replies split back to 50 cards");
{
  const api = createApi();
  const onReply = (ids, reply) => {
    const first = reply.items.slice(0, 3).map((item) => item.id).join(" ");
    const missing = ids.length - reply.items.length - Object.keys(reply.errors).length;
    console.log(`   asked ${ids[0]} to ${ids.at(-1)}  got ${reply.items.length} items  ${missing} missing  ${Object.keys(reply.errors).length} error  reply starts ${first}`);
  };
  const cards = await run(() => renderGrid(batchedPrices(api, 25, onReply)));
  for (const n of [1, 2, 3, 41, 44]) console.log(`   card ${String(n).padStart(2)}  ${cards[n - 1].id}  ${cards[n - 1].text}`);
  const own = cards.filter((card, i) => card.id === BOOKS[i].id && (!card.item || card.item.id === card.id)).length;
  console.log(`   cards that got their own book ${own} of 50`);
}

console.log("\n3. Authors for the same 50 cards");
{
  const api = createApi();
  const loadAuthor = createBatcher(async (ids) => {
    await api.call(`/api/authors?ids=${ids.join(",")}`, ids, () => null);
    return ids.map((id) => ({ id }));
  });
  const promises = [];
  await run(async () => {
    BOOKS.forEach((book) => promises.push(loadAuthor(book.authorId)));
    await Promise.all(promises);
  });
  const unique = new Set(BOOKS.map((book) => book.authorId)).size;
  console.log(`   loads asked 50   unique authors ${unique}   calls ${api.log.length}   ids per call ${api.log.map((entry) => entry.ids.length).join(" and ")}`);
  console.log(`   cards 1 and 37 both want ${BOOKS[0].authorId} and share one promise: ${promises[0] === promises[36] ? "yes" : "no"}`);
}

console.log("\n4. Book B-1007 is imported and its price takes 900 ms longer (HTTP/2)");
console.log("   way                         cards priced by 400 ms   last price");
for (const [label, make] of [
  ["one GET per card", onePrice],
  ["batcher with max 25 ids", (api) => batchedPrices(api, 25)],
  ["batcher with max 100 ids", (api) => batchedPrices(api, 100)],
]) {
  const api = createApi({ slowMs: { "B-1007": 900 } });
  const cards = await run(() => renderGrid(make(api)));
  const early = cards.filter((card) => card.at <= 400).length;
  console.log(`   ${label.padEnd(27)} ${String(early).padEnd(24)} ${ms(Math.max(...cards.map((card) => card.at)))}`);
}

function createEventQueue({ maxEvents, maxWaitMs, send }) {
  let queue = [];
  let timer = 0;
  const flush = (how, why) => {
    timer++;
    if (queue.length === 0) return;
    send(how, why, queue);
    queue = [];
  };
  return {
    add(event) {
      queue.push(event);
      if (queue.length >= maxEvents) return flush("fetch", "queue full");
      if (queue.length === 1) {
        const mine = ++timer;
        later(maxWaitMs, () => {
          if (mine === timer) flush("fetch", "5 s timer");
        });
      }
    },
    pageHidden: () => flush("sendBeacon", "page hidden"),
    size: () => queue.length,
  };
}

const SCROLL = [
  ...BOOKS.slice(0, 6).map((book) => ({ at: 0, id: book.id })),
  ...BOOKS.slice(6, 30).map((book, i) => ({ at: 300 * (i + 1), id: book.id })),
  ...BOOKS.slice(30, 38).map((book, i) => ({ at: 9000 + 300 * i, id: book.id })),
];
const HIDDEN_AT = 13500;

console.log("\n5. Impression events while a reader scrolls and then switches apps at 13.5 s");
for (const handleHide of [true, false]) {
  const sends = [];
  const queue = createEventQueue({
    maxEvents: 20,
    maxWaitMs: 5000,
    send: (how, why, events) => sends.push({ at: clock.now, how, why, count: events.length }),
  });
  await run(async () => {
    for (const event of SCROLL) later(event.at, () => queue.add(event));
    later(HIDDEN_AT, () => {
      if (handleHide) queue.pageHidden();
      else clock.tasks = [];
    });
  });
  const delivered = sends.reduce((sum, send) => sum + send.count, 0);
  console.log(`   ${handleHide ? "with a flush on page hide" : "without a flush on page hide"}`);
  for (const send of sends) console.log(`   ${ms(send.at).padStart(9)}  ${send.how.padEnd(10)}  ${String(send.count).padStart(2)} events  ${send.why}`);
  console.log(`   ${SCROLL.length} events  ${sends.length} sends  ${delivered} delivered  ${SCROLL.length - delivered} lost\n`);
}
console.log(`   one POST per event would have made ${SCROLL.length} sends`);
```

Save the file as batching.mjs and run `node batching.mjs` in a terminal.

```plaintext
1. Prices for 50 book cards on a link with a 280 ms round trip
   way                         calls   last price on HTTP/1.1   last price on HTTP/2
   one GET per card            50      2,718 ms                 302 ms
   batcher with max 25 ids     2       350 ms                   350 ms
   batcher with max 100 ids    1       400 ms                   400 ms

2. Two bulk replies split back to 50 cards
   asked B-1001 to B-1025  got 25 items  0 missing  0 error  reply starts B-1016 B-1013 B-1010
   asked B-1026 to B-1050  got 23 items  1 missing  1 error  reply starts B-1032 B-1048 B-1029
   card  1  B-1001  ₹274
   card  2  B-1002  ₹399
   card  3  B-1003  ₹524
   card 41  B-1041  Price not available
   card 44  B-1044  Could not load (PRICE_TIMEOUT)
   cards that got their own book 50 of 50

3. Authors for the same 50 cards
   loads asked 50   unique authors 36   calls 2   ids per call 25 and 11
   cards 1 and 37 both want A-207 and share one promise: yes

4. Book B-1007 is imported and its price takes 900 ms longer (HTTP/2)
   way                         cards priced by 400 ms   last price
   one GET per card            49                       1,202 ms
   batcher with max 25 ids     25                       1,250 ms
   batcher with max 100 ids    0                        1,300 ms

5. Impression events while a reader scrolls and then switches apps at 13.5 s
   with a flush on page hide
    4,200 ms  fetch       20 events  queue full
    9,500 ms  fetch       12 events  5 s timer
   13,500 ms  sendBeacon   6 events  page hidden
   38 events  3 sends  38 delivered  0 lost

   without a flush on page hide
    4,200 ms  fetch       20 events  queue full
    9,500 ms  fetch       12 events  5 s timer
   38 events  2 sends  32 delivered  6 lost

   one POST per event would have made 38 sends
```

Here is what each part of the code does.

1. **createApi.** A fake server link with an optional cap of six connections.
2. **createBatcher.** Queues unique keys and sends chunks and settles each caller.
3. **batchedPrices.** Matches each bulk reply by id.
4. **createEventQueue.** Flushes when full or on a timer or on a hidden page.

Part 1 turns 50 calls into 2 and on HTTP/2 the plain GETs still win by 48 ms. In part 2 replies arrive sorted by price and every card still receives its own book. Part 5 delivers 38 events in 3 sends and loses 6 without the flush.

Try these changes yourself.

1. Change the 280 in createApi to 600 and see which row suffers most.
2. Run the grid with a max of 10 ids and compare it with the row for 25.

---

## 9. Common Mistakes

These habits make a batcher slower or less correct than the code it replaced.

- Trusting the position of items in a bulk reply.
- Letting one missing id reject the whole batch.
- Sending with no max size so one screen builds a huge URL.
- Moving cacheable GETs to a batched POST and losing the CDN.
- Flushing analytics on a timer alone and losing the end of each visit.

---

## 10. Interview Questions

These questions check whether you can merge small requests and explain the price of doing it.

| Question | Short Answer |
|---|---|
| What is N plus 1 on the client? | One list call and then one more call for every item. |
| How does a DataLoader style batcher work? | It queues keys for a tick and sends one bulk call. Then it settles each promise with its own result. |
| How do you handle a missing id? | Resolve that key with null so only that card shows an empty state. |
| Microtask or timer for the window? | A microtask adds no delay but catches only one tick. A few ms catches late callers and delays everyone. |
| Why set a max batch size? | It limits URL length and server work. A failure also hits fewer items. |
| GraphQL query batching or one query? | One query is usually better because the server plans it as one operation. |
| Does HTTP/2 remove the need for batching? | It removes most of the speed gain. Request count and server work still matter. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Fix N plus 1 in the list reply or a BFF first and batch when you cannot.
- A batcher collects keys and sends one bulk call and splits the reply.
- Match bulk replies by id and keep missing ids on their own cards.
- A max size protects the URL and limits how much one failure can hit.
- Queue analytics and flush with sendBeacon on the way out.
- A batch waits for its slowest item and HTTP/2 makes small GETs cheap so measure first.

The next lesson **Offset vs Cursor Pagination and Infinite Scroll** shows how to load a long list one page at a time.
