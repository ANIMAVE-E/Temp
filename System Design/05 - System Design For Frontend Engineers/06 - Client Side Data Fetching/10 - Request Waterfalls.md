# Request Waterfalls

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/request-waterfalls

Open the Network panel on a slow page and you often see a staircase. Each bar starts where the one above it ended. That is a **request waterfall**. The server answers every call quickly and the page still takes seconds because the phone pays a full round trip for every step.

![Fetch on render runs six downloads one after another until 1,500 ms. Started at the route they overlap and finish at 500 ms](../images/request-waterfalls/overview.png)

*Same six downloads and the same server. Only the start times changed.*

This lesson covers where waterfalls come from and how to spot them in DevTools. Then it works through each fix with its time math. A lab equipment maker from Ambala lives through it and a demo draws the waterfall on a simulated clock.

---

## 1. Understanding Request Waterfalls

These words come up whenever a screen loads slower than its API.

- **Request waterfall:** Requests where each one starts only after another finishes.
- **Real dependency:** The request needs a value from an earlier answer.
- **False dependency:** The request waits for an answer it never uses.
- **Longest chain:** The slowest path of waits from the tap to the finished screen.
- **Round trip time:** How long a message takes to reach the server and come back.
- **Fetch on render:** A component starts its request after it mounts.
- **Hoisting:** Moving a request up from a deep component to the route.
- **Render as you fetch:** Requests start first and each section appears when its own data lands.

> 💡 **Think of It Like This**
> 
> A college student cooks rajma chawal for Sunday lunch for the first time. He boils the rajma and only then finds no tomatoes at home. After a walk to the market the gravy gets made and only then does the rice go on. Lunch is ready at three.
> 
> His mother soaks the rajma on Saturday night because it truly cannot cook without soaking. On Sunday the cooker and the rice go on together and the tomatoes are already home from her weekly list. Lunch is ready at one.
> 
> **Each step is a request. Finding the tomatoes missing after the rajma boils is a child that fetches after its parent's data. Rice waiting for the gravy is a false dependency and soaking is a real one. The weekly list is hoisting. A masala kit in one packet is one screen call.**

---

## 2. Why Every Level Costs a Round Trip

A waterfall is slow because of how many steps it has. The size of each step matters much less.

Take the order page of a portal where schools buy lab equipment. The lazy page code fetches the order and only then renders the items table and the dispatch panel. Each of those asks for its own data.

```js
const DispatchPanel = lazy(() => import("./DispatchPanel"));

function OrderPage({ id }) {
  const order = useQuery({ queryKey: ["order", id], queryFn: () => api.order(id) });
  if (order.isPending) return <Spinner />;
  return (
    <>
      <OrderHeader order={order.data} />
      <ItemsTable orderId={id} />
      <Suspense fallback={<Spinner />}>
        <DispatchPanel orderId={id} />
      </Suspense>
    </>
  );
}

function ItemsTable({ orderId }) {
  const items = useQuery({ queryKey: ["items", orderId], queryFn: () => api.items(orderId) });
  if (items.isPending) return <Spinner />;
  return (
    <>
      <Table rows={items.data} />
      <StockBadges skus={items.data.map((item) => item.sku)} />
    </>
  );
}
```

Nothing here looks wrong. Yet the items request needs only the id from the URL and still waits for the order. The panel code and the shipment wait for it too.

![Page code leads to the order which holds up the items and the panel code. Items hold up stock and the panel code holds up the shipment. Only the stock link is real](../images/request-waterfalls/links.png)

*Five waits after the tap. Only one of them is real.*

With a 200 ms round trip on 4G the page is done at 1,500 ms. That is the longest chain of page code and order and panel code and shipment. As a formula it costs four round trips plus 700 ms. With 600 ms trips on a weak link it needs 3,100 ms although no server got slower.

> **Golden Rule**
> 
> Count the links in the longest chain and multiply by the round trip. That is the floor for your screen and no faster server can lower it.

---

## 3. Where Waterfalls Come From

Most waterfalls are never written on purpose. They grow out of habits that look tidy in code.

| Cause | Why the Request Starts Late |
|---|---|
| A child fetches after its parent's data | The parent shows a spinner so the child and its request do not exist yet. |
| Lazy code that loads its own data | The request starts only after the chunk downloads and runs. |
| Nested Suspense boundaries | A suspended parent does not render the inner boundaries below it. |
| Awaits that do not depend on each other | One line waits for an answer the next never uses. The previous lesson fixed this. |
| CSS and fonts found late | A font named in CSS starts only after that CSS arrives. |

Nested Suspense is the sneakiest because the screen looks parallel while the requests behind it run in a line.

```js
function OrderBody({ id }) {
  const { data: order } = useSuspenseQuery(orderQuery(id));
  return (
    <>
      <OrderHeader order={order} />
      <Suspense fallback={<RowsSkeleton />}>
        <ItemsTable orderId={id} />
      </Suspense>
    </>
  );
}
```

`OrderBody` suspends until the order lands and React renders nothing below it until then. `ItemsTable` and its query do not exist for the first 500 ms.

---

## 4. Spotting a Waterfall in DevTools

Slow the network down first so each round trip is long enough to see.

1. Open the Network panel. Tick Disable cache and pick the Slow 4G throttle.
2. Load the screen the way a user does.
3. Read the Waterfall column. Bars that start where another ends form a staircase.
4. Hold Shift and hover over a request. Chrome colours what started it green and what it started red.
5. Check the Initiator column. A data request started by another request or by a chunk is a link in a chain.

A performance trace shows what fills the gaps between bars. Under each gap the main thread shows the chunk being evaluated then React rendering then the effect that called fetch. Short tasks with an idle network mean the phone is waiting. Lighthouse flags long chains on a full page load under network dependency tree.

![A waterfall shows a staircase and requests started by the last API call and an idle network and spinner after spinner. A healthy load shows bars in one group and sections that appear as data lands](../images/request-waterfalls/signs.png)

*Read the shape of the bars before any numbers.*

On a real phone over remote debugging Resource Timing can print the same picture.

```js
const rows = performance.getEntriesByType("resource").map((e) => ({
  file: e.name.split("/").pop().slice(0, 40),
  type: e.initiatorType,
  start: Math.round(e.startTime),
  end: Math.round(e.responseEnd),
}));
console.table(rows.sort((a, b) => a.start - b.start));
```

When starts keep matching earlier ends you have found the staircase.

---

## 5. Fix One: Start Requests at the Route

The biggest win is hoisting. Start every request you can work out from the URL at the moment of the tap. The order id is in the URL so the order and items and shipment can all start at once.

```js
const orderQuery = (id) => queryOptions({ queryKey: ["order", id], queryFn: () => api.order(id) });
const itemsQuery = (id) => queryOptions({ queryKey: ["items", id], queryFn: () => api.items(id) });
const shipmentQuery = (id) => queryOptions({ queryKey: ["shipment", id], queryFn: () => api.shipment(id) });

function orderLoader({ params }) {
  import("./DispatchPanel");
  queryClient.prefetchQuery(orderQuery(params.id));
  queryClient.prefetchQuery(itemsQuery(params.id));
  queryClient.prefetchQuery(shipmentQuery(params.id));
  return null;
}

const router = createBrowserRouter([
  { path: "/orders/:id", loader: orderLoader, lazy: () => import("./OrderPage") },
]);
```

React Router runs a loader written on the route while it downloads the lazy page code. Keep the loader in the main bundle because one inside the lazy chunk must wait for that chunk.

The loader starts requests without awaiting them. Each component reads the same query with `useSuspenseQuery` and finds it in flight. Stock still waits for the items because that link is real.

Now the longest chain is the items and then the stock at 250 + 250 = 500 ms. The page drops to a third of its old time with the same API.

Lazy code and its data should also start together. In the old page the panel code and the shipment took 250 + 500 = 750 ms in a row. Together they take 500 ms. A dialog opened by a click works the same way.

```js
const loadInvoice = () => import("./InvoiceDialog");
const InvoiceDialog = lazy(loadInvoice);

function openInvoice(id) {
  loadInvoice();
  queryClient.prefetchQuery(invoiceQuery(id));
  setInvoiceId(id);
}
```

Starting early decides when data arrives. The way you render decides when the user sees it.

![Fetch on render shows content at 750 ms and all of it at 1.5 s. Fetch then render shows the whole page at 500 ms. Render as you fetch shows the items at 250 ms and the rest by 500 ms](../images/request-waterfalls/render-modes.png)

*The last two send the same requests. Only the reveal differs.*

Fetch then render is what a loader that awaits everything gives you. Nothing jumps but the fastest section waits for the slowest. Render as you fetch lets each Suspense boundary reveal its own section so the items table shows at 250 ms.

---

## 6. Fix Two: Resource Hints and a Better API

Some files and calls are known before any JavaScript runs. Name them in the HTML head so the browser starts them early.

```html
<link rel="preconnect" href="https://cdn.example.com" crossorigin>
<link rel="modulepreload" href="/assets/OrderPage-8d21f.js">
<link rel="preload" href="/fonts/heading.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="/api/me" as="fetch" crossorigin>
```

| Hint | What It Does | Use It For |
|---|---|---|
| preconnect | Opens a connection to another host early | An API or CDN on another origin |
| modulepreload | Fetches and parses a JS module early | A route chunk the first screen needs |
| preload | Fetches one file at high priority | Fonts and CSS images and one known API call |
| prefetch | Fetches at low priority for later | The next likely page |

Say `app.css` pulls in `fonts.css` through `@import` and that names the font. At 200 ms per trip the font lands at 800 after the HTML and two CSS files. Preloaded from the head it lands at about 400.

A preloaded fetch is reused only when the later `fetch` call uses the same URL and credentials mode. Otherwise it downloads twice. Prefetching gets its own lesson later in this module.

Hoisting and hints remove false links. A real link stays because the browser cannot ask for stock before it knows the SKUs. A screen endpoint or BFF route can return everything in one response while its inner calls run inside the data centre.

| Version | Total Time | Trip of 200 ms | Trip of 600 ms |
|---|---|---|---|
| Fetch on render | 4 trips + 700 ms | 1,500 ms | 3,100 ms |
| Start at the route | The longer of 1 trip + 300 ms or 2 trips + 100 ms | 500 ms | 1,300 ms |
| One screen call | 1 trip + 310 ms | 510 ms | 910 ms |

On a good link hoisting gets you almost all the way. On a weak link the single call saves another 390 ms because it removes the last real link. Batching gets its own lesson soon.

> **Golden Rule**
> 
> Hoisting removes false links. Only a change to the API can remove a real one.

---

## 7. A Real Story: The Order Page With Three Spinners

Ambala in Haryana has made microscopes and lab glassware for decades. A maker there sells lab kits to schools across North India through a web portal. Teachers order before the April session and track dispatch on their phones.

Founder Kuldeep Kalra got the same call every March. Chemistry teacher Jaspreet Kaur from Kurukshetra put it best. First the page spins and then the order shows. Then the items spin and then the dispatch box spins. It took about 3.4 s on her phone.

Frontend developer Parul Sethi found every call answered within 300 ms on the server. The time was going into waiting.

> 💡 **Step by Step**
> 
> - She throttled the Network panel to Slow 4G and saw a staircase four links deep.
> - A trace showed the network idle while the main thread ran short tasks between the bars.
> - She moved the order and items and shipment requests into the route loader along with the panel code.
> - Each section got its own Suspense boundary.
> - The heading font came from an @import in the page CSS. She preloaded it from the HTML head instead.
> - The backend team added one screen endpoint that returns stock with each item.

![Before the fix four links and three spinners and a late font gave a page at 3.4 s. After it one link and one skeleton and a preloaded font gave a page at 1.1 s](../images/request-waterfalls/story.png)

*Same servers and the same phones. The requests just stopped waiting for each other.*

Hoisting alone brought the page to about 1.5 s and the endpoint took it to 1.1 s. The next March Kuldeep did not get a single call about spinners.

---

## 8. Waterfalls in Code

This demo models the order page as a component tree on a simulated clock. It loads the page three ways and draws each download as a bar. You need Node.js 18 or newer and no packages.

```js
const ORDER = 7781;
const HOP_MS = 10;

const FETCHES = {
  order: { label: `GET /orders/${ORDER}`, serverMs: 300 },
  items: { label: `GET /orders/${ORDER}/items`, serverMs: 50 },
  stock: { label: "GET /stock?skus=...", serverMs: 50, needs: "items" },
  shipment: { label: `GET /shipments?order=${ORDER}`, serverMs: 300 },
};
const CHUNKS = {
  page: { label: "OrderPage.js", downloadMs: 50 },
  panel: { label: "DispatchPanel.js", downloadMs: 50 },
};
const TREE = {
  name: "order header", chunk: "page", data: "order",
  children: [
    { name: "items table", data: "items", children: [{ name: "stock badges", data: "stock", children: [] }] },
    { name: "dispatch panel", chunk: "panel", data: "shipment", children: [] },
  ],
};

function createWorld(rttMs) {
  const queue = [];
  const rows = [];
  const cache = {};
  let now = 0;
  let seq = 0;
  let current = null;
  const load = (key, label, ms, then) => {
    if (!cache[key]) {
      const entry = (cache[key] = { done: false, waiting: [] });
      const row = { key, label, start: now, after: current };
      rows.push(row);
      queue.push({ at: now + ms, seq: seq++, label, fn: () => {
        row.end = now;
        entry.done = true;
        entry.waiting.splice(0).forEach((fn) => fn());
      } });
    }
    if (cache[key].done) then();
    else cache[key].waiting.push(then);
  };
  const chunk = (key, then) => (key ? load(key, CHUNKS[key].label, rttMs + CHUNKS[key].downloadMs, then) : then());
  const read = (key, then) => {
    const go = () => load(key, FETCHES[key].label, rttMs + FETCHES[key].serverMs, then);
    FETCHES[key].needs ? read(FETCHES[key].needs, go) : go();
  };
  const run = () => {
    while (queue.length) {
      queue.sort((a, b) => a.at - b.at || a.seq - b.seq);
      const task = queue.shift();
      now = task.at;
      current = task.label;
      task.fn();
    }
  };
  return { rttMs, load, chunk, read, run, rows, now: () => now };
}

const nodes = (node) => [node, ...node.children.flatMap(nodes)];

function fetchOnRender(world, shown) {
  const mount = (node) => world.chunk(node.chunk, () => world.read(node.data, () => {
    shown[node.name] = world.now();
    node.children.forEach(mount);
  }));
  mount(TREE);
}

function startAtRoute(world, shown) {
  for (const node of nodes(TREE)) if (node.chunk) world.chunk(node.chunk, () => {});
  for (const key of Object.keys(FETCHES)) world.read(key, () => {});
  const mount = (node) => world.chunk(node.chunk, () => {
    node.children.forEach(mount);
    world.read(node.data, () => (shown[node.name] = world.now()));
  });
  mount(TREE);
}

function oneScreenCall(world, shown) {
  const chain = (key) => FETCHES[key].serverMs + HOP_MS + (FETCHES[key].needs ? chain(FETCHES[key].needs) : 0);
  const serverMs = Math.max(...Object.keys(FETCHES).map(chain));
  const screen = (then) => world.load("screen", `GET /screens/order/${ORDER}`, world.rttMs + serverMs, then);
  for (const node of nodes(TREE)) if (node.chunk) world.chunk(node.chunk, () => {});
  screen(() => {});
  const mount = (node) => world.chunk(node.chunk, () => {
    node.children.forEach(mount);
    screen(() => (shown[node.name] = world.now()));
  });
  mount(TREE);
}

function simulate(strategy, rttMs) {
  const world = createWorld(rttMs);
  const shown = {};
  strategy(world, shown);
  world.run();
  const rows = [...world.rows].sort((a, b) => a.start - b.start);
  const times = Object.values(shown);
  return { rows, shown, first: Math.min(...times), complete: Math.max(...times) };
}

const fmt = (n) => n.toLocaleString("en-IN");
const MS_PER_CHAR = 50;

function chart(rows, width) {
  const bar = (r) => Array.from({ length: width }, (_, i) => (r.start <= i * MS_PER_CHAR && i * MS_PER_CHAR < r.end ? "#" : ".")).join("");
  const axis = Array.from({ length: width / 10 + 1 }, (_, i) => String(i * 10 * MS_PER_CHAR).padEnd(10)).join("").trimEnd();
  console.log(`   ${"request".padEnd(27)} ${axis} ms`);
  for (const r of rows) console.log(`   ${r.label.padEnd(27)} ${bar(r)}  ${fmt(r.start).padStart(5)} to ${fmt(r.end).padStart(5)}`);
}

const depth = (rows) => {
  const byLabel = Object.fromEntries(rows.map((r) => [r.label, r]));
  const level = (r) => (r.after ? level(byLabel[r.after]) + 1 : 1);
  return Math.max(...rows.map(level));
};

const RTT = 200;
const WIDTH = 30;
const nested = simulate(fetchOnRender, RTT);
const hoisted = simulate(startAtRoute, RTT);
const single = simulate(oneScreenCall, RTT);

console.log(`Order ${ORDER} opened from the orders list on 4G with a ${RTT} ms round trip\n`);
console.log("1. Fetch on render: each component fetches after it mounts");
chart(nested.rows, WIDTH);
console.log(`   ${nested.rows.length} downloads  chain ${depth(nested.rows)} deep  first content ${fmt(nested.first)} ms  complete ${fmt(nested.complete)} ms\n`);
console.log("   request                     started  could start  started after");
for (const r of nested.rows) {
  const best = hoisted.rows.find((h) => h.key === r.key).start;
  console.log(`   ${r.label.padEnd(27)} ${fmt(r.start).padStart(7)}  ${fmt(best).padStart(11)}  ${r.after ?? "the tap"}`);
}

console.log("\n2. Start everything known at the route and render as you fetch");
chart(hoisted.rows, WIDTH);
console.log(`   ${hoisted.rows.length} downloads  chain ${depth(hoisted.rows)} deep  first content ${fmt(hoisted.first)} ms  complete ${fmt(hoisted.complete)} ms`);
console.log(`   sections appear at  ${Object.entries(hoisted.shown).sort((a, b) => a[1] - b[1]).map(([k, v]) => `${k} ${fmt(v)}`).join("  ")}`);
console.log(`   fetch then render   same requests but nothing on screen until ${fmt(hoisted.complete)} ms`);

console.log("\n3. One screen call that returns everything the page needs");
chart(single.rows, WIDTH);
console.log(`   ${single.rows.length} downloads  chain ${depth(single.rows)} deep  first content ${fmt(single.first)} ms  complete ${fmt(single.complete)} ms`);

console.log("\n4. Screen complete as the round trip grows");
console.log("   round trip   fetch on render   start at route   one screen call");
for (const rtt of [100, 200, 400, 600]) {
  const [a, b, c] = [fetchOnRender, startAtRoute, oneScreenCall].map((s) => simulate(s, rtt).complete);
  console.log(`   ${`${rtt} ms`.padEnd(12)} ${`${fmt(a)} ms`.padEnd(17)} ${`${fmt(b)} ms`.padEnd(16)} ${fmt(c)} ms`);
}
```

Save the file as waterfalls.mjs and run `node waterfalls.mjs` in a terminal.

```plaintext
Order 7781 opened from the orders list on 4G with a 200 ms round trip

1. Fetch on render: each component fetches after it mounts
   request                     0         500       1000      1500 ms
   OrderPage.js                #####.........................      0 to   250
   GET /orders/7781            .....##########...............    250 to   750
   GET /orders/7781/items      ...............#####..........    750 to 1,000
   DispatchPanel.js            ...............#####..........    750 to 1,000
   GET /stock?skus=...         ....................#####.....  1,000 to 1,250
   GET /shipments?order=7781   ....................##########  1,000 to 1,500
   6 downloads  chain 4 deep  first content 750 ms  complete 1,500 ms

   request                     started  could start  started after
   OrderPage.js                      0            0  the tap
   GET /orders/7781                250            0  OrderPage.js
   GET /orders/7781/items          750            0  GET /orders/7781
   DispatchPanel.js                750            0  GET /orders/7781
   GET /stock?skus=...           1,000          250  GET /orders/7781/items
   GET /shipments?order=7781     1,000            0  DispatchPanel.js

2. Start everything known at the route and render as you fetch
   request                     0         500       1000      1500 ms
   OrderPage.js                #####.........................      0 to   250
   DispatchPanel.js            #####.........................      0 to   250
   GET /orders/7781            ##########....................      0 to   500
   GET /orders/7781/items      #####.........................      0 to   250
   GET /shipments?order=7781   ##########....................      0 to   500
   GET /stock?skus=...         .....#####....................    250 to   500
   6 downloads  chain 2 deep  first content 250 ms  complete 500 ms
   sections appear at  items table 250  order header 500  dispatch panel 500  stock badges 500
   fetch then render   same requests but nothing on screen until 500 ms

3. One screen call that returns everything the page needs
   request                     0         500       1000      1500 ms
   OrderPage.js                #####.........................      0 to   250
   DispatchPanel.js            #####.........................      0 to   250
   GET /screens/order/7781     ###########...................      0 to   510
   3 downloads  chain 1 deep  first content 510 ms  complete 510 ms

4. Screen complete as the round trip grows
   round trip   fetch on render   start at route   one screen call
   100 ms       1,100 ms          400 ms           410 ms
   200 ms       1,500 ms          500 ms           510 ms
   400 ms       2,300 ms          900 ms           710 ms
   600 ms       3,100 ms          1,300 ms         910 ms
```

Here is what each part of the code does.

1. **FETCHES and CHUNKS and TREE.** The page and its downloads. Only stock has `needs`.
2. **createWorld.** A fake clock and a download cache that records what started each download.
3. **fetchOnRender.** Children mount only after their parent's data lands.
4. **startAtRoute.** Everything starts on the tap and sections appear as data lands.
5. **oneScreenCall.** One request costing the longest inner chain plus 10 ms per hop.

Part 1 shows the staircase and a table that works like the Initiator column. Every request except stock could have started at zero. Part 4 repeats the time math from section 6.

Try these changes yourself.

1. Remove `needs` from stock and see the start at route column catch up with the one screen call.
2. Set HOP_MS to 100 and find the round trip where one screen call starts to win.

---

## 9. Common Mistakes

These habits turn a fast API into a slow screen.

- Returning a spinner from a parent and letting each child fetch after it.
- Lazy loading a panel that then asks for its data in an effect.
- Putting the route loader inside the lazy chunk.
- Nesting Suspense boundaries under a parent that suspends first.
- Pulling fonts in through an @import inside CSS.
- Testing only on office WiFi where a round trip takes 20 ms and no staircase shows.

---

## 10. Interview Questions

These questions check whether you can find and remove a waterfall.

| Question | Short Answer |
|---|---|
| What is a request waterfall? | Requests that start one after another because each waits for the previous one. |
| Why is a waterfall slow with a fast server? | Every link pays a full round trip. Four links at 600 ms cost 2.4 s of travel. |
| How do you spot one in DevTools? | A staircase in the Waterfall column. Shift and hover shows which request started which. |
| How is render as you fetch different from fetch on render? | Requests start before rendering instead of after each mount. Sections appear as their data lands. |
| How do you load a lazy component without a waterfall? | Start its import and its data request together in the loader or the click handler. |
| Hoisting did not remove a chain. What next? | The link is real. Ask for an endpoint that returns the dependent data together. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A waterfall is a chain of requests that each wait for the one before.
- Total time is the longest chain and each link costs a round trip.
- Late children and lazy code and nested Suspense and fonts in CSS build chains.
- Spot them as a staircase in the Network panel and an idle network in a trace.
- Start every request the URL allows on the tap and render as you fetch.
- Use hints for files you know early and change the API to remove real links.

The next lesson **Request Deduplication, Cancellation and Retry** shows how to stop duplicate requests and what to do when one is no longer needed or fails.
