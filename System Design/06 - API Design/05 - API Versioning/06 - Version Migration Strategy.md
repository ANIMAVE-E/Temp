# Version Migration Strategy

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/version-migration-strategy

Shipping v2 is the easy part. Moving every client across without breaking an order is the hard part. A **version migration strategy** is the owner's plan from the day someone says we need v2 to the day the last line of v1 is deleted.

![Decide if v2 is needed and build one service with a v1 adapter. Ship a guide and SDKs and a sandbox. Track clients on a dashboard and switch with canaries and a rollback plan. Delete v1 code after the sunset](../images/version-migration-strategy/overview.png)

*The whole move seen from the owner's side.*

This lesson walks through that plan in order from the first decision to the cleanup. A story from oil mills in Gondal shows a copied codebase going wrong and a planned move going right.

---

## 1. Understanding the Words

These words come up in every migration plan.

- **Additive change:** Adds fields or endpoints or optional inputs and needs no new version.
- **Translation layer:** An adapter that turns v1 calls into v2 service calls.
- **Shadow mode:** Running new code beside old code on real requests and comparing the results quietly.
- **Feature flag:** A config switch that picks a code path without a deploy.
- **Canary:** A small share of traffic on a new path that grows while the numbers stay healthy.
- **Compatibility shim:** Client side code that lets old calls reach the new version with almost no changes.

> 💡 **Think of It Like This**
> 
> Think about a town moving its bus stand from the market road to a new terminal on the bypass. The council first asks if two extra platforms are enough. It builds only when long buses cannot turn.
> 
> For months one depot runs every bus and the old stand becomes a stop on the way. A board lists each old platform beside its new bay. New timetables are printed and drivers make trial runs. Clerks count passengers at both stands and a free shuttle helps elderly travellers. Long route buses move first and a flood plan sends them back for a day. The empty old stand becomes a parking lot.
> 
> **Extra platforms are additive changes. One depot is one business logic and the old stand is the v1 adapter. The board is the mapping table. Timetables are SDKs and trial runs are the sandbox. The count is the dashboard and the shuttle is a shim. Long route buses first is a canary and the flood plan is a rollback. The parking lot is the cleanup.**

---

## 2. Do You Really Need v2?

A new version is the most expensive change an API can make. Each one needs its own docs and tests and SDK and support for a year or more. So sort every wanted change first.

![A change that only adds something ships in v1. One that expand and contract can handle ships in v1 over months. Many breaks or a new core shape lead to v2 and the rest waits](../images/version-migration-strategy/decide.png)

*Most changes never need a new version.*

| Wanted Change | Kind | Where It Ships |
|---|---|---|
| Invoice PDF endpoint | Additive | v1 now |
| hsnCode field in replies | Additive | v1 now |
| Optional deliverySlot input | Additive | v1 now |
| Query parameter st renamed to status | Breaking but small | v1 with expand and contract |
| Many products in one order | Breaks the core shape | v2 |
| Price in paise with GST split out | Breaks the meaning | v2 |

Batch the real breaks into one v2. Clients accept one migration but not three in a year.

> **Golden Rule**
> 
> A new version costs you every day until the old one is gone. Save it for changes that cannot fit in v1.

---

## 3. Run Both Versions on One Codebase

Never build v2 by copying the v1 folder. Every later fix must then land twice and one day it lands once. Build v2 as the real service and put a thin v1 adapter in front of it.

![A v1 client sends item and qty to an adapter that maps fields both ways. A v2 client calls the order service directly. Only the service holds business rules and it stores the v2 model](../images/version-migration-strategy/adapter.png)

*Two front doors lead into one kitchen.*

```js
export const v1Orders = {
  async create(body) {
    const order = await orderService.place({
      customerId: body.customer,
      lines: [{ sku: String(body.item).toUpperCase(), quantity: Number(body.qty) }],
    });
    return toV1(order);
  },
};

function toV1(order) {
  if (order.lines.length > 1) {
    throw new ConflictError(`${order.id} has ${order.lines.length} lines. Read it with GET /v2/orders/${order.id}`);
  }
  const [line] = order.lines;
  return {
    id: order.id,
    customer: order.customerId,
    item: line.sku,
    qty: line.quantity,
    price: order.totalPaise / 100,
    status: V1_STATUS[order.status],
  };
}
```

- The adapter renames and reshapes but never decides a price.
- It keeps v1 quirks such as qty sent as a string.
- Data v1 cannot express gets a clear error with a link to the v2 read and never a partial answer.
- The v1 test suite runs against the adapter to prove the old contract holds.

> **Golden Rule**
> 
> Business rules live in one place. If a fix lands in v1 and again in v2 the adapter is doing too much.

---

## 4. Change the Data Model Behind the Versions

v2 usually exists because the data changed shape. The database moves in steps while v1 keeps working.

1. **Add.** New tables such as order_lines sit beside the old columns.
2. **Backfill.** Each old order becomes one line in batches at night.
3. **Switch reads.** The service and so the adapter read only the new tables.
4. **Drop late.** Old columns go only after v1 code is deleted.

Never let v1 and v2 write separate tables. Syncing two copies is a second migration nobody planned.

---

## 5. Write the Migration Guide

Developers migrate from the guide. Its heart is a table that maps each v1 field to its v2 home.

| v1 Field | v2 Field | What Changes |
|---|---|---|
| customer | customerId | Renamed only |
| item and qty | lines[].sku and lines[].quantity | One product becomes a list |
| price in rupees with GST inside | totalPaise plus subtotalPaise and gstPaise per line | Whole paise and GST rounded per line |
| address as one string | deliverTo with line1 and city and pincode | Structured and validated |
| status OK or HOLD or CNL | confirmed or on_hold or cancelled or partly_dispatched | Words plus one new value |
| created as DD/MM/YYYY | createdAt in ISO 8601 | The time zone is explicit |

```plaintext
POST /v1/orders
{ "customer": "SHOP-118", "item": "TIN15", "qty": 10, "address": "Station Road Jetpur 360370" }

POST /v2/orders
{
  "customerId": "SHOP-118",
  "lines": [{ "sku": "TIN15", "quantity": 10 }],
  "deliverTo": { "line1": "Station Road", "city": "Jetpur", "pincode": "360370" }
}
```

The guide also lists behaviour changes such as rounding and error codes plus a checklist from sandbox to production. Every v1 reply carries Deprecation and Sunset headers that link to it.

---

## 6. SDKs and an Early Sandbox

Most clients upgrade an SDK and test in a sandbox. Both must be ready before v2 goes live.

- Ship v2 as a new major SDK such as 4.0 because method shapes change.
- Keep 3.x on security fixes until the sunset.
- Generate SDKs from the OpenAPI file so names match the guide.
- Open the v2 sandbox six to eight weeks early with test keys and sample data.

Sandbox calls are your earliest sign that a client is moving.

---

## 7. Track Adoption per Client

A launch post moves nobody. You need to see each client.

| Column | Why It Matters |
|---|---|
| Live v1 and v2 calls in 30 days | Real traffic per key |
| Sandbox calls | Who started testing |
| SDK version | Who only needs an upgrade |
| Revenue share | Biggest risk on top |
| Owner and last contact | A ready call list |
| Stage | Not started or testing or canary or done |

Count keys and not requests because a monthly billing job matters as much as a busy app. Phone the owners stuck at not started every week.

---

## 8. Help the Slowest Clients

The last tenth of clients take half the time. They are often small firms with no developer.

- **Office hours:** One open call a week for migration questions.
- **A checklist:** Upgrade the SDK and pass sandbox tests. Then send a small share to v2 before going full.
- **A shim:** A module you publish that takes v1 shaped calls on the client and sends v2 requests.

```js
import { orders as ordersV2 } from "gondaloil-sdk";

export const orders = {
  create: (o) =>
    ordersV2.create({
      customerId: o.customer,
      lines: [{ sku: String(o.item).toUpperCase(), quantity: Number(o.qty) }],
    }),
};
```

The client changes one import. The shim runs on the client and calls v2 so your servers can still delete v1.

---

## 9. Canary Releases and Feature Flags

Never switch all traffic at once. A flag moves a small share first and steps back in seconds. Canaries happen in two places.

- **Owner Side Canary**: Your v1 traffic moves from legacy handlers to the adapter. Shadow mode comes first and then a flag ramps up in steps.
- **Client Side Canary**: Each client sends a share of its calls to v2 behind its own flag. Your dashboard shows that share.

![Shadow mode compares old and new replies. The flag rises from 5 to 25 to 100 percent. Healthy numbers move it on after a day and bad ones send it back to 0](../images/version-migration-strategy/ramp.png)

*Each step must earn the next one.*

```js
import { createHash } from "node:crypto";

const share = Number(process.env.ORDERS_V2_SHARE ?? 0);
const bucket = (id) => parseInt(createHash("md5").update(id).digest("hex").slice(0, 8), 16) % 100;

export const placeOrder = (order) =>
  bucket(order.number) < share ? ordersV2.create(toV2(order)) : ordersV1.create(order);
```

Hash a stable id such as the order number so one order always takes the same path and bugs can be replayed.

---

## 10. Plan the Rollback

Write the way back before each step forward.

- Set triggers in advance such as errors above 1 percent or p95 above 500 ms.
- Keep the legacy v1 path deployed until the sunset so rollback is one flag flip.
- Ask clients to keep their v1 path for two weeks after full v2.
- Decide what a rolled back client sees for orders that only v2 can show.

---

## 11. The Final Cleanup

A migration ends when v1 code is gone. The sunset itself follows the deprecation plan from the previous lesson.

1. Confirm zero v1 calls for 45 days.
2. Replace v1 routes with one handler that answers 410 Gone.
3. Delete the adapter and v1 tests and the flags.
4. Archive v1 docs and end the 3.x SDK.
5. Drop old columns after a final backup.

Forgotten flags are the usual leftover. A flag nobody owns is a bug waiting for a config change.

---

## 12. A Real Story: The Discount That Reached Only v2

Gondal in Rajkot district has one of the busiest market yards in Saurashtra. Dozens of mills around it crush groundnut into oil.

A startup there sold oil from 38 mills to about 2,400 shops. Distributors and retail chains ordered through 172 API keys from their billing software. Founder Daksha Bhalodiya grew up above her father's oil mill. Developer Hiren Sorathiya built the API.

v1 took one product per order and a price in rupees with GST inside. Distributors placed a dozen orders per truck and accountants fixed paise by hand.

In 2025 Hiren copied the v1 code into a v2 folder for twelve distributors. Then Daksha changed the discount above 50 tins and the fix reached only the copy. For 19 days every other key paid the old price and refunds came to ₹1.4 lakh. They deleted the copy and planned again.

> 💡 **Step by Step**
> 
> - Six of nine wanted changes shipped inside v1 within a month.
> - One order service stayed and a v1 adapter of about 400 lines translated every call.
> - A week of shadow mode found 212 of 9,400 orders off by a paisa or two because v2 rounds GST per line.
> - The guide mapped 14 fields and SDK 4.0 for Node.js and PHP spoke v2.
> - Sandbox keys opened on 9 February and 41 clients tested before launch on 6 April.
> - Daksha phoned every owner the dashboard showed at not started.
> - Twenty three shops used one desktop package from Dhoraji. Hiren wrote a shim and its vendor changed one file.

The rollback plan was used once. At 100 percent the adapter loaded order lines one query at a time and the v1 order list slowed from 180 ms to 2.4 seconds. The flag went back in four minutes and a batched query fixed it.

![41 keys used v2 at launch on 6 April and 96 by 1 June and 149 by 1 August. Only 4 were left on 1 September and none on 24 September](../images/version-migration-strategy/adoption.png)

*The shim moved the last big group in a month.*

v1 reached its sunset on 30 September with no calls in 45 days. In October Hiren deleted 6,800 lines of v1 code and three flags.

---

## 13. Run a Migration in Node.js

This demo runs one order service behind v1 and v2. It shadow checks logged requests and ramps v1 traffic with a flag that rolls back on errors. Then it prints a dashboard.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";

const GST_PERCENT = 5;
const skus = { TIN15: 214000, CARTON12: 170290 };
const legacyRupees = { TIN15: 2247, CARTON12: 1788.05 };
const V1_STATUS = { confirmed: "OK", on_hold: "HOLD", cancelled: "CNL", partly_dispatched: "OK" };

const problem = (status, detail) => Object.assign(new Error(detail), { status });
const bucket = (text) => parseInt(createHash("md5").update(text).digest("hex").slice(0, 8), 16) % 100;

const orders = new Map();
let seq = 1000;

const service = {
  quote({ customerId, lines }) {
    if (!customerId || !Array.isArray(lines) || !lines.length) throw problem(422, "customerId and lines are required");
    const priced = lines.map(({ sku, quantity }) => {
      if (!skus[sku] || !Number.isInteger(quantity) || quantity < 1) throw problem(422, `bad line ${JSON.stringify({ sku, quantity })}`);
      const subtotalPaise = skus[sku] * quantity;
      return { sku, quantity, subtotalPaise, gstPaise: Math.round((subtotalPaise * GST_PERCENT) / 100) };
    });
    const sum = (k) => priced.reduce((s, l) => s + l[k], 0);
    return { customerId, lines: priced, totalPaise: sum("subtotalPaise") + sum("gstPaise"), status: "confirmed" };
  },
  place(command) {
    const order = { id: `ORD-${++seq}`, ...service.quote(command) };
    orders.set(order.id, order);
    return order;
  },
};

const adapter = {
  fixes: { numericQty: true, upperSku: false },
  toCommand(body) {
    let quantity = body.qty;
    if (adapter.fixes.numericQty && /^\d+$/.test(String(quantity))) quantity = Number(quantity);
    const sku = adapter.fixes.upperSku ? String(body.item).toUpperCase() : body.item;
    return { customerId: body.customer, lines: [{ sku, quantity }] };
  },
  toV1(order) {
    if (order.lines.length > 1) throw problem(409, `${order.id} has ${order.lines.length} lines. Read it with GET /v2/orders/${order.id}`);
    const [line] = order.lines;
    return { id: order.id, customer: order.customerId, item: line.sku, qty: line.quantity, price: order.totalPaise / 100, status: V1_STATUS[order.status] };
  },
};

const legacyV1 = (body) => {
  const item = String(body.item).toUpperCase();
  const qty = Number(body.qty);
  if (!legacyRupees[item] || !(qty > 0)) throw problem(400, "bad item or qty");
  return { customer: body.customer, item, qty, price: Math.round(qty * legacyRupees[item] * 100) / 100, status: "OK" };
};

const flags = { adapterShare: 100 };
const log = [];

const server = http.createServer(async (req, res) => {
  const chunks = [];
  for await (const c of req) chunks.push(c);
  const body = chunks.length ? JSON.parse(Buffer.concat(chunks)) : {};
  const key = req.headers["x-api-key"];
  const [, version, , id] = req.url.split("/");
  log.push({ key, version });
  const send = (status, data) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(data));
  };
  try {
    if (version === "v2" && req.method === "POST") return send(201, service.place(body));
    if (version === "v2") return send(200, orders.get(id));
    if (req.method === "GET") return send(200, adapter.toV1(orders.get(id)));
    if (bucket(req.headers["x-request-id"]) < flags.adapterShare) return send(201, adapter.toV1(service.place(adapter.toCommand(body))));
    return send(201, legacyV1(body));
  } catch (e) {
    send(e.status ?? 500, { status: e.status, detail: e.message });
  }
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;
const call = async (key, method, path, body, requestId = "r0") => {
  const res = await fetch(base + path, { method, headers: { "X-Api-Key": key, "X-Request-Id": requestId }, body: body && JSON.stringify(body) });
  return { status: res.status, body: await res.json() };
};
const show = (label, r) => console.log(`${label}  ${r.status}  ${JSON.stringify(r.body)}`);

console.log("== one order service behind v1 and v2");
const a = await call("live_jetpur", "POST", "/v1/orders", { customer: "SHOP-118", item: "TIN15", qty: 10 });
show("POST /v1/orders", a);
const b = await call("live_jetpur", "POST", "/v2/orders", { customerId: "SHOP-118", lines: [{ sku: "TIN15", quantity: 10 }, { sku: "CARTON12", quantity: 3 }] });
show("POST /v2/orders", b);
show(`GET /v2/orders/${a.body.id}`, await call("live_jetpur", "GET", `/v2/orders/${a.body.id}`));
show(`GET /v1/orders/${b.body.id}`, await call("live_jetpur", "GET", `/v1/orders/${b.body.id}`));

console.log("\n== shadow check on logged v1 requests");
const logged = [
  { customer: "SHOP-204", item: "TIN15", qty: 4 },
  { customer: "SHOP-311", item: "CARTON12", qty: 1 },
  { customer: "SHOP-311", item: "CARTON12", qty: 3 },
  { customer: "SHOP-415", item: "TIN15", qty: "12" },
];
const shadow = () => {
  for (const body of logged) {
    const old = legacyV1(body);
    let next;
    try {
      next = adapter.toV1({ id: "dry", ...service.quote(adapter.toCommand(body)) });
    } catch (e) {
      next = { error: e.status };
    }
    const diff = Math.round((next.price - old.price) * 100);
    const verdict = next.error ? `adapter answers ${next.error}` : diff ? `new is ${Math.abs(diff)} ${Math.abs(diff) === 1 ? "paisa" : "paise"} ${diff < 0 ? "lower" : "higher"}` : "same";
    console.log(`${body.item.padEnd(8)} qty ${String(JSON.stringify(body.qty)).padEnd(4)} old ${String(old.price).padEnd(7)} new ${String(next.price ?? "-").padEnd(7)} ${verdict}`);
  }
};
adapter.fixes.numericQty = false;
shadow();
console.log("fix: the adapter accepts qty as a numeric string like the old code did");
adapter.fixes.numericQty = true;
shadow();

console.log("\n== ramp v1 traffic onto the adapter with a flag");
const traffic = Array.from({ length: 40 }, (_, i) => ({ id: `req-${i}`, item: i === 15 ? "tin15" : "TIN15" }));
const ramp = async () => {
  for (const share of [5, 25, 100]) {
    flags.adapterShare = share;
    let viaAdapter = 0;
    let errors = 0;
    for (const t of traffic) {
      if (bucket(t.id) < share) viaAdapter++;
      const r = await call("live_chain", "POST", "/v1/orders", { customer: "SHOP-520", item: t.item, qty: 2 }, t.id);
      if (r.status >= 400) errors++;
    }
    console.log(`adapterShare ${String(share).padStart(3)}%  via adapter ${String(viaAdapter).padStart(2)} of 40  errors ${errors}`);
    if (errors) {
      flags.adapterShare = 0;
      console.log("rollback: adapterShare set to 0 and every v1 call is on the old path again");
      return;
    }
  }
};
await ramp();
console.log("fix: the adapter upper cases item codes like the old code did");
adapter.fixes.upperSku = true;
await ramp();

console.log("\n== migration dashboard");
log.length = 0;
const clients = [
  { name: "Jetpur distributor", key: "jetpur", v2Share: 100, sandbox: 0 },
  { name: "retail chain", key: "chain", v2Share: 10, sandbox: 12 },
  { name: "Upleta distributor", key: "upleta", v2Share: 0, sandbox: 30 },
  { name: "Dhoraji desktop app", key: "dhoraji", v2Share: 0, sandbox: 0 },
];
for (const c of clients) {
  for (let i = 0; i < 20; i++) {
    if (bucket(`${c.key}:${i}`) < c.v2Share) await call(`live_${c.key}`, "POST", "/v2/orders", { customerId: "SHOP-1", lines: [{ sku: "TIN15", quantity: 1 }] });
    else await call(`live_${c.key}`, "POST", "/v1/orders", { customer: "SHOP-1", item: "TIN15", qty: 1 }, `${c.key}:${i}`);
  }
  for (let i = 0; i < c.sandbox; i++) log.push({ key: `test_${c.key}`, version: "v2" });
}
const count = (key, version) => log.filter((l) => l.key === key && l.version === version).length;
console.log("client               live v1  live v2  sandbox  on v2  stage");
for (const c of clients) {
  const v1 = count(`live_${c.key}`, "v1");
  const v2 = count(`live_${c.key}`, "v2");
  const sandbox = count(`test_${c.key}`, "v2");
  const stage = v2 && !v1 ? "done" : v2 ? "canary" : sandbox ? "testing in sandbox" : "not started";
  console.log(`${c.name.padEnd(20)} ${String(v1).padEnd(8)} ${String(v2).padEnd(8)} ${String(sandbox).padEnd(8)} ${`${Math.round((v2 * 100) / (v1 + v2))}%`.padEnd(6)} ${stage}`);
}

server.close();
```

Save the file as version_migration.mjs and run `node version_migration.mjs` in a terminal.

```plaintext
== one order service behind v1 and v2
POST /v1/orders  201  {"id":"ORD-1001","customer":"SHOP-118","item":"TIN15","qty":10,"price":22470,"status":"OK"}
POST /v2/orders  201  {"id":"ORD-1002","customerId":"SHOP-118","lines":[{"sku":"TIN15","quantity":10,"subtotalPaise":2140000,"gstPaise":107000},{"sku":"CARTON12","quantity":3,"subtotalPaise":510870,"gstPaise":25544}],"totalPaise":2783414,"status":"confirmed"}
GET /v2/orders/ORD-1001  200  {"id":"ORD-1001","customerId":"SHOP-118","lines":[{"sku":"TIN15","quantity":10,"subtotalPaise":2140000,"gstPaise":107000}],"totalPaise":2247000,"status":"confirmed"}
GET /v1/orders/ORD-1002  409  {"status":409,"detail":"ORD-1002 has 2 lines. Read it with GET /v2/orders/ORD-1002"}

== shadow check on logged v1 requests
TIN15    qty 4    old 8988    new 8988    same
CARTON12 qty 1    old 1788.05 new 1788.05 same
CARTON12 qty 3    old 5364.15 new 5364.14 new is 1 paisa lower
TIN15    qty "12" old 26964   new -       adapter answers 422
fix: the adapter accepts qty as a numeric string like the old code did
TIN15    qty 4    old 8988    new 8988    same
CARTON12 qty 1    old 1788.05 new 1788.05 same
CARTON12 qty 3    old 5364.15 new 5364.14 new is 1 paisa lower
TIN15    qty "12" old 26964   new 26964   same

== ramp v1 traffic onto the adapter with a flag
adapterShare   5%  via adapter  3 of 40  errors 0
adapterShare  25%  via adapter 14 of 40  errors 1
rollback: adapterShare set to 0 and every v1 call is on the old path again
fix: the adapter upper cases item codes like the old code did
adapterShare   5%  via adapter  3 of 40  errors 0
adapterShare  25%  via adapter 14 of 40  errors 0
adapterShare 100%  via adapter 40 of 40  errors 0

== migration dashboard
client               live v1  live v2  sandbox  on v2  stage
Jetpur distributor   0        20       0        100%   done
retail chain         18       2        12       10%    canary
Upleta distributor   20       0        30       0%     testing in sandbox
Dhoraji desktop app  20       0        0        0%     not started
```

Here is what each part of the code does.

1. **service.** The only business logic with prices in paise.
2. **adapter.** Maps v1 bodies to v2 commands and orders back. Its fixes switch on two old quirks.
3. **legacyV1.** The old handler used for shadow checks and rollback.
4. **bucket.** Hashes a request id to 0 to 99 so each request keeps its path.
5. **ramp.** Raises adapterShare in steps and drops it to 0 on any error.
6. **The dashboard.** Counts calls per client and names a stage.

Notice the 409 when v1 reads a two line order. Shadow mode catches the paisa and the string qty. The lowercase item code slips past that sample until the 25 percent step sends the flag back to 0.

Try these changes yourself.

1. Add an order with the status partly_dispatched and read it through v1.
2. Raise the retail chain to 50 percent and watch its stage.
3. Add a latency limit to the ramp with a fixed fake cost per path.

---

## 14. Common Mistakes

These mistakes make migrations drag on for years.

- Starting v2 when additive changes in v1 were enough.
- Copying v1 into a v2 folder.
- Putting business rules in the adapter.
- Launching without a mapping table and a sandbox.
- Tracking total traffic instead of each client.
- Switching v1 traffic in one step with no flag.
- Leaving the adapter and flags behind after the sunset.

---

## 15. Interview Questions

These questions check how you would run a real migration.

| Question | Short Answer |
|---|---|
| How do you decide if you need a new major version? | Ship additive changes and small renames in v1. Batch the rest into one v2. |
| How do you run v1 and v2 without duplicate logic? | Make v1 an adapter that calls the v2 service and maps replies back. |
| What should v1 return for data it cannot represent? | A clear error such as 409 with a link to the v2 read. |
| What goes into a migration guide? | A field mapping table and examples in both shapes and a checklist. |
| How do you know who has migrated? | A dashboard per API key with live and sandbox calls and a stage. |
| How do you move v1 traffic to new code safely? | Shadow mode first and then a flag ramp with rollback triggers. |
| When is a migration finished? | When v1 code and adapters and flags are deleted. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Ship additive changes in v1 and batch real breaks into one v2.
- Keep one service with a thin v1 adapter.
- Move the data model with expand and contract.
- Publish a mapping table and SDKs and a sandbox before launch.
- Track every client and help the slowest ones.
- Ramp with flags and keep a written rollback.
- Finish by deleting v1 code and its flags.

This completes Module 5. The next lesson **Offset Pagination** starts Module 6 with the simplest way to split a long list into pages.
