# Resource-Based Design

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/resource-based-design

Before you write a single route you have to decide what your API is about. In REST the answer is a set of **resources**. A resource is any thing in your business that clients need to find again such as an order or a refund. Good resources come from the words the business already uses and not from your database tables. Pick them badly and every schema change breaks somebody's app.

![Six rows. A collection of orders and one item with an opaque id. The lines of that order and its one invoice. A cancellation made with POST. An internal table kept out of every URL](../images/resource-based-design/overview.png)

*Five kinds of public resource and one table that stays hidden.*

This lesson shows how to find resources and how collections and items and singletons fit together. You will separate a resource from its representation and turn actions like refunds into resources. You will compare id styles and see why tables stay out of the public model. A story from a carpet exporter in Bhadohi shows an API that mirrored its tables. Then you will run an API whose tables change under stable resources.

---

## 1. Understanding the Words

These words come up in every resource design discussion.

- **Resource:** A named business thing that clients find and act on.
- **Collection:** A resource that holds many items of one kind.
- **Item:** One member of a collection with its own id.
- **Representation:** The bytes that show a resource at one moment such as JSON or CSV.
- **Sub resource:** A resource that lives under a parent such as the lines of an order.
- **Singleton:** A resource that exists once per parent or per caller so it needs no id.
- **Opaque id:** An identifier that reveals nothing about how the data is stored.
- **Granularity:** How much one resource holds.

> 💡 **Think of It Like This**
> 
> Think about how a school tracks its students. Each child gets an admission number on day one that is never changed or reused. The roll number changes every year when sections are reshuffled.
> 
> The class register lists a section. One student shows up as a register line and an ID card and an office file. Each student gets a report card every term and each section has one class teacher. When a child leaves the school issues a Transfer Certificate with its own number. Parents never see the fee ledgers in the staff room.
> 
> **The admission number is an opaque id and the roll number is a database id. The register is a collection and each student is an item. The line and card and file are representations. Report cards are a sub resource and the class teacher is a singleton. The Transfer Certificate is an action turned into a resource. The ledgers are your internal tables.**

---

## 2. Finding the Resources in a Domain

Resources come from how the business talks and not from the schema.

1. Sit with the people who run the work and write down the nouns they repeat.
2. Keep the nouns a client needs to find again later.
3. Drop words that exist only for storage such as join tables and lookup codes.
4. Check the verbs. One that leaves a record behind such as refund often hides a resource.

| What the Export Manager Says | Resource |
|---|---|
| An importer orders six carpets | Order and its lines |
| We ship it in three containers | Shipments |
| They cancelled two lines | Cancellations |
| The weaver gets paid on delivery | None because payouts stay internal |

No table names appear. The database may spread an order over five tables but the importer sees one order.

---

## 3. Collections and Items

Most resources come in pairs. A collection holds many items and each item can be reached on its own.

```plaintext
GET /orders                 the collection
GET /orders/ord_7Kq2Mx      one item in it
```

Its reply lists the items.

```json
{
  "count": 2,
  "items": [
    { "id": "ord_7Kq2Mx", "status": "shipped", "total_inr": 496000 },
    { "id": "ord_Qa53Lp", "status": "on_loom", "total_inr": 280000 }
  ]
}
```

Clients can read a collection and filter it and add to it. An item keeps its identity when its fields change. Order `ord_7Kq2Mx` is the same order on a loom in Bhadohi or on a ship near Hamburg. URL naming and the method for each operation come in the next two lessons.

---

## 4. A Resource Is Not Its Representation

A resource is an idea such as one order. What travels over the wire is a representation of it at one moment.

![One order resource with three arrows. JSON goes to the importer app and CSV to a spreadsheet and HTML to the admin screen](../images/resource-based-design/representations.png)

*Three forms and still only one order.*

The Accept header picks the form as Module 2 showed. The URL names the thing and headers name the format.

- Prefer `Accept: text/csv` on one URL over a second URL for the same order.
- A list view may send three fields while the detail view sends twenty.
- An order and its invoice share a total but they are separate resources with separate rules.

---

## 5. Sub Resources and Singletons

Some resources only make sense inside another one. Others exist exactly once and need no id.

| Kind | Example | Use It When |
|---|---|---|
| Sub collection | `/orders/ord_7Kq2Mx/lines` | The child cannot exist without the parent |
| Singleton under a parent | `/orders/ord_7Kq2Mx/invoice` | The parent has exactly one |
| Singleton for the caller | `/me` | The resource is whoever is logged in |
| Top level item | `/shipments/shp_4Hd9Wc` | The child is shared by many parents |

A singleton has no id because there is nothing to choose between. To decide on a sub resource ask whether the child could ever move. Order lines never move so they live under the order. A shipment can carry carpets from three orders so it gets its own collection. The nested resources lesson covers how deep to go.

---

## 6. Turning Actions into Resources

Businesses are full of verbs. REST handles each one by asking what record it leaves behind.

![A grid that pairs verbs with resources. Cancelling an order makes a cancellation. Refunding a payment makes a refund. Moving money makes a transfer. Approving a sample makes an approval](../images/resource-based-design/actions.png)

*Each verb leaves a record worth keeping.*

Creating an item in that collection performs the action. The client gets back a record it can read later.

```plaintext
POST /payments/pay_9Wd3Rt/refunds HTTP/1.1
Content-Type: application/json

{ "amount_inr": 61000, "reason": "Carpet damaged in transit" }

HTTP/1.1 201 Created
Location: /refunds/rfd_2Xn8Vb
Content-Type: application/json

{ "id": "rfd_2Xn8Vb", "payment": "pay_9Wd3Rt", "amount_inr": 61000, "status": "pending" }
```

Compare that with a PATCH that flips the payment status to refunded. The refund record gives you more.

- Two partial refunds stay two records instead of one overwritten field.
- The reason and the amount and the requester live on the refund.
- The refund can stay pending for days while the payment stays paid.
- Every refund passes one set of checks because there is one way to make it.

> **Golden Rule**
> 
> If an action leaves something people will ask about later then make that something a resource.

Some verbs leave nothing worth keeping such as recalculating a quote. The REST vs RPC lesson showed the custom action style for those.

---

## 7. Choosing Resource Identifiers

The id in the URL is part of your public contract. Once a client stores it you can never take it back.

| Kind | Example | Good At | Watch Out For |
|---|---|---|---|
| Database id | `/orders/1043` | Short and easy to debug | Reveals volume and invites guessing |
| UUID | `/orders/0b6e4f2a-91c3-4d7e-8a15-3c9f7e2d6b41` | Made anywhere without a counter | Long. Version 4 scatters index pages while version 7 sorts by time |
| Prefixed opaque id | `/orders/ord_7Kq2Mx` | Short with the type in the prefix | Needs a public id column |
| Slug | `/designs/kashan-medallion` | Readable links | Breaks when the name changes |

Stripe ids start with `cus_` for customers and `pi_` for payment intents. Support staff can tell what an id points to at a glance.

- An id is never a security check. Every request still needs an ownership check.
- An id never changes or gets reused. An old slug should redirect to the new one.
- The internal key stays inside and the edge looks up the public id.

---

## 8. Keeping Tables Out of the Public Model

A schema is shaped for storage and a resource model is shaped for callers. They change for different reasons.

![Tables inside on the left and resources outside on the right. Two order tables become one order. A status log with number codes becomes a status word. Two shipment tables become one shipment. The weaver rate card appears nowhere](../images/resource-based-design/tables.png)

*Many tables can sit behind one resource and some sit behind none.*

A mapping layer between them reads rows and builds the public shape. When tables change only the mapping changes.

```js
const toOrder = (row, lines) => ({
  id: row.public_id,
  status: STATUS_WORDS[row.stage],
  total_inr: lines.reduce((t, l) => t + l.quantity * l.unit_price_inr, 0),
});
```

- **Schema changes break clients.** Splitting a table becomes a breaking API change.
- **Private columns leak.** Cost prices and staff notes ride along in every reply.
- **Clients learn your storage.** They depend on codes you meant to replace.

> **Golden Rule**
> 
> Your tables are a detail you can change on any Friday. Your resources are a promise to every client.

---

## 9. Coarse and Fine Grained Resources

Granularity is how much one resource holds. Both extremes hurt.

- **Too Fine**: Every field or row is a resource. One order screen needs twelve calls on slow 4G.
- **Too Coarse**: One importer document holds every order and payment. Reads are huge and unrelated edits overwrite each other.
- **About Right**: Each resource matches something a client reads or changes as one unit.

Count calls per screen and conflicts per edit. More than three calls for a common screen means the resources are too small. Unrelated edits that collide mean they are too big.

---

## 10. A Real Story: The Night the Order Table Split

Bhadohi in Uttar Pradesh is called the carpet city of India. Looms in the villages around it weave hand knotted carpets for buyers abroad.

A startup there linked 300 weaving units with importers in Germany and the United States. Founder Rehana Ansari wanted importers to order from their own buying software. Developer Ashutosh Maurya had six weeks so he used a tool that turned every table into an endpoint.

Importers called `GET /api/tbl_ord_hdr/1043` and got raw rows with `sts_cd` and `party_id`. Status 4 meant shipped. Fourteen importers built against it and orders grew to 900 a month.

In March a buyer asked to ship one order in three containers. Ashutosh split the order table into orders and shipments and the old `sts_cd` column disappeared. He released on a Friday night.

By Monday 11 of the 14 importer systems had broken. One read the missing status on 23 open orders as a cancellation and dropped them. The weavers had already bought wool worth ₹6.8 lakh.

![The order table splits in two and the status code column vanishes. Eleven of fourteen importer systems fail. One treats 23 orders as cancelled after wool worth 6.8 lakh rupees was bought](../images/resource-based-design/story.png)

*One internal change reached every importer at once.*

Ashutosh then found a quieter leak. Every order line carried `wvr_rate` which was the rate paid to weavers. Two importers had used it for months to push prices down. Rehana spent two days on calls to save the 23 orders and gave Ashutosh a month to redesign.

> 💡 **Step by Step**
> 
> - He listed the nouns the export manager used. Designs and orders and lines and shipments and cancellations.
> - Each noun became a resource and no table name appeared in any URL.
> - Ids became opaque strings like `ord_7Kq2Mx` stored next to the internal key.
> - Status became words such as shipped instead of numbers.
> - Cancelling became a POST to a cancellations collection with a reason.
> - A mapping layer built every reply and weaver rates never entered it.
> - A contract test compared public replies before and after each release.

The new API had 9 resources instead of 31 table endpoints. Old routes lived six more months. In August the team split dyeing data into four new tables and no importer noticed.

---

## 11. Resources Over Changing Tables in Node.js

This demo serves carpet orders as resources over a set of tables. Halfway through it migrates the tables and checks that no public reply changed.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac } from "node:crypto";

const pid = (prefix, n) => `${prefix}_${createHmac("sha256", "bhadohi-demo").update(`${prefix}${n}`).digest("base64").replace(/[^a-zA-Z0-9]/g, "").slice(0, 10)}`;

const v1 = {
  tbl_ord_hdr: [
    { id: 1043, pub: pid("ord", 1043), party_id: 7, sts_cd: 4 },
    { id: 1044, pub: pid("ord", 1044), party_id: 9, sts_cd: 2 },
  ],
  tbl_ord_dtl: [
    { hdr_id: 1043, design: "Kashan Medallion", size: "8x10 ft", qty: 4, sell_rate: 61000, wvr_rate: 38000 },
    { hdr_id: 1043, design: "Tabriz Border", size: "6x9 ft", qty: 6, sell_rate: 42000, wvr_rate: 26500 },
    { hdr_id: 1044, design: "Bhadohi Jaal", size: "5x8 ft", qty: 10, sell_rate: 28000, wvr_rate: 17000 },
  ],
};
const STS_V1 = { 1: "placed", 2: "on_loom", 4: "shipped", 9: "cancelled" };
const cancellations = [];

const adapters = {
  v1: (db) => ({
    rows: () => db.tbl_ord_hdr.map((r) => ({ key: r.id, id: r.pub })),
    status: (key) => STS_V1[db.tbl_ord_hdr.find((r) => r.id === key).sts_cd],
    lines: (key) => db.tbl_ord_dtl.filter((l) => l.hdr_id === key).map((l) => ({ design: l.design, size: l.size, quantity: l.qty, price_inr: l.sell_rate })),
    cancel: (key) => { db.tbl_ord_hdr.find((r) => r.id === key).sts_cd = 9; },
  }),
  v2: (db) => ({
    rows: () => db.orders.map((r) => ({ key: r.order_no, id: r.public_id })),
    status: (key) => {
      if (db.shipments.some((s) => s.order_no === key)) return "shipped";
      return { PLACED: "placed", LOOM: "on_loom", CANCELLED: "cancelled" }[db.orders.find((r) => r.order_no === key).stage];
    },
    lines: (key) => db.order_lines.filter((l) => l.order_no === key).map((l) => ({ design: l.design_name, size: l.size_label, quantity: l.quantity, price_inr: l.unit_price_inr })),
    cancel: (key) => { db.orders.find((r) => r.order_no === key).stage = "CANCELLED"; },
  }),
};

const migrate = (old) => ({
  orders: old.tbl_ord_hdr.map((r) => ({ order_no: r.id, public_id: r.pub, importer_ref: r.party_id, stage: { 1: "PLACED", 2: "LOOM", 4: "LOOM", 9: "CANCELLED" }[r.sts_cd] })),
  order_lines: old.tbl_ord_dtl.map((l) => ({ order_no: l.hdr_id, design_name: l.design, size_label: l.size, quantity: l.qty, unit_price_inr: l.sell_rate, weaver_rate_inr: l.wvr_rate })),
  shipments: old.tbl_ord_hdr.filter((r) => r.sts_cd === 4).map((r) => ({ order_no: r.id, container: "MSKU 1", state: "SAILED" })),
});

let store = adapters.v1(v1);

const total = (lines) => lines.reduce((t, l) => t + l.quantity * l.price_inr, 0);
const toOrder = (row) => {
  const lines = store.lines(row.key);
  return { id: row.id, status: store.status(row.key), line_count: lines.length, total_inr: total(lines) };
};
const toCsv = (row) => ["order,design,size,quantity,price_inr", ...store.lines(row.key).map((l) => [row.id, l.design, l.size, l.quantity, l.price_inr].join(","))].join("\n");

const server = http.createServer(async (req, res) => {
  const send = (status, body, headers = {}) => {
    const text = typeof body === "string" ? body : JSON.stringify(body);
    res.writeHead(status, { "Content-Type": typeof body === "string" ? "text/csv" : "application/json", ...headers });
    res.end(text);
  };
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const [, top, id, sub] = req.url.split("/");
  if (top === "cancellations") {
    const c = cancellations.find((x) => x.id === id);
    return c ? send(200, c) : send(404, { error: "no such cancellation" });
  }
  if (top !== "orders") return send(404, { error: "no such resource" });
  if (!id) return send(200, { count: store.rows().length, items: store.rows().map(toOrder) });
  const row = store.rows().find((r) => r.id === id);
  if (!row) return send(404, { error: "no such order" });
  if (!sub && (req.headers.accept ?? "").includes("text/csv")) return send(200, toCsv(row));
  if (!sub) return send(200, toOrder(row));
  if (sub === "lines") return send(200, { order: row.id, items: store.lines(row.key) });
  if (sub === "invoice") return send(200, { order: row.id, amount_inr: total(store.lines(row.key)), terms: "30 days after shipping" });
  if (sub === "cancellations" && req.method === "POST") {
    const status = store.status(row.key);
    if (status !== "placed" && status !== "on_loom") return send(409, { error: `order is ${status}` });
    const c = { id: pid("cxl", cancellations.length + 1), order: row.id, reason: JSON.parse(raw).reason, state: "accepted" };
    cancellations.push(c);
    store.cancel(row.key);
    return send(201, c, { Location: `/cancellations/${c.id}` });
  }
  send(404, { error: "no such resource" });
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, { accept, body } = {}) => {
  const res = await fetch(base + path, { method, headers: { accept: accept ?? "application/json", "content-type": "application/json" }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  const location = res.headers.get("location");
  console.log(`${method} ${path}${accept ? ` (Accept ${accept})` : ""} -> ${res.status}${location ? ` Location ${location}` : ""}`);
  console.log(text);
  return text;
};

const [a, b] = v1.tbl_ord_hdr.map((r) => r.pub);

console.log("1. Collection and items");
await call("GET", "/orders");
await call("GET", `/orders/${a}`);
await call("GET", `/orders/${a}`, { accept: "text/csv" });
await call("GET", "/orders/1043");

console.log("\n2. Sub resource and singleton");
await call("GET", `/orders/${a}/lines`);
await call("GET", `/orders/${a}/invoice`);

console.log("\n3. An action as a resource");
await call("POST", `/orders/${a}/cancellations`, { body: { reason: "Buyer wants new colours" } });
const made = JSON.parse(await call("POST", `/orders/${b}/cancellations`, { body: { reason: "Buyer wants new colours" } }));
await call("GET", `/cancellations/${made.id}`);

console.log("\n4. The tables change underneath");
const urls = ["/orders", `/orders/${a}`, `/orders/${b}`, `/orders/${a}/lines`, `/orders/${a}/invoice`, `/cancellations/${made.id}`];
const snap = () => Promise.all(urls.map((u) => fetch(base + u).then((r) => r.text())));
const before = await snap();
const v2 = migrate(v1);
store = adapters.v2(v2);
const after = await snap();
console.log(`Table mirror before: ${Object.keys(v1.tbl_ord_hdr[0]).join(" ")}`);
console.log(`Table mirror after:  ${Object.keys(v2.orders[0]).join(" ")}`);
console.log(`Public replies unchanged: ${urls.filter((_, i) => before[i] === after[i]).length} of ${urls.length}`);
console.log(`Weaver rate in any public reply: ${[...before, ...after].some((t) => /38000|26500|17000|wvr|weaver_rate/.test(t))}`);

server.close();
server.closeAllConnections?.();
```

Save the file as resources.mjs and run `node resources.mjs` in a terminal.

```plaintext
1. Collection and items
GET /orders -> 200
{"count":2,"items":[{"id":"ord_o7I0VjqDm4","status":"shipped","line_count":2,"total_inr":496000},{"id":"ord_QUA53lplfY","status":"on_loom","line_count":1,"total_inr":280000}]}
GET /orders/ord_o7I0VjqDm4 -> 200
{"id":"ord_o7I0VjqDm4","status":"shipped","line_count":2,"total_inr":496000}
GET /orders/ord_o7I0VjqDm4 (Accept text/csv) -> 200
order,design,size,quantity,price_inr
ord_o7I0VjqDm4,Kashan Medallion,8x10 ft,4,61000
ord_o7I0VjqDm4,Tabriz Border,6x9 ft,6,42000
GET /orders/1043 -> 404
{"error":"no such order"}

2. Sub resource and singleton
GET /orders/ord_o7I0VjqDm4/lines -> 200
{"order":"ord_o7I0VjqDm4","items":[{"design":"Kashan Medallion","size":"8x10 ft","quantity":4,"price_inr":61000},{"design":"Tabriz Border","size":"6x9 ft","quantity":6,"price_inr":42000}]}
GET /orders/ord_o7I0VjqDm4/invoice -> 200
{"order":"ord_o7I0VjqDm4","amount_inr":496000,"terms":"30 days after shipping"}

3. An action as a resource
POST /orders/ord_o7I0VjqDm4/cancellations -> 409
{"error":"order is shipped"}
POST /orders/ord_QUA53lplfY/cancellations -> 201 Location /cancellations/cxl_1khAYBkfpM
{"id":"cxl_1khAYBkfpM","order":"ord_QUA53lplfY","reason":"Buyer wants new colours","state":"accepted"}
GET /cancellations/cxl_1khAYBkfpM -> 200
{"id":"cxl_1khAYBkfpM","order":"ord_QUA53lplfY","reason":"Buyer wants new colours","state":"accepted"}

4. The tables change underneath
Table mirror before: id pub party_id sts_cd
Table mirror after:  order_no public_id importer_ref stage
Public replies unchanged: 6 of 6
Weaver rate in any public reply: false
```

Here is what each part of the code does.

1. **pid.** Makes a prefixed opaque id from an HMAC so the output never varies. A real system stores a random id once.
2. **v1 and STS_V1.** The old tables with number codes and the weaver rate.
3. **adapters.** One reader per table layout that returns rows and status words and lines in one shape.
4. **migrate.** Moves the data into new tables with new column names.
5. **toOrder and toCsv.** The mapping layer with two representations of one order.
6. **The server.** Serves the collection and items plus the lines and the invoice singleton. Cancelling creates a cancellation.
7. **Part 4.** Captures six public replies and swaps the tables and captures them again.

Notice that `/orders/1043` returns 404 because the internal key means nothing outside. The shipped order refuses a cancellation with 409 while the order on the loom gets one with its own Location. Every table column is renamed yet all six replies stay byte for byte the same.

Try these changes yourself.

1. Add refunds under a payments resource and make two partial refunds for one payment.
2. Give each design a slug and make an old slug answer 301 with the new one in Location.
3. Remove the mapping layer and return raw rows. Run part 4 again and count the changed replies.

---

## 12. Common Mistakes

These show up in almost every first API.

- Generating endpoints straight from database tables.
- Putting auto increment ids in public URLs.
- Modelling refunds as a status field anyone can edit.
- Sending lookup codes such as status 4 instead of words.
- Making a separate URL for each format of one resource.
- Splitting resources so finely that one screen needs a dozen calls.

---

## 13. Interview Questions

These test whether you can design resources and not just endpoints.

| Question | Short Answer |
|---|---|
| What is a resource in REST? | A named business thing that clients can find and act on such as an order. |
| How do you find resources in a new domain? | Pick the nouns the business uses that clients must find again. Never start from tables. |
| Resource versus representation? | The resource is the thing. A representation is its JSON or CSV form at one moment. |
| How would you model a refund? | POST to a refunds collection under the payment and answer 201 with the new refund. |
| Why avoid database ids in URLs? | They reveal volume and invite guessing and tie URLs to one table. |
| What is a singleton resource? | One that exists once per parent or caller such as an order invoice or /me. |
| How do you size resources? | Match what clients read and change together. Count calls per screen. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Resources come from business nouns and not from tables.
- Collections hold items and each item has a stable id.
- A resource is the thing and a representation is one form of it.
- Sub resources live under a parent and singletons need no id.
- Actions that leave a record become resources such as refunds and transfers.
- Public ids are opaque and internal keys and columns stay inside.
- Size resources to match what clients read and change together.

The next lesson **URI Naming Conventions** turns these resources into clean and consistent URLs.
