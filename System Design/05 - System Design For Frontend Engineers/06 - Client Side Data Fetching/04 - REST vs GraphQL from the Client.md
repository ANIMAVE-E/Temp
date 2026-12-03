# REST vs GraphQL from the Client

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/rest-vs-graphql-from-the-client

Most frontend engineers meet two styles of API. With **REST** the server offers many URLs and each one returns a fixed shape for one kind of thing. With **GraphQL** the server offers one endpoint and a typed schema. The client sends a query that names exactly the fields it wants across related objects and gets one reply shaped like that query. Backend teams argue about which is easier to build. This lesson looks only at what each style means for the code in the browser.

![REST calls GET orders and GET artisans and GET shipments separately and gets fixed shapes over several round trips. GraphQL sends one POST with a query that names every field and gets one reply shaped like the query in one round trip](../images/rest-vs-graphql-from-the-client/overview.png)

*Many fixed answers or one answer you shaped yourself.*

You will see the same screen built both ways and count its requests and round trips. Then caching and errors and tooling and client code are compared. You will also learn why a GraphQL reply can hold data and errors at the same time. A Kutch crafts marketplace in Bhuj moves to GraphQL and learns where REST was still the better fit. The demo then replays the screen with a fixed delay per round trip.

---

## 1. Understanding the Two Styles

These words come up whenever the two styles are compared.

- **Resource:** In REST one kind of thing with its own URL such as /orders/77.
- **Schema:** In GraphQL the typed list of every object and field the server can send back.
- **Query:** A GraphQL read. It lists the fields the screen needs including fields of related objects.
- **Mutation:** A GraphQL write such as placing an order. It can return the changed object.
- **Round trip:** One request going out and its reply coming back. On a mobile network each one costs real time.
- **Over fetching and under fetching:** Getting fields the screen never shows or getting too little so more calls are needed.
- **Persisted query:** A query stored on the server in advance so only a short id or hash travels instead of the full text.

> 💡 **Think of It Like This**
> 
> Think about collecting papers for a home loan in a district town. The old way means one counter for each paper. The land record comes from the tehsil office and the tax receipt from the municipal office. Each counter hands over its standard printout whether you need all of it or not. The busy counters keep a stack of common printouts ready so the next person gets one at once.
> 
> The newer way is a single window centre. You fill one form that lists exactly which papers you need and collect them together in one visit. The clerk must read every form that comes in so nothing can be handed out from a ready stack.
> 
> **Each counter is a REST endpoint and its standard printout is a fixed response shape. Walking from counter to counter is several round trips. The ready stack is the HTTP cache that serves repeat GET requests. The single window form is a GraphQL query and one visit is one round trip. Because every form is read fresh the browser's HTTP cache cannot help and the client keeps its own cache instead.**

---

## 2. The Same Screen Built Both Ways

Take an order detail screen. It shows the order and the artisan who made it with three reviews and the shipment tracking.

With REST the client calls the order and the shipment first. Only the order reply holds the artisan id so the artisan and the reviews wait for a second round trip.

![In the first round trip REST gets the order and the shipment while GraphQL posts one query for everything. In the second REST gets the artisan and the reviews while GraphQL has nothing left to fetch. REST makes four requests and GraphQL makes one](../images/rest-vs-graphql-from-the-client/rounds.png)

*Dependent REST calls stack up into extra round trips.*

With GraphQL the screen sends one query. Apollo Client and urql both use a `gql` tag to write it inside JavaScript.

```js
const ORDER_DETAIL = gql`
  query OrderDetail($id: ID!) {
    order(id: $id) {
      id
      total
      status
      artisan {
        name
        village
        reviews(first: 3) { rating text }
      }
      shipment { carrier eta }
    }
  }
`;
```

The reply mirrors the query exactly with nothing extra.

```json
{
  "data": {
    "order": {
      "id": "77",
      "total": 185000,
      "status": "SHIPPED",
      "artisan": {
        "name": "Kesar Ben",
        "village": "Hodka",
        "reviews": [{ "rating": 5, "text": "Lovely work" }]
      },
      "shipment": { "carrier": "India Post", "eta": "2026-11-09" }
    }
  }
}
```

The REST version also downloads the artisan's long bio and every photo and every tracking event because those endpoints serve many screens. The GraphQL version gets only what this screen draws.

---

## 3. Side by Side From the Browser

Fewer round trips is only one row of the comparison. The rest decide how much work the client takes on.

| Point | REST From the Client | GraphQL From the Client |
|---|---|---|
| Requests per screen | One per resource and dependent calls wait | Usually one per screen |
| Response shape | Fixed by the server for every caller | Shaped by each query |
| HTTP caching | GET URLs cache in the browser and a CDN with Cache-Control | Queries usually go as POST to one URL so HTTP caches skip them |
| Errors | One HTTP status per request | Often 200 OK with an errors array beside partial data |
| Types | Generated from OpenAPI if the backend publishes it | The schema is typed by design and codegen types each query |
| Client code | fetch or a thin wrapper | A client library such as Apollo Client or urql or Relay adds bundle weight |
| File uploads | Plain multipart or a signed URL | Not part of the GraphQL spec. Many teams keep a REST endpoint |
| Live updates | Polling or server sent events or a WebSocket | Subscriptions in the schema usually over a WebSocket |
| Debugging | Each URL is clear in the network panel | Every call is POST /graphql unless operations are named |

Two rows need a closer look. Caching changes how repeat visits feel and errors change how the screen must be written.

---

## 4. Caching and Request Size

A REST GET with a Cache-Control header can be answered by the browser cache or a CDN without reaching your server. Public pages such as a product catalogue get fast repeat visits almost for free. A GraphQL query sent as POST gets none of that. Every visit goes to the server unless the GraphQL client answers from its own in memory cache. The next lesson covers that cache in detail.

Persisted queries help on both sides. The client sends a short hash instead of the full query text which saves upload bytes on slow phones. Many servers also accept persisted queries over GET and that lets a CDN cache the reply like a REST URL. Apollo's automatic persisted queries try the hash first and send the full text only when the server has not seen it yet.

- **REST Caching**: Built into HTTP. Works in the browser and the CDN with no extra code. Each URL is cached as one whole reply so a small change can mean downloading the whole thing again.
- **GraphQL Caching**: Mostly inside the client library. It can share one object across many screens and update it in place. HTTP caching needs extra setup such as persisted queries over GET.

---

## 5. Partial Data and Errors

In REST a failed call usually has its own status code. A GraphQL reply can succeed for some fields and fail for others in the same response.

```json
{
  "data": {
    "order": { "id": "77", "total": 185000, "status": "SHIPPED", "shipment": null }
  },
  "errors": [
    { "message": "Shipment service timed out", "path": ["order", "shipment"] }
  ]
}
```

Many GraphQL servers send this with 200 OK. A client that checks only the status thinks everything worked and then trips over the null field. A client that treats any error as total failure throws away a perfectly good order. The right move is to read both parts and let each section of the screen decide.

![The OrderDetail query returns 200 OK with data and one error at order.shipment. Checking only the status crashes on a null shipment. Treating any error as total failure shows an error for the whole page. Reading data and errors together shows the order with tracking unavailable](../images/rest-vs-graphql-from-the-client/partial.png)

*The error has a path. Use it to fail one section and not the whole page.*

Out of the box Apollo Client hides partial data when errors are present. Its `errorPolicy` option set to `all` hands the component both the data and the errors. The `path` on each error tells you which section should show its fallback.

> **Golden Rule**
> 
> A GraphQL reply is not simply success or failure. Read the data and the errors together and fail only the part of the screen the error points to.

---

## 6. A Real Story: The Craft Store That Went All In

Bhuj is the main town of Kutch in Gujarat. Artisans in the villages around it make embroidery and bandhani and ajrakh prints. A marketplace there sells their work to buyers across India and most buyers shop on phones.

The order detail screen made six REST calls in three rounds and took close to four seconds on buyers' phones. Founder Hasmukh Thakkar read that GraphQL fetches a whole screen in one request. The team moved every page to GraphQL in one release. The order screen got much faster. Then three things went wrong.

The public catalogue had been served from a CDN through cacheable GET requests. As POST queries every visit now reached the server and catalogue pages got slower. One evening the shipment service timed out. Each order query came back with data and one error and the app showed Something went wrong for every order page. Artisans also had to upload product photos through a GraphQL workaround that kept failing on village networks.

Frontend developer Riddhi Gor was asked to keep the speed and fix the rest.

> 💡 **Step by Step**
> 
> - She measured each screen for requests and round trips and bytes on a throttled phone profile.
> - Order detail and the artisan dashboard stayed on GraphQL with one named query each.
> - The public catalogue and product pages went back to REST GET with Cache-Control so the CDN served repeat visits again.
> - The order query used errorPolicy all. Each section checked the error paths and showed its own fallback.
> - Photo uploads moved to a REST endpoint that returns a signed upload URL.
> - Every query and mutation got an operation name so the network panel and the logs showed OrderDetail instead of a wall of POST /graphql.

![In the first attempt every page used GraphQL POST and one failed field broke the page. Uploads were squeezed into GraphQL and the logs showed hundreds of identical POST lines. After the fix the catalogue is back on cacheable REST GET and sections show their own fallback. Uploads use a signed REST URL and every log line has a named operation](../images/rest-vs-graphql-from-the-client/story.png)

*Not REST or GraphQL. Each where it fits.*

The order screen now opens in about a second. The catalogue is as fast as before the move. The next shipment outage showed Tracking unavailable on one small card while the rest of the order loaded normally.

---

## 7. Count Round Trips in JavaScript

This demo serves the order screen both ways from the same data. A tiny GraphQL style executor walks a query written as a nested object in place of GraphQL text to keep the code short. Each round trip costs a fixed 300 ms so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
const RTT_MS = 300;
const words = (n) => Array.from({ length: n }, (_, i) => `word${i}`).join(" ");

const DB = {
  orders: { 77: { id: "77", total: 185000, status: "SHIPPED", artisanId: "12", placedAt: "2026-11-03T10:20:00Z", giftNote: words(30), invoiceUrl: "https://files.example/inv/77.pdf", items: [{ sku: "EMB-CUSHION-4", qty: 2, title: "Hand embroidered cushion cover" }] } },
  artisans: { 12: { id: "12", name: "Kesar Ben", village: "Hodka", craft: "embroidery", bio: words(120), photos: ["a.webp", "b.webp", "c.webp", "d.webp"] } },
  reviews: { 12: Array.from({ length: 10 }, (_, i) => ({ id: `r${i}`, rating: 5 - (i % 2), text: `Lovely work ${i}`, buyer: `buyer_${i}`, photos: ["x.webp"] })) },
  shipments: { 77: { orderId: "77", carrier: "India Post", eta: "2026-11-09", events: Array.from({ length: 12 }, (_, i) => ({ at: `2026-11-0${(i % 6) + 3}`, place: `Hub ${i}` })) } },
};

const bytes = (data) => Buffer.byteLength(JSON.stringify(data));

function createRestServer(shipmentDown = false) {
  return {
    "/orders/77": { body: () => DB.orders[77], cacheSeconds: 0 },
    "/artisans/12": { body: () => DB.artisans[12], cacheSeconds: 300 },
    "/artisans/12/reviews?limit=3": { body: () => DB.reviews[12].slice(0, 3), cacheSeconds: 300 },
    "/shipments/77": { body: () => (shipmentDown ? null : DB.shipments[77]), cacheSeconds: 0 },
  };
}

function createRestClient(server) {
  const httpCache = new Map();
  const stats = { requests: 0, rounds: 0, bytes: 0, cacheHits: 0 };
  const get = (url) => {
    if (httpCache.has(url)) {
      stats.cacheHits++;
      return { data: httpCache.get(url), fromCache: true };
    }
    const data = server[url].body();
    stats.requests++;
    stats.bytes += bytes(data);
    if (server[url].cacheSeconds > 0) httpCache.set(url, data);
    return { data, fromCache: false };
  };
  const round = (urls) => {
    const results = urls.map(get);
    if (results.some((r) => !r.fromCache)) stats.rounds++;
    return results.map((r) => r.data);
  };
  return {
    stats,
    reset: () => Object.assign(stats, { requests: 0, rounds: 0, bytes: 0, cacheHits: 0 }),
    loadOrderScreen() {
      const [order, shipment] = round(["/orders/77", "/shipments/77"]);
      const [artisan, reviews] = round([`/artisans/${order.artisanId}`, `/artisans/${order.artisanId}/reviews?limit=3`]);
      return { order, shipment, artisan, reviews };
    },
  };
}

function createGraphServer(shipmentDown = false) {
  const graph = {
    order: () => ({
      ...DB.orders[77],
      artisan: () => ({ ...DB.artisans[12], reviews: () => DB.reviews[12].slice(0, 3) }),
      shipment: () => {
        if (shipmentDown) throw new Error("Shipment service timed out");
        return DB.shipments[77];
      },
    }),
  };
  const select = (value, selection, path, errors) => {
    if (value === null || value === undefined || selection === true) return value ?? null;
    if (Array.isArray(value)) return value.map((v) => select(v, selection, path, errors));
    const out = {};
    for (const [key, sub] of Object.entries(selection)) {
      try {
        const raw = typeof value[key] === "function" ? value[key]() : value[key];
        out[key] = select(raw, sub, [...path, key], errors);
      } catch (e) {
        out[key] = null;
        errors.push({ message: e.message, path: [...path, key] });
      }
    }
    return out;
  };
  return (query) => {
    const errors = [];
    const data = select(graph, query, [], errors);
    return { status: 200, body: errors.length ? { data, errors } : { data } };
  };
}

const ORDER_DETAIL = {
  order: {
    id: true,
    total: true,
    status: true,
    artisan: { name: true, village: true, reviews: { rating: true, text: true } },
    shipment: { carrier: true, eta: true },
  },
};

function createGraphClient(server) {
  const stats = { requests: 0, rounds: 0, bytes: 0, cacheHits: 0 };
  return {
    stats,
    reset: () => Object.assign(stats, { requests: 0, rounds: 0, bytes: 0, cacheHits: 0 }),
    post(query) {
      const reply = server(query);
      stats.requests++;
      stats.rounds++;
      stats.bytes += bytes(reply.body);
      return reply;
    },
  };
}

const line = (name, s) =>
  `   ${name.padEnd(8)} requests ${s.requests}  round trips ${s.rounds}  bytes down ${s.bytes.toLocaleString("en-IN").padStart(5)}  from HTTP cache ${s.cacheHits}  time ${s.rounds * RTT_MS} ms`;

const rest = createRestClient(createRestServer());
const gql = createGraphClient(createGraphServer());

console.log(`1. First visit to order 77 at ${RTT_MS} ms per round trip`);
rest.loadOrderScreen();
gql.post(ORDER_DETAIL);
console.log(line("REST", rest.stats));
console.log(line("GraphQL", gql.stats));

console.log("\n2. Second visit to the same order a minute later");
rest.reset();
gql.reset();
rest.loadOrderScreen();
gql.post(ORDER_DETAIL);
console.log(line("REST", rest.stats));
console.log(line("GraphQL", gql.stats));

console.log("\n3. The shipment service fails while the query runs");
const broken = createGraphClient(createGraphServer(true));
const reply = broken.post(ORDER_DETAIL);
const { data, errors = [] } = reply.body;
console.log(`   HTTP status ${reply.status} with ${errors.length} error at ${errors.map((e) => e.path.join(".")).join(" ")}`);

const rupees = (paise) => `₹${(paise / 100).toLocaleString("en-IN")}`;
const screens = {
  "status check only": () => {
    if (reply.status !== 200) return "Something went wrong";
    return `Tracking ${data.order.shipment.carrier}`;
  },
  "any error fails all": () => (errors.length ? "Something went wrong" : `order ${data.order.id}`),
  "data and errors": () => {
    const failed = new Set(errors.map((e) => e.path.join(".")));
    const tracking = failed.has("order.shipment") ? "Tracking unavailable right now" : `Tracking ${data.order.shipment.carrier}`;
    return `order ${data.order.id}  ${rupees(data.order.total)}  ${data.order.status}  by ${data.order.artisan.name}  ${tracking}`;
  },
};
for (const [name, render] of Object.entries(screens)) {
  try {
    console.log(`   ${name.padEnd(20)} page shows  ${render()}`);
  } catch (e) {
    console.log(`   ${name.padEnd(20)} page crashed with a ${e.constructor.name}`);
  }
}
```

Save the file as rest_vs_graphql.mjs and run `node rest_vs_graphql.mjs` in a terminal.

```plaintext
1. First visit to order 77 at 300 ms per round trip
   REST     requests 4  round trips 2  bytes down 2,170  from HTTP cache 0  time 600 ms
   GraphQL  requests 1  round trips 1  bytes down   288  from HTTP cache 0  time 300 ms

2. Second visit to the same order a minute later
   REST     requests 2  round trips 1  bytes down   943  from HTTP cache 2  time 300 ms
   GraphQL  requests 1  round trips 1  bytes down   288  from HTTP cache 0  time 300 ms

3. The shipment service fails while the query runs
   HTTP status 200 with 1 error at order.shipment
   status check only    page crashed with a TypeError
   any error fails all  page shows  Something went wrong
   data and errors      page shows  order 77  ₹1,850  SHIPPED  by Kesar Ben  Tracking unavailable right now
```

Here is what each part of the code does.

1. **DB.** One order with its artisan and reviews and shipment. The REST bodies carry extra fields that other screens use.
2. **createRestClient.** Runs requests in rounds. It keeps an HTTP cache for URLs whose server entry allows caching.
3. **createGraphServer.** Walks the query against a graph of functions. A field that throws becomes null and adds an error with its path.
4. **screens.** Three ways to render the reply when the shipment fails.

On the first visit REST needs four requests in two rounds and about seven times the bytes. On the second visit the HTTP cache serves the artisan and the reviews so REST drops to two requests in one round. GraphQL still sends its POST because HTTP caching does not apply. When the shipment fails the reply is still 200 OK. Checking only the status crashes. Failing on any error hides a good order. Reading both parts shows the order with a small tracking message.

Try these changes yourself.

1. Raise RTT_MS to 800 to mimic a weak signal and compare the time column.
2. Remove reviews from ORDER_DETAIL and watch the GraphQL bytes fall.
3. Give the order endpoint a cacheSeconds value and decide whether that is safe for a live order.

---

## 8. Common Mistakes

These mistakes show up when a team picks a style for the wrong reasons.

- Moving public cacheable pages to GraphQL POST and losing CDN caching.
- Checking only the HTTP status of a GraphQL reply.
- Treating every GraphQL error as a failure of the whole screen.
- Writing huge shared queries that fetch fields no screen shows.
- Leaving operations unnamed so logs and devtools are unreadable.
- Forcing file uploads through GraphQL when a signed URL is simpler.

---

## 9. Interview Questions

These questions check whether you can compare the two from the client side.

| Question | Short Answer |
|---|---|
| Why can GraphQL make a screen faster? | One query fetches related data in one round trip with only the fields the screen needs. |
| Why can it make a public page slower? | Queries usually go as POST to one URL so the browser and CDN cannot cache them. |
| How do persisted queries help the client? | A short hash replaces the query text and GET becomes possible so a CDN can cache the reply. |
| What does a GraphQL reply with data and errors mean? | Some fields resolved and some failed. Each error has a path to the failed field. |
| How should the screen handle that reply? | Render the data and show a fallback only for the sections named in the error paths. |
| Where does REST still fit in a GraphQL app? | Public cacheable pages and file uploads and downloads and simple endpoints such as auth. |
| What does a GraphQL client library add? | A normalized cache and query helpers. It also adds bundle weight. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- REST has many URLs with fixed shapes. GraphQL has one endpoint with client shaped replies.
- GraphQL cuts round trips and over fetching for screens that join related data.
- REST GET requests get browser and CDN caching for free.
- GraphQL replies can hold data and errors together so read both.
- Name every GraphQL operation and keep uploads on plain HTTP.
- Many apps use both styles and pick per screen.

The next lesson **GraphQL Client Caching** shows how GraphQL clients store each object once and keep every screen up to date.
