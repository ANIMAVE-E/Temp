# API Composition

*API Design › API Architecture*

Source: https://algorithmxlr8.io/api-design/api-composition

A sales screen shows each order with the buyer's name and the product names. In a microservices setup those facts live in three services with three databases. The orders service stores only ids that point to the other two. No SQL join can reach across them. **API composition** answers such a query in code. A composer reads the main list and collects the ids it finds. Then it fetches those ids from the other services and joins the replies in memory.

![A composer reads 10 orders and then calls customers and products once each with the ids it found and joins the replies into one list](../images/api-composition/overview.png)

*Read the main list first and then fetch what it points to.*

This lesson covers who composes and how staged calls batch ids and join them. Then come filters across services and timing gaps and missing records. Last comes the point where a read model wins. A chilli trading firm in Khargone shows it all on one Monday morning.

---

## 1. Understanding the Words

These terms come up in every composition design.

- **API composition:** Answering one query by calling several services and joining their data.
- **Composer:** The code that runs those calls and the join.
- **Driving service:** The service read first. Its rows decide what the answer lists.
- **Dependent call:** A call that needs ids from an earlier reply.
- **Batched lookup:** One call that fetches many records by id such as `GET /customers?ids=C01,C04`.
- **N+1 calls:** One call for the list and one more for every row.
- **Missing reference:** An id whose record the owner no longer returns.
- **Read model:** A separate table built from events that already holds the joined data.

> 💡 **Think of It Like This**
> 
> Think about the Public Information Officer at a district office who answers RTI applications. One asks for every road contract above ₹5 lakh with the contractor's name. The works branch keeps the contract register with only a registration number per contractor. Names sit in the registration branch across the corridor.
> 
> The officer copies the large contracts first. He writes every registration number on one slip and sends it across instead of walking over for each one. He matches the two lists side by side. One contractor was struck off long ago so his line says record not available. Asking only for contractors from Pune would mean reading the whole register first.
> 
> **The officer is the composer and the works branch is the driving service. The single slip is a batched lookup and matching the lists is the in memory join. Record not available is the placeholder. The Pune question shows why filters across services hurt.**

---

## 2. Composition Versus Aggregation

The previous lesson merged calls that did not need each other. Composition starts where one call needs the answer of another.

| Point | API Aggregation | API Composition |
|---|---|---|
| Do calls depend on each other? | No. All start together | Yes. Lookups need ids from the first reply |
| Time taken | The slowest call | The first stage plus the slowest lookup |
| Result | Sections side by side | One list with fields from many owners |
| Main trouble | One slow part | Filters and sorts on fields owned elsewhere |

---

## 3. Who Does the Composing

The join runs somewhere between the client and the services.

| Composer | Good Fit | Watch Out For |
|---|---|---|
| API gateway | A simple lookup join on one route | Join logic hiding in config |
| BFF | One client screen needs the list | Each BFF copying the same join |
| Query service | Many clients need one view such as order history | One more service to own |

A GraphQL federation router is a composer too. It asks other subgraphs for entities by key in one batched `_entities` call.

---

## 4. Calls That Run in Stages

Composition is a small pipeline with a fixed order.

1. Call the driving service with every filter it can apply itself.
2. Collect the ids from its rows and remove duplicates.
3. Call each lookup service once. Lookups that need only stage 1 run in parallel.
4. Join in memory and keep the order of the driving list.
5. Return the page with the cursor from the driving service.

```js
const page = await getJson(`${ORDERS}/orders?limit=10`);
const customerIds = [...new Set(page.items.map((o) => o.customerId))];
const productIds = [...new Set(page.items.flatMap((o) => o.lines.map((l) => l.productId)))];

const [buyers, catalogue] = await Promise.all([
  getJson(`${CUSTOMERS}/customers?ids=${customerIds.join(",")}`),
  getJson(`${PRODUCTS}/products?ids=${productIds.join(",")}`),
]);

const customerById = new Map(buyers.items.map((c) => [c.id, c]));
const productById = new Map(catalogue.items.map((p) => [p.id, p]));

const rows = page.items.map((o) => ({
  order: o.id,
  total: o.total,
  customer: customerById.get(o.customerId) ?? unavailable(o.customerId),
  lines: o.lines.map((l) => ({ qty: l.qty, product: productById.get(l.productId)?.name ?? "Product unavailable" })),
}));
```

Map lookups keep the join linear. A nested `find` grows with rows times lookups. When a lookup needs another lookup such as a supplier behind a product you add a third stage and its full wait.

---

## 5. Batch the Ids Instead of N Calls

The easy first version fetches each buyer inside a loop over orders. It passes testing and falls over under load.

![Lookups for each id make 28 calls and take 363 ms in a row while batched lookups make 3 calls and take 32 ms](../images/api-composition/batching.png)

*The count follows the services and not the rows.*

A batched lookup returns what it found and what it could not find.

```json
{
  "items": [
    { "id": "C01", "name": "Shree Ganesh Masala Mart", "city": "Pune" },
    { "id": "C05", "name": "Bhavani Spices", "city": "Dhule" }
  ],
  "missing": ["C07"]
}
```

- Remove duplicates first. Ten orders often point to seven or eight buyers.
- Key the reply by id. Never trust it to keep the order you sent.
- Cap the list near 100 ids since many proxies refuse request lines above 8 KB. Split longer lists or offer `POST /customers/lookup` as a safe read.
- N single calls fired in parallel cut the wait but still send N requests.

The **GraphQL** lesson batched keys with DataLoader inside one server. A composer applies that idea across services.

> **Golden Rule**
> 
> Collect the ids first and make one call per service. A lookup inside a loop over rows is a bug waiting for traffic.

---

## 6. Filtering and Sorting on Foreign Fields

Paging is easy when one service owns every field in the query. It gets hard when a filter or the sort key lives in another service.

Take a sales head who wants orders above ₹5,000 for customers in Pune sorted by customer name. Orders knows totals but not cities. Customers knows cities but not totals. Neither can sort orders by a name it does not store.

![One filtered page leaves 3 Pune rows. Reading all 35 big orders or starting from the 3 Pune buyers both find the same 14 rows to sort](../images/api-composition/cross-filter.png)

*Both correct paths collect every match before sorting.*

| Strategy | Calls | Orders Read | Correct? |
|---|---|---|---|
| One page then filter | 2 | 10 | No. 3 rows instead of 10 |
| Read every page then join and sort | 7 | 35 | Yes |
| Start from the Pune buyers | 3 | 14 | Yes |

- **Push filters to the owner.** The total goes to orders and the city goes to customers.
- **Drive from the smaller side.** Three Pune buyers fit in a URL. Three thousand would not.
- **A foreign sort needs every candidate.** The next unread page may hold a name that sorts first.
- **Over fetching helps filters only.** Pages of 50 fill a short page faster but never fix the sort.
- **Page 2 repeats the work.** Cache the sorted ids briefly and cap the rows read.

---

## 7. Data Read at Different Moments

A composed answer is not one snapshot. Each service is read a few milliseconds apart.

Say a buyer moves its billing city from Pune to Nashik between the orders call and the customers call. The row now shows a Pune order next to a Nashik address. A lagging replica can also miss a brand new buyer.

- Use composed views for browsing and never for checks that move money or stock.
- Let the owning service decide its own rules such as a credit limit.
- Copy fields an order must keep forever such as the buyer name at order time. The **Microservices APIs** lesson covered these snapshots.

---

## 8. Missing References

Sometimes a lookup cannot find an id. The owner may have deleted it or a replica may not have it yet.

```json
{
  "order": "O1057",
  "total": 7340,
  "customer": { "id": "C07", "name": "Customer unavailable", "city": null, "missing": true }
}
```

- Keep the row with a flagged placeholder. The order is real even when its buyer is gone.
- Use a neutral label unless the owner sends a clear tombstone.
- Never fail the whole page for one missing id.
- Count placeholders. A sudden jump usually means a broken lookup.

---

## 9. When Composition Breaks Down

Composition is the right first step for most reads. Some queries outgrow it.

- Filters and sorts on foreign fields are the main use of the screen.
- Users jump to page 40 or export everything.
- Lookup traffic starts to hurt the owning services.

A CQRS style read model handles these. Owners publish events such as OrderPlaced and CustomerRenamed. A small projector keeps one table with the joined columns and the query becomes one indexed SQL statement with real paging.

```sql
SELECT order_id, customer_name, total_rupees
FROM sales_order_view
WHERE customer_city = 'Pune' AND total_rupees > 5000
ORDER BY customer_name, order_id
LIMIT 10;
```

![Reads that need only lookups by id use composition. Frequent or large filters and sorts on foreign fields move to a read model table fed by events](../images/api-composition/decision.png)

*Compose first and move one query at a time.*

The read model has real costs. It runs seconds behind the owners and is one more store to run. A new column means replaying old events and the projector must ignore duplicates. The outbox from the **Service to Service Communication** lesson keeps those events reliable.

> **Golden Rule**
> 
> Start with batched composition. Build a read model only for queries that need foreign filters and sorts and can live with seconds of lag.

---

## 10. A Real Story: The Pune List With Four Rows

Khargone sits in the Nimar region of Madhya Pradesh. Its farms grow a lot of red chilli and its mandis fill with sacks every winter.

A spice firm there sells chilli powder and whole chillies to about 1,400 wholesalers in Madhya Pradesh and Maharashtra. Founder Rameshwar Kanungo started it with one grinding unit in 2011. In 2024 developer Kamini Dangi split the old billing app into orders and customers and products services with their own Postgres databases.

The web BFF composed the sales screen. Each page of 20 orders fetched every buyer and product line one call at a time. That was about 66 calls a page.

On a Monday in March 2025 Rameshwar was planning a Pune visit. At the 10 AM review 35 sales staff opened the order list together. The customers service hit its connection limit and pages took 9 seconds. His search for big Pune orders showed 4 rows on page 1 with names restarting from A on every page. One page failed for everyone with a 500 because a Nashik wholesaler had closed his account.

![Before the fix a page needed about 66 calls and 9 seconds and the Pune filter showed 4 rows and a closed account broke the page. After it a page needs 3 calls and the filter gives 41 rows in order](../images/api-composition/story.png)

*Batching fixed the list and a read model took the heavy report.*

Kamini rebuilt the composer that week.

> 💡 **Step by Step**
> 
> - She added batched lookups with a cap of 100 ids and a missing list. A page fell from about 66 calls to 3.
> - Missing buyers became a Customer unavailable row and a log counter.
> - Totals were filtered in orders and cities in customers. The composer started from customers when a city had few buyers.
> - Sorting on a buyer field ran only after every match was collected. Past 2,000 rows the screen asked for a narrower search.
> - The monthly dealer report sorted on six columns and kept timing out. It moved to a read model table fed by order and customer events.

The next review opened in under 300 ms. The Pune search returned 41 rows in true name order and the report stayed about 5 seconds behind.

---

## 11. Compose Three Services in Node.js

This demo starts orders and customers and products as tiny HTTP services on port 0 that count their calls. A fake cost of 12 ms per call plus 1 ms per id keeps the output the same everywhere.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const CALL_MS = 12;
const ID_MS = 1;
const PAGE = 10;
const MIN_TOTAL = 5000;
const CITY = "Pune";

const customers = new Map([
  ["C01", { name: "Shree Ganesh Masala Mart", city: "Pune" }],
  ["C02", { name: "Mahalaxmi Kirana Depot", city: "Nashik" }],
  ["C03", { name: "Om Sai Provisions", city: "Indore" }],
  ["C04", { name: "Annapurna Wholesale", city: "Pune" }],
  ["C05", { name: "Bhavani Spices", city: "Dhule" }],
  ["C06", { name: "Kalyan Traders", city: "Nagpur" }],
  ["C07", { name: "Rukmini Stores", city: "Pune" }],
  ["C08", { name: "Vindhya Agencies", city: "Indore" }],
  ["C09", { name: "Deccan Food Mart", city: "Pune" }],
  ["C10", { name: "Malwa Grocers", city: "Bhopal" }],
  ["C11", { name: "Sahyadri Supply Co", city: "Ujjain" }],
  ["C12", { name: "Jai Ambe Traders", city: "Nashik" }],
]);

const products = new Map([
  ["P1", { name: "Chilli powder 1 kg", price: 240 }],
  ["P2", { name: "Whole chilli 5 kg", price: 1150 }],
  ["P3", { name: "Chilli flakes 500 g", price: 160 }],
  ["P4", { name: "Kashmiri chilli 1 kg", price: 420 }],
  ["P5", { name: "Turmeric 1 kg", price: 210 }],
  ["P6", { name: "Coriander 1 kg", price: 180 }],
]);

let seed = 907;
const rand = (n) => {
  seed = (seed * 48271) % 2147483647;
  return seed % n;
};

const active = [...customers.keys()].filter((id) => id !== "C07");
const orders = [];
for (let i = 0; i < 60; i++) {
  const customerId = i === 3 || i === 37 ? "C07" : active[rand(active.length)];
  const lineCount = 1 + rand(3);
  const lines = [];
  while (lines.length < lineCount) {
    const productId = `P${1 + rand(6)}`;
    if (lines.some((l) => l.productId === productId)) continue;
    lines.push({ productId, qty: 2 * (1 + rand(10)) });
  }
  const total = lines.reduce((sum, l) => sum + l.qty * products.get(l.productId).price, 0);
  orders.push({ id: `O${1060 - i}`, customerId, lines, total });
}

const calls = { orders: 0, customers: 0, products: 0 };
const resetCalls = () => Object.keys(calls).forEach((k) => (calls[k] = 0));
const totalCalls = () => calls.orders + calls.customers + calls.products;

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

const lookupService = (name, store) => (req, res) => {
  calls[name]++;
  const url = new URL(req.url, "http://local");
  const single = url.pathname.split("/")[2];
  if (single) {
    const row = store.get(single);
    return row ? send(res, 200, { id: single, ...row }) : send(res, 404, { error: "not found" });
  }
  const city = url.searchParams.get("city");
  if (city) return send(res, 200, { items: [...store].filter(([, r]) => r.city === city).map(([id, r]) => ({ id, ...r })) });
  const ids = [...new Set((url.searchParams.get("ids") ?? "").split(",").filter(Boolean))];
  send(res, 200, {
    items: ids.filter((id) => store.has(id)).map((id) => ({ id, ...store.get(id) })),
    missing: ids.filter((id) => !store.has(id)),
  });
};

const ordersService = (req, res) => {
  calls.orders++;
  const url = new URL(req.url, "http://local");
  const limit = Number(url.searchParams.get("limit") ?? PAGE);
  const minTotal = Number(url.searchParams.get("minTotal") ?? 0);
  const only = url.searchParams.get("customerIds")?.split(",");
  const after = url.searchParams.get("after");
  let rows = orders.filter((o) => o.total >= minTotal && (!only || only.includes(o.customerId)));
  if (after) rows = rows.slice(rows.findIndex((o) => o.id === after) + 1);
  const items = rows.slice(0, limit);
  send(res, 200, { items, next: rows.length > limit ? items.at(-1).id : null });
};

const servers = [];
const base = {};
const start = (name, handler) =>
  new Promise((resolve) => {
    const server = http.createServer(handler);
    servers.push(server);
    server.listen(0, "127.0.0.1", () => {
      base[name] = `http://127.0.0.1:${server.address().port}`;
      resolve();
    });
  });

await start("orders", ordersService);
await start("customers", lookupService("customers", customers));
await start("products", lookupService("products", products));

const get = async (service, path) => {
  const res = await fetch(base[service] + path);
  const body = await res.json();
  return res.ok ? body : null;
};

const cost = (ids) => CALL_MS + ids * ID_MS;
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const pad = (s, n) => String(s).padEnd(n);
const say = (s = "") => console.log(s);
const unique = (list) => [...new Set(list)];

const naivePage = async () => {
  resetCalls();
  let ms = cost(0);
  const page = await get("orders", `/orders?limit=${PAGE}`);
  const rows = [];
  for (const o of page.items) {
    const customer = await get("customers", `/customers/${o.customerId}`);
    ms += cost(1);
    const items = [];
    for (const l of o.lines) {
      const product = await get("products", `/products/${l.productId}`);
      ms += cost(1);
      items.push({ name: product.name, qty: l.qty });
    }
    rows.push({ order: o.id, customer: customer.name, items, total: o.total });
  }
  return { rows, ms, page: page.items };
};

const missingCustomer = (id) => ({ id, name: "Customer unavailable", city: null, missing: true });

const joinRows = (list, customerReply, productReply, withPlaceholder = true) => {
  const customerById = new Map(customerReply.items.map((c) => [c.id, c]));
  const productById = new Map(productReply.items.map((p) => [p.id, p]));
  return list.map((o) => {
    const customer = customerById.get(o.customerId) ?? (withPlaceholder ? missingCustomer(o.customerId) : undefined);
    return {
      order: o.id,
      customer: customer.name,
      city: customer.city,
      missing: customer.missing ?? false,
      items: o.lines.map((l) => ({ name: productById.get(l.productId).name, qty: l.qty })),
      total: o.total,
    };
  });
};

const batchedPage = async (withPlaceholder = true) => {
  resetCalls();
  const page = await get("orders", `/orders?limit=${PAGE}`);
  const customerIds = unique(page.items.map((o) => o.customerId));
  const productIds = unique(page.items.flatMap((o) => o.lines.map((l) => l.productId)));
  const [customerReply, productReply] = await Promise.all([
    get("customers", `/customers?ids=${customerIds.join(",")}`),
    get("products", `/products?ids=${productIds.join(",")}`),
  ]);
  const ms = cost(0) + Math.max(cost(customerIds.length), cost(productIds.length));
  return { customerIds, productIds, customerReply, ms, rows: () => joinRows(page.items, customerReply, productReply, withPlaceholder) };
};

say(`Sales screen: newest ${PAGE} orders with customer and product names`);
say(`fake cost: ${CALL_MS} ms for every call plus ${ID_MS} ms for each id asked for`);
say();

const naive = await naivePage();
const lineCount = naive.page.reduce((sum, o) => sum + o.lines.length, 0);
const naiveCalls = { ...calls };
say("Step 1. One lookup per order and one per line");
say(`  orders calls     ${naiveCalls.orders}`);
say(`  customer calls   ${naiveCalls.customers}   for only ${unique(naive.page.map((o) => o.customerId)).length} different customers`);
say(`  product calls    ${naiveCalls.products}   for ${lineCount} lines and only ${unique(naive.page.flatMap((o) => o.lines.map((l) => l.productId))).length} different products`);
say(`  total calls      ${totalCalls()}`);
say(`  fake time        ${totalCalls()} calls one after another = ${naive.ms} ms`);
say();

const batched = await batchedPage();
const batchedCalls = totalCalls();
say("Step 2. One batched lookup per service");
say(`  GET /orders?limit=${PAGE}`);
say(`  GET /customers?ids=${batched.customerIds.join(",")}`);
say(`  GET /products?ids=${batched.productIds.join(",")}`);
say(`  total calls      ${batchedCalls}`);
say(`  fake time        orders ${cost(0)} ms then customers ${cost(batched.customerIds.length)} ms and products ${cost(batched.productIds.length)} ms together = ${batched.ms} ms`);
say(`  calls saved      ${naiveCalls.orders + naiveCalls.customers + naiveCalls.products - batchedCalls} of ${naiveCalls.orders + naiveCalls.customers + naiveCalls.products}`);
say();

const joined = batched.rows();
const same = JSON.stringify(joined.map((r) => [r.order, r.customer, r.total])) === JSON.stringify(naive.rows.map((r) => [r.order, r.customer, r.total]));
say("Step 3. The in memory join by id");
say(`  ${pad("order", 7)}${pad("customer", 26)}${pad("city", 8)}${pad("lines", 7)}total`);
for (const r of joined) say(`  ${pad(r.order, 7)}${pad(r.customer, 26)}${pad(r.city, 8)}${pad(r.items.length, 7)}${rupees(r.total)}`);
say(`  same rows as step 1: ${same ? "yes" : "no"}`);
const first = joined[0];
say(`  ${first.order} in full: ${first.customer} in ${first.city} for ${rupees(first.total)}`);
for (const item of first.items) say(`    ${item.name} x ${item.qty}`);
say();

customers.delete("C07");
say("Step 4. Rukmini Stores closed its account and C07 was deleted");
const strict = await batchedPage(false);
say(`  customers reply  ${strict.customerReply.items.length} found and missing ${JSON.stringify(strict.customerReply.missing)}`);
try {
  strict.rows();
  say("  without a placeholder: page built");
} catch (err) {
  say(`  without a placeholder: ${err.name} and the whole page fails`);
}
const safe = (await batchedPage(true)).rows();
const placeholderRow = safe.find((r) => r.missing);
say(`  with a placeholder:    ${placeholderRow.order} shows "${placeholderRow.customer}" and the other ${safe.length - 1} rows are untouched`);
say(`  placeholders on this page: ${safe.filter((r) => r.missing).length}`);
say();

say(`Step 5. Orders above ${rupees(MIN_TOTAL)} for customers in ${CITY} sorted by customer name`);
const bigOrders = orders.filter((o) => o.total >= MIN_TOTAL).length;
say(`  orders service holds ${orders.length} orders and ${bigOrders} are above ${rupees(MIN_TOTAL)}`);
say();

resetCalls();
const firstPage = await get("orders", `/orders?limit=${PAGE}&minTotal=${MIN_TOTAL}`);
const firstCustomers = await get("customers", `/customers?ids=${unique(firstPage.items.map((o) => o.customerId)).join(",")}`);
const cityOf = new Map(firstCustomers.items.map((c) => [c.id, c.city]));
const onePageRows = firstPage.items.filter((o) => cityOf.get(o.customerId) === CITY);
say("  A. Read one page and then filter");
say(`     orders read ${firstPage.items.length}   ${CITY} rows ${onePageRows.length}   calls ${totalCalls()}`);
say(`     the screen asked for ${PAGE} rows and got ${onePageRows.length}`);
say();

resetCalls();
let msB = 0;
let after = null;
let pagesB = 0;
const readB = [];
const known = new Map();
do {
  const page = await get("orders", `/orders?limit=${PAGE}&minTotal=${MIN_TOTAL}${after ? `&after=${after}` : ""}`);
  msB += cost(0);
  pagesB++;
  readB.push(...page.items);
  const fresh = unique(page.items.map((o) => o.customerId)).filter((id) => !known.has(id));
  if (fresh.length) {
    const reply = await get("customers", `/customers?ids=${fresh.join(",")}`);
    msB += cost(fresh.length);
    for (const c of reply.items) known.set(c.id, c);
    for (const id of reply.missing) known.set(id, missingCustomer(id));
  }
  after = page.next;
} while (after);
const gone = readB.filter((o) => known.get(o.customerId).missing).length;
const matchB = readB
  .filter((o) => known.get(o.customerId).city === CITY)
  .map((o) => ({ order: o.id, customer: known.get(o.customerId).name, total: o.total }))
  .sort((a, b) => a.customer.localeCompare(b.customer) || b.total - a.total);
const shownB = matchB.slice(0, PAGE);
say("  B. Read every matching page and then join and sort");
say(`     pages read ${pagesB}   orders read ${readB.length}   orders calls ${calls.orders}   customer calls ${calls.customers}`);
say(`     rows that match ${matchB.length}   rows shown ${shownB.length}   rows read but not shown ${readB.length - shownB.length}`);
say(`     orders whose customer is gone and cannot be placed in a city: ${gone}`);
say(`     calls ${totalCalls()}   fake time ${msB} ms`);
for (const r of shownB) say(`     ${pad(r.order, 7)}${pad(r.customer, 26)}${rupees(r.total)}`);
say();

resetCalls();
const cityReply = await get("customers", `/customers?city=${CITY}`);
let msC = cost(0);
const cityIds = cityReply.items.map((c) => c.id);
const nameOf = new Map(cityReply.items.map((c) => [c.id, c.name]));
const readC = [];
let pagesC = 0;
after = null;
do {
  const page = await get("orders", `/orders?limit=${PAGE}&minTotal=${MIN_TOTAL}&customerIds=${cityIds.join(",")}${after ? `&after=${after}` : ""}`);
  msC += cost(cityIds.length);
  pagesC++;
  readC.push(...page.items);
  after = page.next;
} while (after);
const shownC = readC
  .map((o) => ({ order: o.id, customer: nameOf.get(o.customerId), total: o.total }))
  .sort((a, b) => a.customer.localeCompare(b.customer) || b.total - a.total)
  .slice(0, PAGE);
say(`  C. Start from the customers in ${CITY}`);
say(`     GET /customers?city=${CITY} gives ${cityIds.length} ids: ${cityIds.join(",")}`);
say(`     orders pages ${pagesC}   orders read ${readC.length}   calls ${totalCalls()}   fake time ${msC} ms`);
say(`     same ${PAGE} rows as B: ${JSON.stringify(shownC) === JSON.stringify(shownB) ? "yes" : "no"}`);
say();
say(`  Page 2 of this screen repeats all the work of B or C because no single service`);
say(`  can sort orders by a customer name it does not store.`);

for (const s of servers) {
  s.closeAllConnections();
  s.close();
}
```

Save the file as composition.mjs and run `node composition.mjs` in a terminal.

```plaintext
Sales screen: newest 10 orders with customer and product names
fake cost: 12 ms for every call plus 1 ms for each id asked for

Step 1. One lookup per order and one per line
  orders calls     1
  customer calls   10   for only 8 different customers
  product calls    17   for 17 lines and only 6 different products
  total calls      28
  fake time        28 calls one after another = 363 ms

Step 2. One batched lookup per service
  GET /orders?limit=10
  GET /customers?ids=C05,C01,C09,C07,C03,C12,C04,C06
  GET /products?ids=P2,P1,P5,P4,P3,P6
  total calls      3
  fake time        orders 12 ms then customers 20 ms and products 18 ms together = 32 ms
  calls saved      25 of 28

Step 3. The in memory join by id
  order  customer                  city    lines  total
  O1060  Bhavani Spices            Dhule   2      ₹13,040
  O1059  Shree Ganesh Masala Mart  Pune    3      ₹29,720
  O1058  Deccan Food Mart          Pune    2      ₹10,800
  O1057  Rukmini Stores            Pune    2      ₹7,340
  O1056  Om Sai Provisions         Indore  2      ₹8,200
  O1055  Jai Ambe Traders          Nashik  1      ₹16,100
  O1054  Bhavani Spices            Dhule   1      ₹320
  O1053  Annapurna Wholesale       Pune    2      ₹5,400
  O1052  Deccan Food Mart          Pune    1      ₹1,680
  O1051  Kalyan Traders            Nagpur  1      ₹960
  same rows as step 1: yes
  O1060 in full: Bhavani Spices in Dhule for ₹13,040
    Whole chilli 5 kg x 8
    Chilli powder 1 kg x 16

Step 4. Rukmini Stores closed its account and C07 was deleted
  customers reply  7 found and missing ["C07"]
  without a placeholder: TypeError and the whole page fails
  with a placeholder:    O1057 shows "Customer unavailable" and the other 9 rows are untouched
  placeholders on this page: 1

Step 5. Orders above ₹5,000 for customers in Pune sorted by customer name
  orders service holds 60 orders and 35 are above ₹5,000

  A. Read one page and then filter
     orders read 10   Pune rows 3   calls 2
     the screen asked for 10 rows and got 3

  B. Read every matching page and then join and sort
     pages read 4   orders read 35   orders calls 4   customer calls 3
     rows that match 14   rows shown 10   rows read but not shown 25
     orders whose customer is gone and cannot be placed in a city: 2
     calls 7   fake time 96 ms
     O1019  Annapurna Wholesale       ₹23,940
     O1039  Annapurna Wholesale       ₹21,780
     O1029  Annapurna Wholesale       ₹18,540
     O1011  Annapurna Wholesale       ₹15,480
     O1032  Annapurna Wholesale       ₹6,240
     O1053  Annapurna Wholesale       ₹5,400
     O1040  Deccan Food Mart          ₹14,880
     O1003  Deccan Food Mart          ₹11,600
     O1058  Deccan Food Mart          ₹10,800
     O1034  Deccan Food Mart          ₹6,360

  C. Start from the customers in Pune
     GET /customers?city=Pune gives 3 ids: C01,C04,C09
     orders pages 2   orders read 14   calls 3   fake time 42 ms
     same 10 rows as B: yes

  Page 2 of this screen repeats all the work of B or C because no single service
  can sort orders by a customer name it does not store.
```

Here is what each part of the code does.

1. **The data.** Twelve wholesalers and six products and 60 orders from a seeded generator.
2. **ordersService.** Filters by `minTotal` and `customerIds` and pages with an `after` cursor.
3. **lookupService.** Serves one id or a batch with a missing list and filters customers by city.
4. **naivePage.** The N+1 composer that fetches each buyer and product alone.
5. **batchedPage and joinRows.** One lookup per service in parallel and a Map join with an optional placeholder.
6. **Step 5.** Three ways to answer the Pune query with counts.

Notice that step 1 made 28 calls and step 2 made 3 with the same rows. In step 4 the strict join threw a TypeError while the placeholder cost one row. In step 5 one page gave 3 rows instead of 10. Starting from the Pune buyers read 14 orders instead of 35. Both orders of the deleted buyer dropped out because its city was unknown.

Try these changes yourself.

1. Raise PAGE to 20 and watch the N+1 count grow while the batched count stays at 3.
2. Make the customers service refuse more than 5 ids and split the lookup into chunks.
3. Move five more buyers to Pune and see when starting from customers stops paying off.

---

## 12. Common Mistakes

These mistakes turn a simple join into a slow or wrong screen.

- Fetching one record per row instead of one batch per service.
- Filtering one page after the join and showing a short page.
- Sorting each page on its own by a foreign field.
- Failing the response when one id is missing.
- Treating a composed answer as one consistent snapshot.
- Building a read model for a list that only needs batched lookups.

---

## 13. Interview Questions

Composition comes up whenever a design splits data across services.

| Question | Short Answer |
|---|---|
| What is API composition? | A composer calls the owning services and joins their data in memory for one query. |
| How does it differ from aggregation? | Aggregated calls run at once. Composed calls need ids from an earlier reply. |
| How do you avoid N+1 calls between services? | Dedupe the ids and fetch each service once with an ids list. |
| Why are foreign filters and sorts hard? | No service owns every field. You read many rows and join before you can filter or sort. |
| How would you list big Pune orders by buyer name? | Push each filter to its owner and drive from the smaller side. Sort after the join or use a read model. |
| A lookup id is missing. What do you return? | The row with a flagged placeholder. Never a 500 for the page. |
| When would you move to a read model? | When foreign filters or deep paging are common and seconds of lag are fine. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Composition reads the driving service first and then fetches what its rows point to.
- Dedupe ids and make one batched call per service.
- Foreign filters need more pages and foreign sorts need every match.
- Composed data comes from slightly different moments.
- Missing ids become flagged placeholders.
- Heavy queries move to a read model fed by events.

This completes Module 11. The next lesson **OpenAPI Specification** starts Module 12 by describing every endpoint of an API in one file that people and tools can read.
