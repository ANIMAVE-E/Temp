# Microservices APIs

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/microservices-apis

Splitting one big backend into small services sounds simple. The hard part is the APIs between them. Each service owns one slice of the business and its data. Others reach that slice only through a contract. Draw those lines well and teams ship on their own schedule. Draw them badly and you get a **distributed monolith** with the pain of a monolith plus a network in the middle.

![Catalogue and stock and orders each own one area with an API in front and private tables behind](../images/microservices-apis/overview.png)

*One owner per area and one door into each.*

This lesson covers where to draw service lines and who may touch which data. Then come edge versus internal APIs and contracts and chatty calls and safe changes and copied data. It ends with when a monolith wins. A medicine distributor in Raigarh shows what one shortcut into another team's tables cost.

---

## 1. Understanding the Words

These words come up in every microservices design review.

- **Microservice:** A small service that one team builds and runs on its own.
- **Bounded context:** The area inside which a word has one exact meaning.
- **Edge API:** The API that apps and partners call from outside.
- **Internal API:** An API that only your own services call.
- **Contract:** The written shape of an API that its owner publishes.
- **Chatty interface:** An API that needs many small calls to finish one task.
- **Distributed monolith:** Services that run apart but must change and deploy together.

> 💡 **Think of It Like This**
> 
> Think about building a house in your home town with separate crews. The mason and the plumber and the electrician each keep their material in their own locked shed.
> 
> The electrician never opens the plumber's shed to count pipes. He asks the plumber. The plumber marks every water point on his sheet of the drawing and others build around it. He can switch pipe brands as long as the points stay put.
> 
> Your family talks only to the site supervisor who checks who is asking. Crews use trade shorthand among themselves. A mason who walks over for each pipe point makes forty trips where one marked sheet needs one. A single leaking tap needs one handyman and not three crews.
> 
> **Each crew is a service and its shed is its database. Asking the plumber is calling his API and his marked sheet is the contract. The supervisor is the edge API and the shorthand is an internal API. Forty trips are chatty calls. The handyman is the monolith that suits a small job.**

---

## 2. Drawing Service Lines Around the Business

Good service lines follow what the business does and not how the code is layered.

A medicine distributor keeps a catalogue and sets prices and tracks stock and takes orders. Each is a business capability that one team can own as one service. Inside each service a word has one meaning so the same medicine looks different from each side.

| Service | What Medicine Means There | Data It Owns |
|---|---|---|
| Catalogue | Name and salt and pack size | The master list |
| Pricing | A rate for each shop | Rate cards and schemes |
| Stock | Batches with expiry | Shelf counts and held units |
| Orders | A line with units and the agreed price | Orders and their lines |

- **Split by Capability**: Catalogue and stock and orders. Most features touch one service and each slice has one owner.
- **Split by Layer**: Validation and data and logic services. Every feature touches all three and teams wait on each other.

If most changes need edits in three services at once the lines are in the wrong place.

---

## 3. One Database per Service

A service owns its data and nobody else touches it. Others ask through the API.

This is what makes a service independent. The owner can rename a column or change stores without asking anyone. Its rules live in one place too. If stock sets packets aside for a hospital only the stock API knows that held units are not free.

![The shortcut reads stock tables directly and breaks when a column changes. The contract path calls the stock API which maps new storage to the same reply](../images/microservices-apis/shared-table.png)

*The shortcut saves one call and taxes every later change.*

Orders might write the shortcut as one query.

```sql
SELECT medicine_id, qty
FROM stock.shelf
WHERE medicine_id IN ('MED-4417', 'MED-2210');
```

It ties orders to a table name and to what a column means today. The API call ties it only to a reply the stock team promised to keep.

```plaintext
POST /internal/stock/v1/availability
Content-Type: application/json

{"medicineIds": ["MED-4417", "MED-2210"]}

HTTP/1.1 200 OK
Content-Type: application/json

{"items": [{"medicineId": "MED-4417", "available": 200},
           {"medicineId": "MED-2210", "available": 0}]}
```

A separate schema with its own login is enough. Revoke outside logins so the rule holds by force and not by habit.

> **Golden Rule**
> 
> A service's tables are its private memory. Other services ask through its API and never read or write those tables.

---

## 4. Edge APIs Versus Internal APIs

The **API Gateway** lesson covered the front door. Here the question is how the APIs behind it differ from the ones it exposes.

| Concern | Edge API | Internal API |
|---|---|---|
| Callers | Apps and partners you do not control | Your own services that you can list |
| Auth | User tokens or API keys and rate limits at the gateway | A service identity on every call even inside the network |
| Versioning | Major versions live for years | Per service and owners can reach every caller |
| Error detail | Safe message and code and request id | Which dependency failed and whether to retry |

The edge reply is short and safe for a chemist.

```json
{
  "error": {
    "code": "ITEM_UNAVAILABLE",
    "message": "Some medicines in your cart are out of stock.",
    "requestId": "req_81c4"
  }
}
```

The internal reply says what broke and whether to retry.

```json
{
  "error": {
    "code": "BATCH_EXPIRED",
    "message": "Batch B2291 of MED-4417 expired on 2026-10-31",
    "service": "stock",
    "retryable": false,
    "requestId": "req_81c4"
  }
}
```

Never expose an internal API straight to the internet. Its error detail and loose limits were written for known callers.

---

## 5. Owning the Contract Between Teams

One team owns each service and its API. Other teams see only the contract.

- The contract lives in the owner's repository as an OpenAPI or .proto file and changes get reviewed like code.
- Consumer teams can ask for changes but the owner decides and tracks who calls what.
- Tables and queues and caches stay off the contract.

Conway's law says a system ends up shaped like the way its teams talk. Give each team one capability and team boundaries become service boundaries. Module 12 shows how contract tests keep both sides honest.

---

## 6. Coarse Calls and the Distributed Monolith

A function call in one process is nearly free. Across a network every call adds a hop and a fresh way to fail.

An order screen with 60 lines that fetches name and price and stock per line makes 180 calls. A coarse interface takes the whole list in one call per service.

![Chatty asks once per line and makes 180 calls with 2,160 ms of fake network time and an 83.5 percent chance that all succeed. Coarse makes 3 calls with 36 ms and a 99.7 percent chance](../images/microservices-apis/chatty-coarse.png)

*Same data with sixty times fewer hops.*

Firing the 180 calls in parallel hides some of the wait but keeps the failure odds and the load. Coarse does not mean one giant endpoint either. Shape each call around a real task such as checking a whole cart.

These signs mean your services have become a distributed monolith.

- Two services must deploy together or something breaks.
- Services read each other's tables.
- One user request waits on a long chain of calls.

> **Golden Rule**
> 
> If two services always change together they are really one service. Merge them or move the line.

---

## 7. Changing Services and Sharing Code

The **Backward Compatibility** lesson covered safe and breaking changes. Between services the same rules hold with a few twists.

- **Additive changes:** Add fields and endpoints. Never rename or remove a field or change its meaning in place.
- **Tolerant readers:** Callers read only the fields they need and ignore new ones.
- **Versions per service:** Stock can run v1 and v2 side by side while pricing stays on v1. A company wide v3 is a distributed monolith in disguise.

Sharing code needs the same care.

- **Shared Domain Library**: One package holds the Medicine and Order classes for everyone. A field change forces every team to redeploy together.
- **Published Contract**: The owner publishes the API description. Each caller generates a thin client and upgrades when it chooses.

Small shared libraries for logging or retries are fine because they carry no business data.

---

## 8. Copied Data and Ids That Point Elsewhere

Without shared tables a service keeps the id of data another service owns and copies only what it needs.

```json
{
  "orderId": "ord_77120",
  "chemistId": "CH-118",
  "lines": [
    {
      "medicineId": "MED-4417",
      "nameAtOrder": "ORS packet 21.8 g",
      "unitPriceRupees": 21,
      "units": 200
    }
  ]
}
```

- `medicineId` is an opaque string owned by catalogue. Orders never parses it or joins on it.
- The name and price are a snapshot. An invoice must show what the chemist agreed to even after a rename.
- Copies that must stay fresh are refreshed from the owner's API or its change events.
- Plan for ids that no longer resolve such as a withdrawn medicine.

Across services copying is expected because each copy has one clear owner of the truth.

---

## 9. When a Monolith Is the Better Choice

Microservices solve team problems at a price. A small team pays that price and gets little back.

![Ask whether teams block each other and whether business lines are stable and whether a part needs separate scale. Any no keeps a modular monolith](../images/microservices-apis/monolith.png)

*Split when the pain is real and the line is clear.*

- A team of five or six ships faster with one codebase and one deploy.
- Moving a boundary inside one codebase is a refactor. Between services it is a migration.
- A modular monolith with strict modules keeps the clean design with no network in between. Pull a module out later along that seam.

---

## 10. A Real Story: The ORS Packets That Were Already Taken

Raigarh in Chhattisgarh grew around its steel and power plants.

A medicine distributor there supplies about 700 chemist shops. Founder Rajnish Kesharwani was a medical representative for fifteen years. In 2025 developer Khushboo Banjare split its backend into five services.

To ship faster the orders team kept a read only login to the stock database. The order screen asked three services about each line one by one. A typical 60 line order made 180 calls and took over two seconds. Stock and orders always deployed together on Sunday nights.

In August 2026 the dengue season began and the district hospital signed a supply contract. The stock team held 3,000 ORS packets for it in a new `held` column and left `qty` as the shelf count. The stock API subtracted held units that day. Orders kept reading `qty`.

Over three days chemists were promised about 2,400 packets that belonged to the hospital. The dispatch desk cut 140 orders short and Rajnish phoned many shop owners himself.

![A hospital contract holds 3,000 ORS packets and the stock API subtracts them. Orders still reads qty from the table and promises 2,400 held packets so 140 orders are cut](../images/microservices-apis/story.png)

*The API knew the truth but orders never checked.*

Khushboo closed the shortcut over the next two weeks.

> 💡 **Step by Step**
> 
> - She removed the orders login from the stock database.
> - Stock added `POST /internal/stock/v1/availability` for up to 200 ids. Pricing added a quote for a whole cart.
> - The order screen dropped from 180 internal calls to 3.
> - Each contract moved into its owner's repository and only additive changes were allowed.
> - Order lines began storing the medicine id with a copy of the name and price.
> - Stock now deploys on its own on any weekday.

The October fever rush passed with no oversold lines.

---

## 11. Count Calls and Test Readers in Node.js

This demo runs three tiny services on `node:http`. It prices a 60 line order both ways and counts every call. Then stock ships held units and three readers react. Each call costs a fixed fake 12 ms.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const HOP_MS = 12;
const CALL_WORKS = 0.999;
const ORS = "MED-4417";

const medicines = Array.from({ length: 60 }, (_, i) => ({
  id: `MED-${4401 + i}`,
  name: i === 16 ? "ORS packet 21.8 g" : `Medicine ${4401 + i}`,
  rupees: i === 16 ? 21 : 18 + ((i * 37) % 240),
}));
const byId = new Map(medicines.map((m) => [m.id, m]));
const order = medicines.map((m, i) => ({ id: m.id, units: 2 + ((i * 5) % 20) }));

const stockDb = new Map(medicines.map((m, i) => [m.id, { qty: 40 + ((i * 13) % 90) }]));
stockDb.set(ORS, { qty: 3200 });
let stockVersion = 1;

const free = (id) => {
  const row = stockDb.get(id);
  return stockVersion === 1 ? row.qty : row.qty - row.held;
};
const stockItem = (id) => (stockVersion === 1 ? { id, available: free(id) } : { id, available: free(id), held: stockDb.get(id).held });

const routes = {
  catalogue: (method, url, body) => {
    const one = url.match(/^\/internal\/catalogue\/v1\/medicines\/(.+)$/);
    if (method === "GET" && one) return { id: one[1], name: byId.get(one[1]).name };
    if (method === "POST" && url === "/internal/catalogue/v1/lookup") return { items: body.ids.map((id) => ({ id, name: byId.get(id).name })) };
  },
  pricing: (method, url, body) => {
    const one = url.match(/^\/internal\/pricing\/v1\/prices\/(.+)$/);
    if (method === "GET" && one) return { id: one[1], rupees: byId.get(one[1]).rupees };
    if (method === "POST" && url === "/internal/pricing/v1/quotes") {
      const lines = body.lines.map((l) => ({ id: l.id, units: l.units, lineRupees: l.units * byId.get(l.id).rupees }));
      return { lines, totalRupees: lines.reduce((s, l) => s + l.lineRupees, 0) };
    }
  },
  stock: (method, url, body) => {
    const one = url.match(/^\/internal\/stock\/v1\/items\/(.+)$/);
    if (method === "GET" && one) return stockItem(one[1]);
    if (method === "POST" && url === "/internal/stock/v1/availability") return { items: body.ids.map(stockItem) };
  },
};

const readBody = (req) =>
  new Promise((resolve) => {
    let data = "";
    req.on("data", (chunk) => (data += chunk));
    req.on("end", () => resolve(data ? JSON.parse(data) : null));
  });

const start = (route) =>
  new Promise((resolve) => {
    const server = http.createServer(async (req, res) => {
      const out = route(req.method, req.url, await readBody(req));
      res.writeHead(out ? 200 : 404, { "content-type": "application/json", connection: "close" });
      res.end(JSON.stringify(out ?? { error: "not_found" }));
    });
    server.listen(0, "127.0.0.1", () => resolve({ server, base: `http://127.0.0.1:${server.address().port}` }));
  });

const running = {};
for (const name of Object.keys(routes)) running[name] = await start(routes[name]);

const counts = { catalogue: 0, pricing: 0, stock: 0 };
const call = async (service, path, body) => {
  counts[service]++;
  const init = body ? { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(body) } : {};
  const res = await fetch(running[service].base + path, init);
  return res.json();
};

const chatty = async (lines) => {
  let total = 0;
  for (const line of lines) {
    await call("catalogue", `/internal/catalogue/v1/medicines/${line.id}`);
    const price = await call("pricing", `/internal/pricing/v1/prices/${line.id}`);
    const stock = await call("stock", `/internal/stock/v1/items/${line.id}`);
    total += Math.min(line.units, stock.available) * price.rupees;
  }
  return total;
};

const coarse = async (lines) => {
  const ids = lines.map((l) => l.id);
  await call("catalogue", "/internal/catalogue/v1/lookup", { ids });
  const stock = await call("stock", "/internal/stock/v1/availability", { ids });
  const freeById = new Map(stock.items.map((s) => [s.id, s.available]));
  const quote = await call("pricing", "/internal/pricing/v1/quotes", { lines: lines.map((l) => ({ id: l.id, units: Math.min(l.units, freeById.get(l.id)) })) });
  return quote.totalRupees;
};

const rupees = (n) => {
  const s = String(n);
  const head = s.slice(0, -3).replace(/\B(?=(\d{2})+(?!\d))/g, ",");
  return `₹${head ? `${head},` : ""}${s.slice(-3)}`;
};

const report = async (title, design) => {
  for (const k of Object.keys(counts)) counts[k] = 0;
  const total = await design(order);
  const calls = Object.values(counts).reduce((a, b) => a + b, 0);
  console.log(title);
  for (const [k, n] of Object.entries(counts)) console.log(`  ${k.padEnd(10)} ${String(n).padStart(3)} ${n === 1 ? "call" : "calls"}`);
  console.log(`  ${"total".padEnd(10)} ${String(calls).padStart(3)} calls`);
  console.log(`  fake network time   ${calls * HOP_MS} ms`);
  console.log(`  every call works    ${(CALL_WORKS ** calls * 100).toFixed(1)}% of the time`);
  console.log(`  order total         ${rupees(total)}`);
  console.log("");
};

console.log(`Order from chemist CH-118 with ${order.length} lines at ${HOP_MS} ms per call`);
console.log("");
await report("Chatty design: one call per line to each service", chatty);
await report("Coarse design: one batch call to each service", coarse);

const tableReader = async (id) => stockDb.get(id).qty;
const strictReader = async (id) => {
  const { items } = await call("stock", "/internal/stock/v1/availability", { ids: [id] });
  const extra = Object.keys(items[0]).filter((k) => k !== "id" && k !== "available");
  if (extra.length) throw new Error(`unknown field ${extra.join(" ")} in the stock reply`);
  return items[0].available;
};
const tolerantReader = async (id) => {
  const { items } = await call("stock", "/internal/stock/v1/availability", { ids: [id] });
  return items[0].available;
};
const readers = [
  ["table reader", tableReader],
  ["strict reader", strictReader],
  ["tolerant reader", tolerantReader],
];

const promise = async (want) => {
  for (const [label, reader] of readers) {
    try {
      const seen = await reader(ORS);
      const promised = Math.min(want, seen);
      const real = free(ORS);
      const tail = promised > real ? `  oversold ${promised - real}` : promised < want ? `  backorder ${want - promised}` : "";
      console.log(`  ${label.padEnd(16)} sees ${String(seen).padStart(4)} free  promises ${promised}${tail}`);
    } catch (err) {
      console.log(`  ${label.padEnd(16)} fails  ${err.message}`);
    }
  }
};

console.log(`Stock v1 and chemist CH-118 asks for 500 of ${ORS} ${byId.get(ORS).name}`);
await promise(500);
console.log("");

for (const row of stockDb.values()) row.held = 0;
stockDb.get(ORS).held = 3000;
stockVersion = 2;
console.log("Stock v2 holds 3000 packets for the district hospital");
await promise(500);

for (const { server } of Object.values(running)) server.close();
```

Save the file as microservices_apis.mjs and run `node microservices_apis.mjs` in a terminal.

```plaintext
Order from chemist CH-118 with 60 lines at 12 ms per call

Chatty design: one call per line to each service
  catalogue   60 calls
  pricing     60 calls
  stock       60 calls
  total      180 calls
  fake network time   2160 ms
  every call works    83.5% of the time
  order total         ₹73,672

Coarse design: one batch call to each service
  catalogue    1 call
  pricing      1 call
  stock        1 call
  total        3 calls
  fake network time   36 ms
  every call works    99.7% of the time
  order total         ₹73,672

Stock v1 and chemist CH-118 asks for 500 of MED-4417 ORS packet 21.8 g
  table reader     sees 3200 free  promises 500
  strict reader    sees 3200 free  promises 500
  tolerant reader  sees 3200 free  promises 500

Stock v2 holds 3000 packets for the district hospital
  table reader     sees 3200 free  promises 500  oversold 300
  strict reader    fails  unknown field held in the stock reply
  tolerant reader  sees  200 free  promises 200  backorder 300
```

Here is what each part of the code does.

1. **routes.** Each service answers a GET for one medicine and a POST for many.
2. **call.** Sends every request and counts calls per service.
3. **chatty and coarse.** Price the same order per line or as one list.
4. **stockDb.** The private store of the stock service that only the table reader touches.
5. **The readers.** One reads `qty` and one rejects unknown fields. The tolerant one takes `available` and ignores the rest.

Notice that both designs reach ₹73,672 but chatty needs 180 calls. On stock v2 the table reader oversells by 300 and the strict reader fails on a field it never needed. Only the tolerant reader stays correct.

Try these changes yourself.

1. Set `HOP_MS` to 40 to model two data centres.
2. Cap the stock batch at 25 ids and send three batches.
3. Rename `qty` inside the stock store and see which readers notice.

---

## 12. Common Mistakes

These mistakes turn a set of services into one tangled system.

- Splitting by technical layer instead of business capability.
- Reading or writing another service's tables for speed.
- Exposing internal APIs and their error detail to the internet.
- Fetching one item per call inside a loop.
- Sharing a library of business classes across services.
- Starting with ten services before the team or the boundaries are ready.

---

## 13. Interview Questions

These questions test whether you can design service boundaries and not only name them.

| Question | Short Answer |
|---|---|
| How do you draw service boundaries? | By business capability and bounded context so most features touch one service. |
| Why give each service its own database? | So the owner can change storage freely while others depend only on the API. |
| How do edge and internal APIs differ? | Edge APIs face unknown callers with user auth and long lived versions and safe errors. Internal ones face known services with richer errors. |
| What is a distributed monolith? | Services that must change and deploy together because of shared tables or chatty calls. |
| Why are chatty interfaces a problem? | 180 calls at 99.9% each all work only 83.5% of the time and each adds delay. |
| How do you change an internal API safely? | Add fields and read tolerantly. Version that one service when a break is unavoidable. |
| Shared library or published contract? | A published contract. Shared business classes force lockstep upgrades. |
| When would you keep a monolith? | A small team with unclear boundaries. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Split by business capability so each service owns one area.
- Only the owner touches its data and others use its API.
- Edge and internal APIs differ in callers and auth and versioning and error detail.
- Every contract has one owning team that reviews each change.
- Prefer coarse calls built around real tasks.
- Add fields and read tolerantly and version each service alone.
- Publish contracts instead of sharing business classes.
- Keep ids and snapshots of data other services own.
- Start with a modular monolith until boundaries are clear.

The next lesson **Service-to-Service Communication** looks at how these services actually reach each other.
